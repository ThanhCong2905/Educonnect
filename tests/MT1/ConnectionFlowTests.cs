using System.ComponentModel.DataAnnotations;
using System.Security.Claims;
using EduConnect.Mvc.Areas.HocTap.Services;
using EduConnect.Mvc.Areas.KetNoi.ViewModels;
using EduConnect.Mvc.Data;
using EduConnect.Mvc.Infrastructure;
using EduConnect.Mvc.Models;
using Microsoft.AspNetCore.Http;
using Microsoft.EntityFrameworkCore;
using Xunit;

[Trait("Category", "Integration")]
public sealed class ConnectionFlowTests
{
    [Fact]
    public async Task Learner_without_published_need_can_request_a_proposal_and_confirm_a_class_once()
    {
        await using var db = ProposalRegressionTests.Open();
        var pair = await ProposalRegressionTests.Seed(db);
        Assert.False(await db.Set<NhuCauHoc>().AnyAsync(x => x.ChuSoHuuId == pair.Learner));
        var requestId = await ProposalRegressionTests.Service(db, pair.Learner).GuiYeuCauAsync(new() { LienHeId = pair.Contact, LoiNhan = "Em muốn học Toán vào tối thứ hai." });
        var request = await db.Set<YeuCauKetNoiLopHoc>().AsNoTracking().SingleAsync(x => x.Id == requestId);
        Assert.Null(request.NhuCauId);
        Assert.Equal("ChoGiaSu", request.TrangThai);
        var proposal = await ProposalRegressionTests.Service(db, pair.Tutor).LayDeXuatAsync(pair.Contact, requestId);
        proposal.TenLop = "Ôn tập Toán";
        proposal.MucTieu = "Củng cố kiến thức và luyện bài tập.";
        proposal.TenNguoiHoc = "Minh Anh";
        proposal.MonHocId = 1;
        proposal.SoBuoiTuan = 1;
        proposal.ThoiLuongPhut = 60;
        proposal.BatDauHocLuc = DateTime.Today.AddDays(7);
        proposal.LichRanh = [new() { ThuTrongTuan = 1, GioBatDau = new(19, 0), GioKetThuc = new(20, 0) }];
        Assert.Equal(requestId, await ProposalRegressionTests.Service(db, pair.Tutor).GuiDeXuatAsync(proposal));
        request = await db.Set<YeuCauKetNoiLopHoc>().AsNoTracking().SingleAsync(x => x.Id == requestId);
        Assert.Equal("ChoBenHoc", request.TrangThai);
        var learner = ProposalRegressionTests.Service(db, pair.Learner);
        var version = Convert.ToBase64String(request.RowVersion);
        var classroom = await learner.ChapNhanDeXuatAsync(requestId, version);
        Assert.Equal(classroom, await learner.ChapNhanDeXuatAsync(requestId, version));
        Assert.Equal(1, await db.Set<LopHoc>().CountAsync(x => x.YeuCauKetNoiId == requestId));
        Assert.False(await db.Set<NhuCauHoc>().AnyAsync(x => x.ChuSoHuuId == pair.Learner));
        var done = await learner.TrangYeuCauAsync("DaChapNhan", 1);
        Assert.Contains(done.Items, x => x.Id == requestId);
        Assert.Empty((await learner.TrangYeuCauAsync("DangCho", 1)).Items);
    }

    [Theory]
    [InlineData("ChapNhan")]
    [InlineData("TuChoi")]
    public async Task Contact_acceptance_preserves_the_original_message_and_sender_only_once(string action)
    {
        await using var db = ProposalRegressionTests.Open();
        var pair = await ProposalRegressionTests.Seed(db);
        var contact = await db.Set<YeuCauLienHe>().SingleAsync(x => x.Id == pair.Contact);
        contact.TrangThai = "ChoPhanHoi"; contact.NguoiPhanHoiId = null; contact.PhanHoiLuc = null;
        contact.LoiNhan = "Chào cô, em cần trao đổi thêm về lịch học.";
        await db.SaveChangesAsync();
        var service = ProposalRegressionTests.Service(db, pair.Tutor);
        await service.PhanHoiLienHeAsync(pair.Contact, action, Convert.ToBase64String(contact.RowVersion));
        var room = await service.HoiThoaiAsync(pair.Contact);
        if (action == "TuChoi") { Assert.Null(room); return; }
        Assert.NotNull(room);
        var message = await db.Set<TinNhan>().SingleAsync(x => x.CuocHoiThoaiId == room);
        Assert.Equal(contact.LoiNhan, message.NoiDung);
        Assert.Equal(contact.NguoiGuiId, message.NguoiGuiId);
        Assert.Equal(contact.Id, message.MaThaoTac);
        await Assert.ThrowsAsync<LoiNghiepVu>(() => service.PhanHoiLienHeAsync(pair.Contact, action, Convert.ToBase64String(contact.RowVersion)));
        Assert.Equal(1, await db.Set<TinNhan>().CountAsync(x => x.CuocHoiThoaiId == room));
        if (Environment.GetEnvironmentVariable("EDU_CONNECTION_UI_FIXTURE") is string fixture)
        {
            await IdentityFixture.PrepareLoginAsync(db, pair.Tutor, pair.Learner);
            await File.WriteAllTextAsync(fixture, System.Text.Json.JsonSerializer.Serialize(new { pair.Tutor, pair.Learner, pair.Contact, Room = room }));
        }
    }

    [Fact]
    public async Task Contact_history_is_paged_and_only_visible_to_the_two_parties()
    {
        await using var db = ProposalRegressionTests.Open();
        var pair = await ProposalRegressionTests.Seed(db);
        for (var index = 0; index < 12; index++) db.Add(new YeuCauLienHe { Id = Guid.NewGuid(), GiaSuId = pair.Tutor, BenHocId = pair.Learner, NguoiGuiId = pair.Learner, NguoiPhanHoiId = pair.Tutor, TrangThai = "TuChoi", LoiNhan = "Lịch chưa phù hợp", GuiLuc = DateTimeOffset.UtcNow.AddDays(-index - 1), PhanHoiLuc = DateTimeOffset.UtcNow });
        await db.SaveChangesAsync();
        var service = ProposalRegressionTests.Service(db, pair.Learner);
        var first = await service.TrangLienHeAsync("LichSu", 1);
        var second = await service.TrangLienHeAsync("LichSu", 2);
        Assert.Equal(9, first.Items.Count); Assert.Equal(3, second.Items.Count);
        Assert.Equal(12, first.Filter.Tong);
        Assert.Empty(first.Items.Select(x => x.Id).Intersect(second.Items.Select(x => x.Id)));
        var other = await ProposalRegressionTests.Seed(db);
        Assert.DoesNotContain((await ProposalRegressionTests.Service(db, other.Learner).TrangLienHeAsync("TatCa", 1)).Items, x => x.GiaSuId == pair.Tutor);
        var position = await ProposalRegressionTests.Service(db, pair.Learner).ViTriLienHeAsync(second.Items.Last().Id);
        Assert.Equal("LichSu", position.Muc); Assert.Equal(2, position.Trang);
    }

    [Fact]
    public void Service_validation_does_not_expose_English_attribute_defaults()
    {
        var error = Assert.Throws<LoiNghiepVu>(() => Rules.ValidateInput(new MissingText()));
        Assert.Equal("LoiNhan", error.Truong);
        Assert.Equal("Lời nhắn không được để trống.", error.Message);
        error = Assert.Throws<LoiNghiepVu>(() => Rules.ValidateInput(new MissingText { LoiNhan = "Nội dung quá dài" }));
        Assert.Contains("5 ký tự", error.Message);
    }

    private sealed class MissingText
    {
        [Required, StringLength(5)] public string LoiNhan { get; set; } = "";
    }
}

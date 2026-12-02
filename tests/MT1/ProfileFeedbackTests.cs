using System.Security.Claims;
using EduConnect.Mvc.Areas.NhuCau.Services;
using EduConnect.Mvc.Data;
using EduConnect.Mvc.Infrastructure;
using EduConnect.Mvc.Models;
using Microsoft.AspNetCore.Http;
using Microsoft.EntityFrameworkCore;
using Xunit;

[Trait("Category", "Integration")]
public sealed class ProfileFeedbackTests
{
    [Fact]
    public async Task Feedback_follows_saved_content_not_resubmission_whitespace_or_file_names()
    {
        await using var db = ProposalRegressionTests.Open();
        var seed = await ProposalRegressionTests.Seed(db);
        var admin = Guid.NewGuid();
        await IdentityFixture.SeedAsync(db, new NguoiThamGia { Id = admin, HoTen = "Quản trị hồ sơ", LoaiNguoi = "QuanTri" });
        var h = await db.Set<HoSoGiaSu>().SingleAsync(x => x.GiaSuId == seed.Tutor);
        h.DangHienThi = false; h.TrangThaiDuyet = "ChoDuyet";
        var proof = Proof(seed.Tutor, h.Id, 'A'); db.Add(proof); await db.SaveChangesAsync();
        h.MinhChungTrinhDoId = proof.Id; await db.SaveChangesAsync();
        var tutor = Service(db, seed.Tutor);
        await Service(db, admin).DuyetCoGopYAsync(h.Id, Convert.ToBase64String(h.RowVersion), false, "Bổ sung thông tin.", false,
            new() { ["MoTa"] = "Nêu rõ cách tổ chức buổi học.", ["TrinhDo"] = "Tải bằng rõ thông tin." });
        var model = await tutor.LayDeSuaAsync();
        Assert.Equal(2, model.GopYCanSua.Count);
        await Assert.ThrowsAsync<LoiNghiepVu>(() => tutor.DoiTrangThaiAsync("GuiDuyet", model.RowVersion!));
        var original = model.MoTa;
        model.MoTa += "  \n";
        await tutor.CapNhatAsync(model);
        Assert.Equal(2, (await tutor.LayDeSuaAsync()).GopYCanSua.Count);
        var identical = Proof(seed.Tutor, h.Id, 'A'); db.Add(identical); await db.SaveChangesAsync();
        model = await tutor.LayDeSuaAsync(); model.MinhChungTrinhDoId = identical.Id;
        model.MoTa = original + " Tôi chuẩn bị nội dung và bài tập theo mục tiêu từng buổi.";
        await tutor.CapNhatAsync(model);
        model = await tutor.LayDeSuaAsync();
        Assert.Single(model.GopYCanSua); Assert.Contains("TrinhDo", model.GopYCanSua.Keys);
        model.MoTa = original; await tutor.CapNhatAsync(model);
        Assert.Equal(2, (await tutor.LayDeSuaAsync()).GopYCanSua.Count);
        var replacement = Proof(seed.Tutor, h.Id, 'B'); db.Add(replacement); await db.SaveChangesAsync();
        model = await tutor.LayDeSuaAsync(); model.MinhChungTrinhDoId = replacement.Id;
        model.MoTa = original + " Tôi hướng dẫn, cho học sinh luyện tập và kiểm tra cuối buổi.";
        await tutor.CapNhatAsync(model);
        model = await tutor.LayDeSuaAsync(); Assert.Empty(model.GopYCanSua);
        await tutor.DoiTrangThaiAsync("GuiDuyet", model.RowVersion!);
        Assert.Empty((await tutor.LayDeSuaAsync()).GopYCanSua);
        h = await db.Set<HoSoGiaSu>().SingleAsync(x => x.Id == h.Id);
        await Service(db, admin).DuyetAsync(h.Id, Convert.ToBase64String(h.RowVersion), true, null);
        Assert.Empty((await tutor.LayDeSuaAsync()).GopYCanSua);
    }

    [Fact]
    public async Task Legacy_field_notes_survive_an_unchanged_save()
    {
        await using var db = ProposalRegressionTests.Open();
        var seed = await ProposalRegressionTests.Seed(db);
        var admin = Guid.NewGuid();
        await IdentityFixture.SeedAsync(db, new NguoiThamGia { Id = admin, HoTen = "Quản trị hồ sơ", LoaiNguoi = "QuanTri" });
        var h = await db.Set<HoSoGiaSu>().SingleAsync(x => x.GiaSuId == seed.Tutor);
        h.DangHienThi = false; h.TrangThaiDuyet = "ChoDuyet";
        var proof = Proof(seed.Tutor, h.Id, 'A'); db.Add(proof); await db.SaveChangesAsync();
        h.MinhChungTrinhDoId = proof.Id; await db.SaveChangesAsync();
        await Service(db, admin).DuyetAsync(h.Id, Convert.ToBase64String(h.RowVersion), false, "Giới thiệu: Bổ sung cách dạy.");
        var service = Service(db, seed.Tutor); var input = await service.LayDeSuaAsync();
        Assert.Contains("MoTa", input.GopYCanSua.Keys);
        await service.CapNhatAsync(input);
        Assert.Contains("MoTa", (await service.LayDeSuaAsync()).GopYCanSua.Keys);
        input = await service.LayDeSuaAsync(); input.MoTa += " Tôi điều chỉnh nội dung theo khả năng của học sinh.";
        await service.CapNhatAsync(input);
        Assert.Empty((await service.LayDeSuaAsync()).GopYCanSua);
    }

    private static TepDinhKem Proof(Guid tutor, Guid profile, char checksum) => new()
    { Id = Guid.NewGuid(), NguoiTaiLenId = tutor, HoSoGiaSuId = profile, TenGoc = "bang-cap.png", TenLuuTru = Guid.NewGuid() + ".png", LoaiNoiDung = "image/png", KichThuoc = 100, Checksum = new string(checksum, 64), TrangThaiQuet = "Sach" };

    private sealed class FixedContext : IHttpContextAccessor { public HttpContext? HttpContext { get; set; } }

    private static HoSoGiaSuService Service(AppDbContext db, Guid actor)
    {
        var context = new DefaultHttpContext { User = new ClaimsPrincipal(new ClaimsIdentity([new Claim(ClaimTypes.NameIdentifier, actor.ToString())], "Test")) };
        var current = new NguoiDungHienTaiService(db, new FixedContext { HttpContext = context });
        var files = new TepService(db, current, new QuyenLopHocService(db, current), new LocalEnv());
        return new(db, current, new MonHocCatalog(db), files, new ThongBaoService(db, current));
    }
}

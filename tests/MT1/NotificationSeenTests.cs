using System.Security.Claims;
using EduConnect.Mvc.Data;
using EduConnect.Mvc.Infrastructure;
using EduConnect.Mvc.Models;
using Microsoft.AspNetCore.Http;
using Microsoft.EntityFrameworkCore;
using Xunit;

[Trait("Category", "Integration")]
public sealed class NotificationSeenTests
{
    private static ThongBaoService Service(AppDbContext db, Guid actor)
    {
        var http = new DefaultHttpContext { User = new ClaimsPrincipal(new ClaimsIdentity([new Claim(ClaimTypes.NameIdentifier, actor.ToString())], "Test")) };
        return new(db, new NguoiDungHienTaiService(db, new HttpContextAccessor { HttpContext = http }));
    }

    [Fact]
    public async Task Viewing_section_clears_only_its_badge_and_keeps_unread_items_and_later_events()
    {
        await using var db = ProposalRegressionTests.Open();
        var seed = await ProposalRegressionTests.Seed(db);
        var target = Guid.NewGuid();
        Service(db, seed.Learner).Tao(seed.Learner, "LichHoc", target, "Có lịch mới.");
        Service(db, seed.Learner).Tao(seed.Learner, "NhuCau", Guid.NewGuid(), "Cần sửa nhu cầu.");
        Service(db, seed.Tutor).Tao(seed.Tutor, "LichHoc", target, "Có lịch mới.");
        await db.SaveChangesAsync();
        var ids = await Service(db, seed.Learner).ChuaDocIdsAsync();
        var cutoff = DateTimeOffset.UtcNow;
        Service(db, seed.Learner).Tao(seed.Learner, "LichHoc", target, "Cập nhật vừa đến sau khi tải trang.");
        await db.SaveChangesAsync();
        await Service(db, seed.Learner).XemMucAsync("classes", cutoff, ids.ToArray());
        var sections = await Service(db, seed.Learner).ChuaDocTheoMucAsync();
        Assert.Equal(1, sections["classes"]); Assert.Equal(1, sections["needs"]);
        Assert.Equal(3, await Service(db, seed.Learner).ChuaDocAsync());
        Assert.Equal(1, (await Service(db, seed.Tutor).ChuaDocTheoMucAsync())["classes"]);
        var status = Assert.Single(await Service(db, seed.Learner).TrangThaiHienThiAsync([target]));
        Assert.True(status.Moi); Assert.Equal(2, status.ChuaDoc);
        await Service(db, seed.Learner).DocDoiTuongAsync("LopHoc", target, cutoff, ids.ToArray());
        Assert.Equal(2, await Service(db, seed.Learner).ChuaDocAsync());
        status = Assert.Single(await Service(db, seed.Learner).TrangThaiHienThiAsync([target]));
        Assert.True(status.Moi); Assert.Equal(1, status.ChuaDoc);
    }

    [Fact]
    public async Task Seen_item_stays_unread_until_opened_and_repeated_reads_are_idempotent()
    {
        await using var db = ProposalRegressionTests.Open();
        var seed = await ProposalRegressionTests.Seed(db); var target = Guid.NewGuid();
        Service(db, seed.Learner).Tao(seed.Learner, "KetNoi", target, "Có đề xuất lớp mới.");
        await db.SaveChangesAsync();
        var ids = await Service(db, seed.Learner).ChuaDocIdsAsync(); var cutoff = DateTimeOffset.UtcNow.AddSeconds(1);
        // Timestamp precision of existing notification rows is seconds.
        var item = await db.Set<ThongBao>().SingleAsync(x => x.DoiTuongId == target);
        item.TaoLuc = DateTimeOffset.UtcNow.AddSeconds(-2); await db.SaveChangesAsync(); cutoff = DateTimeOffset.UtcNow;
        await Service(db, seed.Learner).XemMucAsync("connections", cutoff, ids.ToArray());
        Assert.False((await Service(db, seed.Learner).ChuaDocTheoMucAsync()).ContainsKey("connections"));
        var status = Assert.Single(await Service(db, seed.Learner).TrangThaiHienThiAsync([target]));
        Assert.False(status.Moi); Assert.Equal(1, status.ChuaDoc);
        await Service(db, seed.Learner).DocDoiTuongAsync("KetNoi", target, cutoff, ids.ToArray());
        var events = await db.Set<SuKienChoXuLy>().CountAsync(x => x.LoaiSuKien == "ThongBaoDaDoc");
        await Service(db, seed.Learner).DocDoiTuongAsync("KetNoi", target, cutoff, ids.ToArray());
        Assert.Equal(events, await db.Set<SuKienChoXuLy>().CountAsync(x => x.LoaiSuKien == "ThongBaoDaDoc"));
        Assert.Empty(await Service(db, seed.Learner).TrangThaiHienThiAsync([target]));
        Assert.Equal(0, await Service(db, seed.Learner).ChuaDocAsync());
    }
}

using System.Reflection;
using EduConnect.Mvc.Areas.TimKiem.Services;
using EduConnect.Mvc.Areas.TimKiem.ViewModels;
using EduConnect.Mvc.Data;
using EduConnect.Mvc.Models;
using Microsoft.EntityFrameworkCore;
using Xunit;

namespace EduConnect.IntegrationCurrent.Demo;

/// <summary>
/// Demo chạy riêng UT-039 (EF InMemory) và IT-001 (SQL Server).
/// IT-001 dùng Fixture/SQL Server được cấu hình trong IntegrationCurrent.
/// </summary>
public sealed class SelectedCasesDemo
{
    [Fact(DisplayName = "UT-039 | Tách đúng môn và lịch của nhiều nhu cầu")]
    [Trait("TestCaseId", "UT-039")]
    public async Task UT_039()
    {
        var options = new DbContextOptionsBuilder<AppDbContext>()
            .UseInMemoryDatabase($"UT-039-{Guid.NewGuid():N}")
            .Options;

        await using var db = new AppDbContext(options);
        _ = db.Model;

        var n1 = Guid.Parse("00000000-0000-0000-0000-000000000101");
        var n2 = Guid.Parse("00000000-0000-0000-0000-000000000102");
        db.AddRange(
            new MonHoc { Id = 1, TenMon = "Toán" },
            new MonHoc { Id = 2, TenMon = "Lý" },
            new MonHoc { Id = 3, TenMon = "Anh" },
            new NhuCauMonHoc { NhuCauId = n1, MonHocId = 2 },
            new NhuCauMonHoc { NhuCauId = n1, MonHocId = 1 },
            new KhungGioRanh
            {
                Id = Guid.NewGuid(), NhuCauId = n1, ThuTrongTuan = 1,
                GioBatDau = new TimeOnly(18, 0), GioKetThuc = new TimeOnly(19, 0)
            });
        await db.SaveChangesAsync();
        db.ChangeTracker.Clear();

        var rows = new List<UngVienViewModel>
        {
            new() { Id = n1, MonHocId = 9, TenMon = "Tên cũ" },
            new() { Id = n2, MonHocId = 3, TenMon = "Cũ" }
        };
        var service = new TimKiemService(db, null!);
        var slotsMethod = typeof(TimKiemService).GetMethod(
            "SlotsAsync", BindingFlags.Instance | BindingFlags.NonPublic)!;
        var pending = (Task)slotsMethod.Invoke(service, [rows, CancellationToken.None])!;
        await pending;

        Assert.Equal(new[] { 1, 2 }, rows[0].MonHocIds);
        Assert.Equal("Toán, Lý", rows[0].TenMon);
        var n1Slot = Assert.Single(rows[0].Slots);
        Assert.Equal(1, n1Slot.ThuTrongTuan);
        Assert.Equal(new TimeOnly(18, 0), n1Slot.GioBatDau);
        Assert.Equal(new TimeOnly(19, 0), n1Slot.GioKetThuc);

        Assert.Equal(new[] { 3 }, rows[1].MonHocIds);
        Assert.Equal("Anh", rows[1].TenMon);
        Assert.Empty(rows[1].Slots);
        Assert.DoesNotContain(db.ChangeTracker.Entries(), entry =>
            entry.State is EntityState.Added or EntityState.Modified or EntityState.Deleted);
    }

    [Fact(DisplayName = "IT-001 | Một tài khoản chỉ có một vai trò")]
    [Trait("TestCaseId", "IT-001")]
    public async Task IT_001()
    {
        await using var fixture = new Fixture("IT-001-Demo");
        await fixture.Init();
        await Cases.SqlContracts(fixture, "db_role");
    }
}

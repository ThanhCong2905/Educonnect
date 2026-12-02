using EduConnect.Mvc.Infrastructure;
using EduConnect.Mvc.Models;
using Microsoft.EntityFrameworkCore;
using Xunit;

[Trait("Category", "Integration")]
public sealed class NormalizationTests
{
    [Fact]
    public async Task Physical_schema_has_one_source_for_need_subject_scope_and_assignment_class()
    {
        await using var db = ProposalRegressionTests.Open();
        await db.Database.OpenConnectionAsync();
        await using var command = db.Database.GetDbConnection().CreateCommand();
        command.CommandText = """
            SELECT COUNT(*) FROM sys.tables WHERE is_ms_shipped=0;
            SELECT COUNT(*) FROM sys.tables WHERE name='NhuCauMonHoc';
            SELECT COUNT(*) FROM sys.columns WHERE object_id=OBJECT_ID('dbo.HoSoGiaSuMonDay') AND name IN('PhamViDay','MatNaKhoi','PhanKhoaHoc');
            SELECT COUNT(*) FROM sys.columns WHERE object_id=OBJECT_ID('dbo.BaiTapGiao') AND name='LopHocId';
            """;
        await using var reader = await command.ExecuteReaderAsync();
        foreach (var expected in new[] { 50, 0, 0, 0 })
        {
            Assert.True(await reader.ReadAsync());
            Assert.Equal(expected, reader.GetInt32(0));
            await reader.NextResultAsync();
        }
    }

    [Fact]
    public async Task Scope_rows_preserve_parts_per_grade_without_persisting_a_list()
    {
        await using var db = ProposalRegressionTests.Open();
        await using var transaction = await db.Database.BeginTransactionAsync();
        var seed = await ProposalRegressionTests.Seed(db);
        var profile = await db.Set<HoSoGiaSu>().SingleAsync(x => x.GiaSuId == seed.Tutor);
        var science = await db.Set<MonHoc>().SingleAsync(x => x.TenMon == PhamViMonHoc.KhoaHocTuNhien);
        db.Add(new HoSoGiaSuMonDay { HoSoGiaSuId = profile.Id, MonHocId = science.Id, HocPhiDeXuat = 100000, DonViHocPhi = "VND/Gio" });
        db.AddRange(
            new HoSoGiaSuPhamVi { HoSoGiaSuId = profile.Id, MonHocId = science.Id, KhoiLop = 6, PhanKienThuc = 2 },
            new HoSoGiaSuPhamVi { HoSoGiaSuId = profile.Id, MonHocId = science.Id, KhoiLop = 8, PhanKienThuc = 3 });
        await db.SaveChangesAsync();
        var stored = await db.Set<HoSoGiaSuMonDay>().AsNoTracking().SingleAsync(x => x.HoSoGiaSuId == profile.Id && x.MonHocId == science.Id);
        Assert.Equal("Lớp 6, Lớp 8", stored.PhamViDay);
        Assert.True(PhamViMonHoc.PhuHop(6, 2, stored.MatNaKhoi, stored.PhanKhoaHoc));
        Assert.False(PhamViMonHoc.PhuHop(8, 2, stored.MatNaKhoi, stored.PhanKhoaHoc));
        Assert.True(PhamViMonHoc.PhuHop(8, 4, stored.MatNaKhoi, stored.PhanKhoaHoc));
        Assert.Equal(2, await db.Set<HoSoGiaSuPhamVi>().CountAsync(x => x.HoSoGiaSuId == profile.Id && x.MonHocId == science.Id));
    }

    [Fact]
    public async Task Removing_a_subject_removes_its_scope_but_keeps_the_profile()
    {
        await using var db = ProposalRegressionTests.Open();
        await using var transaction = await db.Database.BeginTransactionAsync();
        var seed = await ProposalRegressionTests.Seed(db);
        var profile = await db.Set<HoSoGiaSu>().SingleAsync(x => x.GiaSuId == seed.Tutor);
        var subject = await db.Set<HoSoGiaSuMonDay>().SingleAsync(x => x.HoSoGiaSuId == profile.Id);
        db.Remove(subject);
        await db.SaveChangesAsync();
        Assert.False(await db.Set<HoSoGiaSuPhamVi>().AnyAsync(x => x.HoSoGiaSuId == profile.Id));
        Assert.True(await db.Set<HoSoGiaSu>().AnyAsync(x => x.Id == profile.Id));
    }
}

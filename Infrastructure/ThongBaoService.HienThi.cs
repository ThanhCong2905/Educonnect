using System.Text.Json;
using EduConnect.Mvc.Models;
using Microsoft.EntityFrameworkCore;

namespace EduConnect.Mvc.Infrastructure;

public sealed partial class ThongBaoService
{
    private static readonly IReadOnlyDictionary<string, string[]> LoaiTheoMuc = new Dictionary<string, string[]>
    {
        ["connections"] = ["KetNoi", "LoiMoiLop"],
        ["classes"] = ["LichHoc", "BaiTap", "ThanhVien", "NhacViec", "PhanHoi"],
        ["reports"] = ["BaoCao", "KiemDuyet"],
        ["account"] = ["HoSo", "TaiKhoan", "LienKetTaiKhoan", "DanhGiaDoiTac"],
        ["needs"] = ["NhuCau"]
    };

    public async Task XemMucAsync(string muc, DateTimeOffset denLuc, Guid[] ids)
    {
        Rules.Check(LoaiTheoMuc.ContainsKey(muc), "Mục thông báo không hợp lệ.");
        var me = await current.HienTaiAsync();
        var now = DateTimeOffset.UtcNow;
        Rules.Check(denLuc > DateTimeOffset.MinValue && denLuc <= now, "Thời điểm xem không hợp lệ.");
        var types = LoaiTheoMuc[muc];
        Rules.Check(ids.Length <= 5000, "Có quá nhiều thông báo trong một lượt xem.");
        await using var tx = await db.Database.BeginTransactionAsync();
        var count = await db.Set<ThongBao>().Where(x => x.NguoiNhanId == me.Id && x.DaDocLuc == null && x.DaXemLuc == null
            && ids.Contains(x.Id) && types.Contains(x.LoaiThongBao)).ExecuteUpdateAsync(s => s.SetProperty(x => x.DaXemLuc, now));
        if (count > 0)
            TaoSuKienDaXem(me.Id, now);
        await db.SaveChangesAsync();
        await tx.CommitAsync();
    }

    public sealed record TrangThaiCapNhat(Guid Id, bool Moi, int ChuaDoc);

    public async Task<List<TrangThaiCapNhat>> TrangThaiHienThiAsync(Guid[] ids)
    {
        Rules.Check(ids.Length <= 100, "Có quá nhiều nội dung cần kiểm tra.");
        if (ids.Length == 0)
            return [];
        var me = await current.HienTaiAsync();
        var rows = await db.Set<ThongBao>().AsNoTracking().Where(x => x.NguoiNhanId == me.Id && x.DaDocLuc == null)
            .Select(x => new
            {
                Direct = x.DoiTuongId,
                x.DaXemLuc,
                Container = x.LoaiThongBao == "BaiTap"
                    ? db.Set<BaiTapGiao>().Where(b => b.Id == x.DoiTuongId).Select(b => (Guid?)b.LopHocId).FirstOrDefault() ?? x.DoiTuongId
                    : x.LoaiThongBao == "NhacViec"
                    ? db.Set<LichHoc>().Where(b => b.Id == x.DoiTuongId).Select(b => (Guid?)b.LopHocId).FirstOrDefault() ?? x.DoiTuongId
                    : x.DoiTuongId
            }).Where(x => ids.Contains(x.Direct) || ids.Contains(x.Container)).ToListAsync();
        return ids.Distinct().Select(id => new TrangThaiCapNhat(id,
            rows.Any(x => (x.Direct == id || x.Container == id) && x.DaXemLuc == null),
            rows.Count(x => x.Direct == id || x.Container == id))).Where(x => x.ChuaDoc > 0).ToList();
    }

    public async Task DocDoiTuongAsync(string loai, Guid id, DateTimeOffset denLuc, Guid[] ids)
    {
        Rules.Check(ids.Length <= 5000, "Có quá nhiều thông báo trong một lượt đọc.");
        var types = loai switch
        {
            "LopHoc" => new[] { "LichHoc", "ThanhVien", "KetNoi", "PhanHoi" },
            "BaoCao" => new[] { "BaoCao", "KiemDuyet" },
            _ when Loai.Contains(loai) => new[] { loai },
            _ => throw new LoiNghiepVu("Loại thông báo không hợp lệ.")
        };
        var me = await current.HienTaiAsync();
        var now = DateTimeOffset.UtcNow;
        Rules.Check(denLuc > DateTimeOffset.MinValue && denLuc <= now, "Thời điểm đọc không hợp lệ.");
        await using var tx = await db.Database.BeginTransactionAsync();
        var count = await db.Set<ThongBao>().Where(x => x.NguoiNhanId == me.Id && x.DaDocLuc == null
            && x.DoiTuongId == id && ids.Contains(x.Id) && types.Contains(x.LoaiThongBao))
            .ExecuteUpdateAsync(s => s.SetProperty(x => x.DaDocLuc, now).SetProperty(x => x.DaXemLuc, x => x.DaXemLuc ?? now));
        if (count > 0)
            TaoSuKienDaXem(me.Id, now);
        await db.SaveChangesAsync();
        await tx.CommitAsync();
    }

    public async Task<List<Guid>> ChuaDocIdsAsync()
    {
        var me = await current.HienTaiAsync();
        return await db.Set<ThongBao>().Where(x => x.NguoiNhanId == me.Id && x.DaDocLuc == null).OrderByDescending(x => x.TaoLuc).Select(x => x.Id).Take(5000).ToListAsync();
    }

    private void TaoSuKienDaXem(Guid recipient, DateTimeOffset now) => db.Add(new SuKienChoXuLy
    {
        Id = Guid.NewGuid(),
        LoaiSuKien = "ThongBaoDaDoc",
        DuLieuToiThieu = JsonSerializer.Serialize(new { recipient, target = Guid.Empty }),
        TaoLuc = now,
        TrangThai = "ChoXuLy"
    });
}

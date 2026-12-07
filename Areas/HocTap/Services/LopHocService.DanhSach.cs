using EduConnect.Mvc.Infrastructure;
using EduConnect.Mvc.Models;
using EduConnect.Mvc.ViewModels;
using Microsoft.EntityFrameworkCore;

namespace EduConnect.Mvc.Areas.HocTap.Services;

public sealed partial class LopHocService
{
    public async Task<(List<LopHoc> Items, PhanNhomDanhSachViewModel Filter)> TrangAsync(string muc, int trang)
    {
        Rules.Check(muc is "DangHoatDong" or "TamDung" or "DaKetThuc" or "DaHuy" or "TatCa", "Chọn trạng thái lớp học hợp lệ.");
        Rules.Check(trang is >= 1 and <= 100000, "Số trang phải từ 1 đến 100.000.");
        if (muc == "DaHuy") muc = "DaKetThuc";
        var me = await current.HienTaiAsync();
        var query = db.Set<LopHoc>().AsNoTracking().Where(c => c.GiaSuId == me.Id || c.BenHocId == me.Id || db.Set<ThanhVienLopHoc>().Any(m => m.LopHocId == c.Id && m.TaiKhoanId == me.Id && m.TrangThaiDuyet == "DaDuyet" && m.RoiLopLuc == null && db.Set<LienKetPhuHuynhHocSinh>().Any(l => l.Id == m.LienKetId && l.TrangThai == "DaLienKet")));
        var counts = await query.GroupBy(x => x.TrangThai).Select(g => new { State = g.Key, Count = g.Count() }).ToDictionaryAsync(x => x.State, x => x.Count);
        var tabs = new List<TrangThaiDanhSach> {
            new("DangHoatDong", "Đang học", counts.GetValueOrDefault("DangHoatDong")),
            new("TamDung", "Tạm dừng", counts.GetValueOrDefault("TamDung")),
            new("DaKetThuc", "Đã kết thúc", counts.GetValueOrDefault("DaKetThuc") + counts.GetValueOrDefault("DaHuy")),
            new("TatCa", "Tất cả", counts.Values.Sum()) };
        if (muc != "TatCa")
            query = muc == "DaKetThuc"
                ? query.Where(x => x.TrangThai == "DaKetThuc" || x.TrangThai == "DaHuy")
                : query.Where(x => x.TrangThai == muc);
        var total = tabs.Single(x => x.Ma == muc).SoLuong;
        trang = Math.Min(trang, Math.Max(1, (total + 8) / 9));
        return (await query.OrderBy(x => x.TenLop).ThenBy(x => x.Id).Skip((trang - 1) * 9).Take(9).ToListAsync(), new(muc, trang, total, tabs));
    }
}

using EduConnect.Mvc.Areas.NhuCau.ViewModels;
using EduConnect.Mvc.Areas.TimKiem.ViewModels;
using EduConnect.Mvc.Data;
using EduConnect.Mvc.Infrastructure;
using EduConnect.Mvc.Models;
using Microsoft.EntityFrameworkCore;

namespace EduConnect.Mvc.Areas.NhuCau.Services;

internal sealed class HoSoCongKhaiQuery(AppDbContext db)
{
    public IQueryable<HoSoGiaSu> CongKhai() => db.Set<HoSoGiaSu>().AsNoTracking().Where(h => h.DangHienThi && h.TrangThaiDuyet == "DaDuyet" && !db.Set<BienPhapQuanTri>().Any(b => b.LoaiDoiTuong == "HoSoGiaSu" && b.DoiTuongId == h.Id && b.GoLuc == null && b.Loai == "AnNoiDung") && (h.DayTrucTuyen || h.DayTrucTiep)
        && db.Set<GiaSu>().Any(g => g.TaiKhoanId == h.GiaSuId) && db.Set<NguoiThamGia>().Any(u => u.Id == h.GiaSuId && u.LoaiNguoi == "GiaSu")
        && db.Set<HoSoGiaSuMonDay>().Any(d => d.HoSoGiaSuId == h.Id)
        && !db.Set<HoSoGiaSuMonDay>().Any(d => d.HoSoGiaSuId == h.Id && (d.HocPhiDeXuat == null || d.DonViHocPhi == null || !db.Set<MonHoc>().Any(m => m.Id == d.MonHocId && m.DangSuDung))));
    public async Task<List<HoSoGiaSuCongKhaiViewModel>> LayDanhSachAsync(List<HoSoGiaSu> hs, CancellationToken huy)
    {
        var ids = hs.Select(h => h.Id).ToList();
        var owners = hs.Select(h => h.GiaSuId).ToList();
        var people = await db.Users.AsNoTracking().Where(u => owners.Contains(u.Id)).Select(u => new { u.Id, u.HoTen, u.AnhDaiDien }).ToDictionaryAsync(x => x.Id, huy);
        var reviews = await EduConnect.Mvc.Areas.DanhGia.Services.DanhGiaDoiTacService.CongKhai(db)
            .Where(review => owners.Contains(review.NguoiNhanId)).GroupBy(review => review.NguoiNhanId)
            .Select(group => new { Id = group.Key, Rating = group.Average(review => (decimal)review.SoSao), Count = group.Count() })
            .ToDictionaryAsync(group => group.Id, huy);
        var learners = await db.Set<LopHoc>().AsNoTracking().Where(lop => owners.Contains(lop.GiaSuId) && lop.TrangThai != "DaHuy")
            .GroupBy(lop => lop.GiaSuId).Select(group => new { Id = group.Key, Count = group.Select(lop => lop.BenHocId).Distinct().Count() })
            .ToDictionaryAsync(group => group.Id, huy);
        var subjects = await (from d in db.Set<HoSoGiaSuMonDay>()
                              join m in db.Set<MonHoc>() on d.MonHocId equals m.Id
                              where ids.Contains(d.HoSoGiaSuId)
                              select new
                              {
                                  d.HoSoGiaSuId,
                                  Subject = d,
                                  m.TenMon
                              }).ToListAsync(huy);
        return hs.Select(h =>
        {
            var monDay = subjects.Where(s => s.HoSoGiaSuId == h.Id).OrderBy(s => s.TenMon).Select(s => new MonDayCongKhai
            {
                MonHocId = s.Subject.MonHocId,
                TenMon = s.TenMon,
                PhamViDay = PhamViMonHoc.MoTaPhamVi(s.Subject.PhamViDay, s.Subject.PhanKhoaHoc),
                MatNaKhoi = s.Subject.MatNaKhoi,
                PhanKhoaHoc = s.Subject.PhanKhoaHoc,
                HocPhi = s.Subject.HocPhiDeXuat,
                DonVi = s.Subject.DonViHocPhi
            }).ToList();
            return new HoSoGiaSuCongKhaiViewModel
            {
                Id = h.Id,
                ChuSoHuuId = h.GiaSuId,
                LoaiNguoi = "GiaSu",
                HoTen = people[h.GiaSuId].HoTen,
                DiemDanhGia = reviews.GetValueOrDefault(h.GiaSuId)?.Rating,
                SoDanhGia = reviews.GetValueOrDefault(h.GiaSuId)?.Count ?? 0,
                SoBenHoc = learners.GetValueOrDefault(h.GiaSuId)?.Count ?? 0,
                AnhDaiDienUrl = people[h.GiaSuId].AnhDaiDien == null ? null : $"/TaiKhoan/Anh/{h.GiaSuId}",
                TrinhDo = h.TrinhDo,
                ChuyenMon = h.ChuyenMon,
                KinhNghiem = h.KinhNghiem,
                MoTa = h.MoTa,
                KhuVuc = h.KhuVuc,
                PhuongXa = h.PhuongXa,
                KhuVucGiaSu = h.KhuVuc,
                DayTrucTuyen = h.DayTrucTuyen,
                DayTrucTiep = h.DayTrucTiep,
                HinhThucHoc = h.DayTrucTuyen && h.DayTrucTiep ? "CaHai" : h.DayTrucTuyen ? "TrucTuyen" : "TrucTiep",
                TaoLuc = h.DuyetLuc ?? DateTimeOffset.MinValue,
                MonTheoHoSo = monDay,
                MonDay = monDay.Select(m => m.TenMon).ToList()
            };
        }).ToList();
    }
}

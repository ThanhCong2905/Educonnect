using System.Data;
using EduConnect.Mvc.Areas.DanhGia.ViewModels;
using EduConnect.Mvc.Infrastructure;
using EduConnect.Mvc.Models;
using Microsoft.EntityFrameworkCore;

namespace EduConnect.Mvc.Areas.DanhGia.Services;

public sealed partial class DanhGiaDoiTacService
{
    private async Task<Dictionary<Guid, DanhGiaNguCanh>> NguCanhAsync(IReadOnlyCollection<DanhGiaDoiTac> reviews)
    {
        var ids = reviews.Select(x => x.Id).ToArray();
        var rows = await (from review in db.Set<DanhGiaDoiTac>().AsNoTracking()
                          join sender in db.Users on review.NguoiGuiId equals sender.Id
                          join recipient in db.Users on review.NguoiNhanId equals recipient.Id
                          join classroom in db.Set<LopHoc>() on review.LopHocId equals classroom.Id
                          join subject in db.Set<MonHoc>() on classroom.MonHocId equals subject.Id
                          where ids.Contains(review.Id)
                          select new
                          {
                              review.Id,
                              Sender = sender.HoTen,
                              Recipient = recipient.HoTen,
                              Subject = subject.TenMon,
                              Edited = db.Set<LichSuDanhGiaDoiTac>().Where(h => h.DanhGiaId == review.Id && h.NguoiSuaId == review.NguoiGuiId)
                                  .Max(h => (DateTimeOffset?)h.ThayDoiLuc)
                          }).ToListAsync();
        return rows.ToDictionary(x => x.Id, x => new DanhGiaNguCanh(x.Sender, x.Recipient, x.Subject, x.Edited));
    }

    public async Task<DanhGiaCongKhaiPage> DaGuiAsync(int trang = 1)
    {
        Rules.Check(trang is >= 1 and <= 100000, "Trang không hợp lệ.");
        var me = await current.HienTaiAsync();
        Rules.Check(me.LoaiNguoi is "HocSinh" or "PhuHuynh", "Chỉ bên học có danh sách đánh giá đã gửi.", 403);
        var query = DanhGiaChoGiaSu(db).AsNoTracking().Where(x => x.NguoiGuiId == me.Id);
        var items = await query.OrderByDescending(x => x.GuiLuc).ThenBy(x => x.Id).Skip((trang - 1) * 10).Take(10).ToListAsync();
        return new DanhGiaCongKhaiPage
        {
            TaiKhoanId = me.Id,
            HoTen = me.HoTen,
            DaGui = true,
            NguCanh = await NguCanhAsync(items),
            DanhGia = new Page<DanhGiaDoiTac> { Trang = trang, KichThuocTrang = 10, Total = await query.CountAsync(), Items = items }
        };
    }

    public async Task<DanhGiaDoiTacViewModel> LayDeSuaAsync(Guid id)
    {
        var me = await current.HienTaiAsync();
        var review = await DanhGiaChoGiaSu(db).AsNoTracking().SingleOrDefaultAsync(x => x.Id == id && x.NguoiGuiId == me.Id)
            ?? throw new LoiNghiepVu("Không tìm thấy đánh giá của bạn.", 404);
        var classroom = await rights.KiemTraQuyenXemAsync(review.LopHocId);
        await KiemTraDieuKienAsync(classroom, me.Id);
        return new()
        {
            Id = review.Id,
            MaLop = review.LopHocId,
            SoSao = review.SoSao,
            NhanXet = review.NhanXet,
            RowVersion = Convert.ToBase64String(review.RowVersion)
        };
    }

    public async Task CapNhatAsync(DanhGiaDoiTacViewModel input)
    {
        input.NhanXet = input.NhanXet?.Trim() ?? "";
        Rules.ValidateInput(input);
        Rules.Check(input.Id.HasValue && !string.IsNullOrWhiteSpace(input.RowVersion), "Tải lại đánh giá trước khi sửa.");
        Rules.Check(input.XacNhanRiengTu, "Vui lòng đồng ý với phạm vi hiển thị và xác nhận nhận xét không chứa thông tin riêng tư.", field: nameof(input.XacNhanRiengTu));
        var me = await current.HienTaiAsync();
        await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.Serializable);
        var classroom = await GiaoDichNghiepVu.KhoaLopAsync(db, input.MaLop);
        await GiaoDichNghiepVu.KiemTraTaiKhoanAsync(db, me.Id);
        await KiemTraDieuKienAsync(classroom, me.Id);
        var review = await DanhGiaChoGiaSu(db).SingleOrDefaultAsync(x => x.Id == input.Id && x.NguoiGuiId == me.Id && x.LopHocId == classroom.Id)
            ?? throw new LoiNghiepVu("Không tìm thấy đánh giá của bạn.", 404);
        Rules.Check(review.RowVersion.SequenceEqual(Rules.Version(input.RowVersion)), "Đánh giá đã thay đổi. Hãy tải lại trước khi lưu.", 409);
        Rules.Concurrency(db, review, input.RowVersion);
        if (review.SoSao != input.SoSao || review.NhanXet != input.NhanXet)
        {
            var now = await GiaoDichNghiepVu.GioMayChuAsync(db);
            LuuLichSu(review, me.Id, now);
            review.SoSao = input.SoSao;
            review.NhanXet = input.NhanXet;
            notices.Tao(review.NguoiNhanId, "DanhGiaDoiTac", review.Id, me.HoTen + " đã chỉnh sửa đánh giá về bạn.");
            await db.SaveChangesAsync();
        }
        await tx.CommitAsync();
    }
}

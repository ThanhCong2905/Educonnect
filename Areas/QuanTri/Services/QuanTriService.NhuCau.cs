using System.Data;
using EduConnect.Mvc.Areas.QuanTri.ViewModels;
using EduConnect.Mvc.Infrastructure;
using EduConnect.Mvc.Models;
using Microsoft.EntityFrameworkCore;

namespace EduConnect.Mvc.Areas.QuanTri.Services;

public sealed partial class QuanTriService
{
    public async Task<Page<NhuCauHauKiemRow>> LayNhuCauHauKiemAsync(int trang = 1, string? q = null,
        string? state = null, bool? dangAn = null, bool canXemXet = false, CancellationToken huy = default)
    {
        await rights.KiemTraAsync("XuLyBaoCao");
        Rules.Check(trang is >= 1 and <= 100000 && (q?.Length ?? 0) <= 100, "Trang hoặc từ khóa không hợp lệ.");
        Rules.Check(state == null || state is "DangMo" or "DaDong", "Chọn trạng thái đang mở hoặc đã đóng.");
        q = q?.Trim();
        var query = LayHangHauKiem(DateTimeOffset.UtcNow.AddDays(-7));
        if (q?.Length > 0)
            query = query.Where(row => row.HoTen.Contains(q) || row.NhuCau.MucTieu!.Contains(q));
        if (state != null)
            query = query.Where(row => row.NhuCau.TrangThai == state);
        if (dangAn.HasValue)
            query = query.Where(row => row.DangAn == dangAn.Value);
        if (canXemXet)
            return await LayNhuCauCanXemXetAsync(query, trang, 20, huy);
        var items = await query.OrderByDescending(row => row.NhuCau.TaoLuc).ThenBy(row => row.NhuCau.Id)
            .Skip((trang - 1) * 20).Take(20).ToListAsync(huy);
        await DanhDauNhuCauAsync(items, huy);
        return new Page<NhuCauHauKiemRow>
        {
            Trang = trang,
            KichThuocTrang = 20,
            Total = await query.CountAsync(huy),
            Items = items
        };
    }

    public async Task<NhuCauHauKiemViewModel> XemNhuCauHauKiemAsync(Guid id)
    {
        await rights.KiemTraAsync("XuLyBaoCao");
        var need = await db.Set<NhuCauHoc>().AsNoTracking()
            .SingleOrDefaultAsync(x => x.Id == id && x.LoaiNhuCau == "TimGiaSu" && x.TrangThai != "BanNhap")
            ?? throw new LoiNghiepVu("Không tìm thấy nhu cầu đã đăng.", 404);
        var subjects = need.CacMonHocId.ToList();
        var row = await LayHangHauKiem(DateTimeOffset.UtcNow.AddDays(-7)).SingleAsync(item => item.NhuCau.Id == id);
        await DanhDauNhuCauAsync([row], default);
        return new NhuCauHauKiemViewModel
        {
            NhuCau = need,
            HoTen = row.HoTen,
            DauHieu = row.DauHieu,
            MonHoc = string.Join(", ", await db.Set<MonHoc>().Where(x => subjects.Contains(x.Id)).OrderBy(x => x.Id).Select(x => x.TenMon).ToListAsync()),
            KhungGio = await db.Set<KhungGioRanh>().AsNoTracking().Where(x => x.NhuCauId == id).OrderBy(x => x.ThuTrongTuan).ThenBy(x => x.GioBatDau).ToListAsync(),
            BienPhap = await db.Set<BienPhapQuanTri>().AsNoTracking().Where(x => x.LoaiDoiTuong == "NhuCauHoc" && x.DoiTuongId == id).OrderByDescending(x => x.ApDungLuc).ToListAsync(),
            BaoCao = await db.Set<BaoCaoViPham>().AsNoTracking().Where(x => x.LoaiDoiTuong == "NhuCauHoc" && x.DoiTuongId == id).OrderByDescending(x => x.GuiLuc).ToListAsync(),
            LichSu = await db.Set<NhatKyQuanTri>().AsNoTracking().Where(x => x.LoaiDoiTuong == "NhuCauHoc" && x.DoiTuongId == id.ToString()).OrderByDescending(x => x.ThoiDiem).Take(20).ToListAsync()
        };
    }

    public async Task XuLyNhuCauAsync(XuLyNhuCauViewModel input)
    {
        Rules.ValidateInput(input);
        var actor = await rights.KiemTraAsync("XuLyBaoCao");
        await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.Serializable);
        await GiaoDichNghiepVu.KhoaQuanTriAsync(db, actor, "XuLyBaoCao");
        var need = await db.Set<NhuCauHoc>().FromSqlInterpolated($"SELECT * FROM dbo.NhuCauHoc WITH(UPDLOCK,HOLDLOCK) WHERE Id={input.Id}").SingleOrDefaultAsync()
            ?? throw new LoiNghiepVu("Không tìm thấy nhu cầu.", 404);
        Rules.Check(need.TrangThai != "BanNhap" && need.LoaiNhuCau == "TimGiaSu", "Chỉ hậu kiểm nhu cầu đã đăng.", 409);
        Rules.Check(need.ChuSoHuuId != actor, "Nội dung liên quan đến bạn cần quản trị khác xem xét.", 403);
        Rules.Concurrency(db, need, input.RowVersion);
        var now = await GiaoDichNghiepVu.GioMayChuAsync(db);
        if (input.QuyetDinh == "AnNoiDung")
        {
            Rules.Check(!await db.Set<BienPhapQuanTri>().AnyAsync(x => x.LoaiDoiTuong == "NhuCauHoc" && x.DoiTuongId == need.Id && x.Loai == "AnNoiDung" && x.GoLuc == null),
                "Nhu cầu đã được ẩn. Xem lại biện pháp đang áp dụng.", 409);
            db.Add(new BienPhapQuanTri
            {
                LoaiDoiTuong = "NhuCauHoc",
                DoiTuongId = need.Id,
                Loai = "AnNoiDung",
                LyDo = input.LyDo.Trim(),
                NguoiApDungId = actor,
                ApDungLuc = now
            });
        }
        var detail = await NhuCauGopY.TaoAsync(db, need, input.LyDo, input.GopY);
        db.Entry(need).Property(x => x.MucTieu).IsModified = true;
        rights.GhiNhatKy(actor, input.QuyetDinh == "AnNoiDung" ? "AnNhuCau" : "YeuCauChinhSuaNhuCau", "NhuCauHoc", need.Id, chiTiet: detail);
        notices.Tao(need.ChuSoHuuId, "NhuCau", need.Id, input.QuyetDinh == "AnNoiDung"
            ? "Nhu cầu đã được ẩn khỏi tìm kiếm. Mở Nhu cầu của tôi để xem lý do và chỉnh sửa."
            : "Quản trị đề nghị bạn chỉnh sửa nhu cầu. Mở Nhu cầu của tôi để xem nội dung cần bổ sung.");
        await db.SaveChangesAsync();
        await tx.CommitAsync();
    }
}

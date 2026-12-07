using System.Data;
using System.Text.Json;
using EduConnect.Mvc.Areas.KetNoi.ViewModels;
using EduConnect.Mvc.Data;
using EduConnect.Mvc.Infrastructure;
using EduConnect.Mvc.Models;
using Microsoft.EntityFrameworkCore;
namespace EduConnect.Mvc.Areas.KetNoi.Services;

public sealed partial class KetNoiService(AppDbContext db, NguoiDungHienTaiService current, ThongBaoService notices)
{
    public async Task<Dictionary<Guid, LopHoc>> LopTheoLienHeAsync()
    {
        var user = await current.HienTaiAsync();
        var rows = await (from lop in db.Set<LopHoc>().AsNoTracking()
                          join request in db.Set<YeuCauKetNoiLopHoc>() on lop.YeuCauKetNoiId equals request.Id
                          where lop.TrangThai == "DangHoatDong"
                              && (lop.GiaSuId == user.Id || lop.BenHocId == user.Id)
                          orderby lop.Id
                          select new
                          {
                              request.LienHeId,
                              Lop = lop
                          }).ToListAsync();
        return rows.GroupBy(x => x.LienHeId).ToDictionary(group => group.Key, group => group.First().Lop);
    }

    private async Task KiemTraLopDangHoatDongAsync(Guid contact, CancellationToken huy)
    {
        await db.Set<YeuCauLienHe>()
            .FromSqlInterpolated($"SELECT * FROM dbo.YeuCauLienHe WITH (UPDLOCK,HOLDLOCK) WHERE Id={contact}")
            .AsNoTracking().SingleAsync(huy);
        var connected = await (from lop in db.Set<LopHoc>()
                               join request in db.Set<YeuCauKetNoiLopHoc>() on lop.YeuCauKetNoiId equals request.Id
                               where request.LienHeId == contact && lop.TrangThai == "DangHoatDong"
                               select lop.Id).AnyAsync(huy);
        Rules.Check(!connected, "Hai bên đã có lớp đang hoạt động. Hãy mở lớp học để tiếp tục.", 409);
    }

    public async Task<Dictionary<Guid, Guid>> HoiThoaiLienHeAsync()
    {
        var u = await current.HienTaiAsync();
        return await db.Set<CuocHoiThoai>().Where(c => c.LoaiHoiThoai == "TruocKetNoi" && c.LienHeId != null && (c.GiaSuId == u.Id || c.BenHocId == u.Id) && db.Set<YeuCauLienHe>().Any(h => h.Id == c.LienHeId && h.TrangThai == "ChapNhan")).ToDictionaryAsync(c => c.LienHeId!.Value, c => c.Id);
    }
    public async Task<Guid?> HoiThoaiAsync(Guid id)
    {
        var u = await current.HienTaiAsync();
        return await db.Set<CuocHoiThoai>().Where(c => c.LienHeId == id && c.LoaiHoiThoai == "TruocKetNoi" && (c.GiaSuId == u.Id || c.BenHocId == u.Id) && db.Set<YeuCauLienHe>().Any(h => h.Id == id && h.TrangThai == "ChapNhan")).Select(c => (Guid?)c.Id).FirstOrDefaultAsync();
    }
    public async Task<(List<YeuCauLienHe> Contacts, List<YeuCauKetNoiLopHoc> Requests)> LayAsync()
    {
        var u = await current.HienTaiAsync();
        return (await db.Set<YeuCauLienHe>().AsNoTracking().Where(x => x.GiaSuId == u.Id || x.BenHocId == u.Id).OrderByDescending(x => x.GuiLuc).ToListAsync(), await db.Set<YeuCauKetNoiLopHoc>().AsNoTracking().Where(x => x.GiaSuId == u.Id || x.BenHocId == u.Id).OrderByDescending(x => x.GuiLuc).ToListAsync());
    }
    public async Task<YeuCauLienHe?> LienHeVoiAsync(Guid other)
    {
        var u = await current.HienTaiAsync();
        return await db.Set<YeuCauLienHe>().AsNoTracking().Where(x => (x.GiaSuId == u.Id && x.BenHocId == other || x.BenHocId == u.Id && x.GiaSuId == other) && (x.TrangThai == "ChapNhan" || x.TrangThai == "ChoPhanHoi")).FirstOrDefaultAsync();
    }
    public async Task GuiLienHeAsync(GuiLienHeInput m)
    {
        Rules.ValidateInput(m);
        var u = await current.HienTaiAsync();
        var other = await db.Set<NguoiThamGia>().SingleOrDefaultAsync(x => x.Id == m.DoiTuongId) ?? throw new LoiNghiepVu("Người nhận không tồn tại.");
        Rules.Check(u.Id != other.Id && (u.LoaiNguoi == "GiaSu") != (other.LoaiNguoi == "GiaSu"), "Liên hệ cần một gia sư và một bên học.");
        var tutor = u.LoaiNguoi == "GiaSu" ? u.Id : other.Id;
        var learner = u.LoaiNguoi == "GiaSu" ? other.Id : u.Id;
        await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.Serializable);
        Rules.Check((u.LoaiNguoi is "GiaSu" or "HocSinh" or "PhuHuynh") && (other.LoaiNguoi is "GiaSu" or "HocSinh" or "PhuHuynh"), "Vai trò không được gửi liên hệ.", 403);
        await HoSoLock.KhoaAsync(db, tutor);
        Rules.Check(!await db.Set<BienPhapQuanTri>().AnyAsync(b => b.LoaiDoiTuong == "HoSoGiaSu" && b.GoLuc == null && b.Loai == "AnNoiDung" && db.Set<HoSoGiaSu>().Any(h => h.Id == b.DoiTuongId && h.GiaSuId == tutor)), "Hồ sơ hiện đang bị hạn chế tiếp nhận liên hệ mới.", 409);
        Rules.Check(await db.Set<HoSoGiaSu>().AnyAsync(h => h.GiaSuId == tutor && h.DangHienThi && h.TrangThaiDuyet == "DaDuyet" && (h.DayTrucTuyen || h.DayTrucTiep)
            && db.Set<HoSoGiaSuMonDay>().Any(d => d.HoSoGiaSuId == h.Id)
            && !db.Set<HoSoGiaSuMonDay>().Any(d => d.HoSoGiaSuId == h.Id && (d.HocPhiDeXuat == null || d.DonViHocPhi == null || !db.Set<MonHoc>().Any(m => m.Id == d.MonHocId && m.DangSuDung)))), "Hồ sơ gia sư đã ẩn hoặc chưa đủ điều kiện nhận liên hệ mới.", 409);
        Rules.Check(!await db.Set<YeuCauLienHe>().AnyAsync(x => x.GiaSuId == tutor && x.BenHocId == learner && (x.TrangThai == "ChapNhan" || x.TrangThai == "ChoPhanHoi")), "Hai bên đã liên hệ hoặc đang chờ phản hồi.");
        var id = Guid.NewGuid();
        db.Add(new YeuCauLienHe { Id = id, GiaSuId = tutor, BenHocId = learner, NguoiGuiId = u.Id, LoiNhan = m.LoiNhan.Trim(), TrangThai = "ChoPhanHoi", GuiLuc = DateTimeOffset.UtcNow });
        notices.Tao(other.Id, "KetNoi", id, u.HoTen + " gửi yêu cầu liên hệ.");
        await db.SaveChangesAsync();
        await tx.CommitAsync();
    }
    public async Task PhanHoiLienHeAsync(Guid id, string action, string version)
    {
        Rules.Check(action is "ChapNhan" or "TuChoi" or "DaRut", "Phản hồi không hợp lệ.");
        var u = await current.HienTaiAsync();
        await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.Serializable);
        var r = await db.Set<YeuCauLienHe>().SingleOrDefaultAsync(x => x.Id == id && (x.GiaSuId == u.Id || x.BenHocId == u.Id)) ?? throw new LoiNghiepVu("Không có quyền phản hồi.", 403);
        Rules.Check(r.TrangThai == "ChoPhanHoi", "Yêu cầu đã được xử lý.", 409);
        Rules.Check(action == "DaRut" ? r.NguoiGuiId == u.Id : r.NguoiGuiId != u.Id, "Không có quyền phản hồi.", 403);
        Rules.Concurrency(db, r, version);
        r.TrangThai = action;
        if (action != "DaRut")
        {
            r.NguoiPhanHoiId = u.Id;
            r.PhanHoiLuc = DateTimeOffset.UtcNow;
        }
        await db.SaveChangesAsync();
        if (action == "ChapNhan" && !await db.Set<CuocHoiThoai>().AnyAsync(c => c.LienHeId == id && c.LoaiHoiThoai == "TruocKetNoi"))
        {
            var room = new CuocHoiThoai { Id = Guid.NewGuid(), LoaiHoiThoai = "TruocKetNoi", GiaSuId = r.GiaSuId, BenHocId = r.BenHocId, LienHeId = id, TaoLuc = DateTimeOffset.UtcNow };
            db.Add(room);
            db.Add(new TinNhan { Id = Guid.NewGuid(), CuocHoiThoaiId = room.Id, NguoiGuiId = r.NguoiGuiId, NoiDung = r.LoiNhan, GuiLuc = r.GuiLuc, MaThaoTac = r.Id });
        }
        notices.Tao(u.Id == r.GiaSuId ? r.BenHocId : r.GiaSuId, "KetNoi", id, u.HoTen + ": " + Rules.Label(action) + " liên hệ.");
        await db.SaveChangesAsync();
        await tx.CommitAsync();
    }
    private async Task<YeuCauLienHe> AcceptedAsync(Guid id, bool tutor)
    {
        var u = await current.HienTaiAsync();
        Rules.Check(tutor ? u.LoaiNguoi == "GiaSu" : u.LoaiNguoi != "GiaSu", "Vai trò không được thực hiện thao tác này.", 403);
        var contact = await db.Set<YeuCauLienHe>().SingleOrDefaultAsync(x => x.Id == id)
            ?? throw new LoiNghiepVu("Không tìm thấy liên hệ.", 404);
        Rules.Check(tutor ? contact.GiaSuId == u.Id : contact.BenHocId == u.Id,
            "Bạn không có quyền sử dụng liên hệ này.", 403);
        Rules.Check(contact.TrangThai == "ChapNhan", "Cần liên hệ được chấp nhận trước.", 403);
        await GiaoDichNghiepVu.KiemTraTaiKhoanAsync(db, contact.GiaSuId);
        await GiaoDichNghiepVu.KiemTraTaiKhoanAsync(db, contact.BenHocId);
        return contact;
    }
    public async Task<Guid> GuiYeuCauAsync(GuiYeuCauInput m, CancellationToken huy = default)
    {
        Rules.ValidateInput(m);
        var c = await AcceptedAsync(m.LienHeId, false);
        var u = await current.HienTaiAsync(huy);
        await using var tx = await db.Database.BeginTransactionAsync(huy);
        await KiemTraLopDangHoatDongAsync(m.LienHeId, huy);
        await db.Database.ExecuteSqlInterpolatedAsync($"EXEC dbo.usp_GuiYeuCauKetNoi @LienHeId={m.LienHeId},@BenHocId={u.Id},@LoiNhan={m.LoiNhan},@NhuCauId={m.NhuCauId}", huy);
        var target = await db.Set<YeuCauKetNoiLopHoc>().Where(x => x.LienHeId == m.LienHeId && x.TrangThai == "ChoGiaSu").OrderByDescending(x => x.GuiLuc).Select(x => x.Id).FirstAsync(huy);
        notices.Tao(c.GiaSuId, "KetNoi", target, "Có yêu cầu kết nối mới.");
        await db.SaveChangesAsync(huy);
        await tx.CommitAsync(huy);
        return target;
    }
    public async Task<List<NhuCauHoc>> NhuCauDeXuatAsync(Guid contact)
    {
        var me = await current.HienTaiAsync();
        var relation = await AcceptedAsync(contact, me.LoaiNguoi == "GiaSu");
        return await db.Set<NhuCauHoc>().AsNoTracking().Where(need => need.ChuSoHuuId == relation.BenHocId && need.LoaiNhuCau == "TimGiaSu" && need.TrangThai == "DangMo"
            && !db.Set<BienPhapQuanTri>().Any(b => b.LoaiDoiTuong == "NhuCauHoc" && b.DoiTuongId == need.Id && b.Loai == "AnNoiDung" && b.GoLuc == null))
            .OrderByDescending(need => need.TaoLuc).ToListAsync();
    }

    public async Task<List<MonHoc>> MonDeXuatAsync(Guid contact)
    {
        var me = await current.HienTaiAsync();
        var relation = await AcceptedAsync(contact, me.LoaiNguoi == "GiaSu");
        return await (from subject in db.Set<MonHoc>() join taught in db.Set<HoSoGiaSuMonDay>() on subject.Id equals taught.MonHocId join profile in db.Set<HoSoGiaSu>() on taught.HoSoGiaSuId equals profile.Id where profile.GiaSuId == relation.GiaSuId && subject.DangSuDung select subject).AsNoTracking().ToListAsync();
    }

    public async Task<Dictionary<Guid, List<SlotInput>>> LichNhuCauDeXuatAsync(Guid contact)
    {
        var needs = await NhuCauDeXuatAsync(contact);
        var ids = needs.Select(need => need.Id).ToList();
        var slots = await db.Set<KhungGioRanh>().AsNoTracking().Where(slot => ids.Contains(slot.NhuCauId))
            .OrderBy(slot => (slot.ThuTrongTuan + 6) % 7).ThenBy(slot => slot.GioBatDau).ThenBy(slot => slot.Id)
            .ToListAsync();
        return slots.GroupBy(slot => slot.NhuCauId).ToDictionary(group => group.Key,
            group => group.Select(slot => new SlotInput { ThuTrongTuan = slot.ThuTrongTuan, GioBatDau = slot.GioBatDau, GioKetThuc = slot.GioKetThuc }).ToList());
    }

    public async Task<DeXuatLopViewModel> LayDeXuatAsync(Guid contact, Guid? id)
    {
        var viewer = await current.HienTaiAsync();
        Rules.Check(viewer.LoaiNguoi == "GiaSu", "Bên học gửi nhu cầu để gia sư chuẩn bị đề xuất lớp.", 403);
        var relation = await AcceptedAsync(contact, true);
        var learnerName = await db.Set<NguoiThamGia>().Where(x => x.Id == relation.BenHocId && x.LoaiNguoi == "HocSinh").Select(x => x.HoTen).FirstOrDefaultAsync() ?? "";
        if (id == null)
            return new()
            {
                LienHeId = contact,
                TenNguoiHoc = learnerName
            };
        var u = await current.HienTaiAsync();
        var r = await db.Set<YeuCauKetNoiLopHoc>().AsNoTracking().SingleOrDefaultAsync(x => x.Id == id && x.LienHeId == contact && (x.GiaSuId == u.Id || x.BenHocId == u.Id)) ?? throw new LoiNghiepVu("Không có yêu cầu này.", 404);
        Rules.Check(r.TrangThai != "NhuCauDaKetNoi", "Nhu cầu đã được kết nối. Đề nghị này đã kết thúc.", 409);
        var slots = await db.Set<KhungGioDeXuat>().Where(x => x.YeuCauKetNoiId == id).Select(x => new SlotInput { ThuTrongTuan = x.ThuTrongTuan, GioBatDau = x.GioBatDau, GioKetThuc = x.GioKetThuc }).ToListAsync();
        var need = await db.Set<NhuCauHoc>().AsNoTracking().SingleOrDefaultAsync(x => x.Id == r.NhuCauId);
        if (slots.Count == 0 && r.NguoiDeXuatId == null && need != null)
            slots = await db.Set<KhungGioRanh>().AsNoTracking().Where(slot => slot.NhuCauId == need.Id)
                .OrderBy(slot => (slot.ThuTrongTuan + 6) % 7).ThenBy(slot => slot.GioBatDau).ThenBy(slot => slot.Id)
                .Select(slot => new SlotInput { ThuTrongTuan = slot.ThuTrongTuan, GioBatDau = slot.GioBatDau, GioKetThuc = slot.GioKetThuc }).ToListAsync();
        var duration = slots.Count > 0 ? (int)(slots[0].GioKetThuc - slots[0].GioBatDau).TotalMinutes : 0;
        var sameDuration = duration is > 0 and <= 480 && slots.All(slot => (slot.GioKetThuc - slot.GioBatDau).TotalMinutes == duration);
        return new()
        {
            Id = id,
            TenNguoiHoc = r.TenNguoiHoc ?? need?.TenNguoiHoc ?? learnerName,
            LienHeId = contact,
            NhuCauId = r.NhuCauId,
            RowVersion = Convert.ToBase64String(r.RowVersion),
            TenLop = r.TenLopDuKien ?? "",
            MonHocId = r.MonHocId ?? need?.MonHocId ?? 1,
            MucTieu = r.MucTieu ?? need?.MucTieu ?? "",
            SoBuoiTuan = r.SoBuoiTuan ?? need?.SoBuoiTuan ?? 1,
            ThoiLuongPhut = r.ThoiLuongPhut ?? (sameDuration ? duration : 90),
            BatDauHocLuc = r.BatDauHocLuc?.ToOffset(TimeSpan.FromHours(7)).DateTime ?? DateTime.Today.AddDays(2),
            HinhThucHoc = r.HinhThucHoc ?? (need?.HinhThucHoc == "CaHai" ? "" : need?.HinhThucHoc ?? "TrucTuyen"),
            DiaDiem = r.DiaDiem ?? need?.DiaChiChiTiet,
            HocPhi = r.HocPhi ?? need?.HocPhiDuKien ?? 0,
            DonViHocPhi = r.DonViHocPhi ?? need?.DonViHocPhi ?? "VND/Gio",
            LichRanh = slots.Count == 0 ? [new()] : slots
        };
    }
    public async Task<Guid> GuiDeXuatAsync(DeXuatLopViewModel m, CancellationToken huy = default)
    {
        Rules.ValidateInput(m);
        var u = await current.HienTaiAsync(huy);
        Rules.Check(u.LoaiNguoi == "GiaSu", "Chỉ gia sư được gửi biểu mẫu đề xuất lớp.", 403);
        var c = await AcceptedAsync(m.LienHeId, u.LoaiNguoi == "GiaSu");
        Rules.FeeCheck(m.HocPhi, m.DonViHocPhi);
        Rules.Check(m.HocPhi >= 0 && decimal.Truncate(m.HocPhi) == m.HocPhi, "Học phí phải là số VND nguyên không âm; nhập 0 nếu học miễn phí.", field: "HocPhi");
        Rules.Slots(m.LichRanh);
        Rules.Check(m.LichRanh.Count == m.SoBuoiTuan && m.LichRanh.All(s => (s.GioKetThuc - s.GioBatDau).TotalMinutes == m.ThoiLuongPhut), "Số khung giờ và thời lượng phải khớp điều kiện lớp.");
        Rules.Check(Rules.Local(m.BatDauHocLuc) > DateTimeOffset.UtcNow, "Ngày bắt đầu phải ở tương lai.", field: nameof(m.BatDauHocLuc));
        Rules.Check(m.HinhThucHoc != "TrucTiep" || !string.IsNullOrWhiteSpace(m.DiaDiem), "Nhập địa điểm học trực tiếp.", field: nameof(m.DiaDiem));
        if (m.NhuCauId != null)
            Rules.Check(await db.Set<NhuCauHoc>().AnyAsync(n => n.Id == m.NhuCauId && n.ChuSoHuuId == c.BenHocId && n.LoaiNhuCau == "TimGiaSu" && n.TrangThai == "DangMo"), "Nhu cầu phải thuộc bên học và đang mở.");
        var json = JsonSerializer.Serialize(m.LichRanh);
        var start = Rules.Local(m.BatDauHocLuc);
        var rv = Rules.SqlVersion(m.Id == null ? null : m.RowVersion);
        await using var tx = await db.Database.BeginTransactionAsync(huy);
        await KiemTraLopDangHoatDongAsync(m.LienHeId, huy);
        await db.Database.ExecuteSqlInterpolatedAsync($"EXEC dbo.usp_GuiDeXuatLop @LienHeId={m.LienHeId},@GiaSuId={c.GiaSuId},@TenLop={m.TenLop},@MonHocId={m.MonHocId},@MucTieu={m.MucTieu},@SoBuoiTuan={m.SoBuoiTuan},@ThoiLuongPhut={m.ThoiLuongPhut},@BatDauHocLuc={start},@HinhThucHoc={m.HinhThucHoc},@HocPhi={m.HocPhi},@DonViHocPhi={m.DonViHocPhi},@KhungGioJson={json},@DiaDiem={m.DiaDiem},@NhuCauId={m.NhuCauId},@YeuCauId={m.Id},@RowVersionCu={rv},@NguoiThucHienId={u.Id},@TenNguoiHoc={m.TenNguoiHoc}", huy);
        var target = await db.Set<YeuCauKetNoiLopHoc>().Where(x => x.LienHeId == m.LienHeId && x.NguoiDeXuatId == u.Id && (x.TrangThai == "ChoBenHoc" || x.TrangThai == "ChoGiaSu")).OrderByDescending(x => x.DeXuatLuc).Select(x => x.Id).FirstAsync(huy);
        notices.Tao(u.Id == c.GiaSuId ? c.BenHocId : c.GiaSuId, "KetNoi", target, "Có đề xuất lớp mới. Hãy xem lại điều kiện trước khi xác nhận.");
        await db.SaveChangesAsync(huy);
        await tx.CommitAsync(huy);
        return target;
    }
    public async Task<YeuCauKetNoiLopHoc> ChiTietAsync(Guid id)
    {
        var u = await current.HienTaiAsync();
        return await db.Set<YeuCauKetNoiLopHoc>().AsNoTracking().SingleOrDefaultAsync(x => x.Id == id && (x.GiaSuId == u.Id || x.BenHocId == u.Id)) ?? throw new LoiNghiepVu("Không tìm thấy yêu cầu.", 404);
    }
    public Task<List<KhungGioDeXuat>> KhungAsync(Guid id) => db.Set<KhungGioDeXuat>().Where(x => x.YeuCauKetNoiId == id).ToListAsync();
    public Task<Guid> ChapNhanAsync(Guid id, string version) => ChapNhanDeXuatAsync(id, version);

    public async Task<Guid> ChapNhanDeXuatAsync(Guid id, string version, CancellationToken huy = default)
    {
        var u = await current.HienTaiAsync(huy);
        await using var tx = await db.Database.BeginTransactionAsync(huy);
        var resource = "EduConnect:ChapNhan:" + id;
        await db.Database.ExecuteSqlInterpolatedAsync($"DECLARE @Result int; EXEC @Result=sys.sp_getapplock @Resource={resource}, @LockMode='Exclusive', @LockOwner='Transaction', @LockTimeout=15000; IF @Result<0 THROW 51152,N'Yêu cầu đang được xử lý, hãy thử lại.',1;", huy);
        var r = await ChiTietAsync(id);
        Rules.Check(r.BenHocId == u.Id, "Chỉ bên học được xác nhận đề xuất của gia sư để tạo lớp.", 403);
        Rules.Check(r.TrangThai != "NhuCauDaKetNoi", "Nhu cầu đã được kết nối. Đề nghị này đã kết thúc.", 409);
        Rules.Check(r.NguoiDeXuatId == r.GiaSuId, "Chỉ bên học được xác nhận đề xuất của gia sư để tạo lớp.", 403);
        if (r.TrangThai == "DaChapNhan")
            return await db.Set<LopHoc>().Where(x => x.YeuCauKetNoiId == id).Select(x => x.Id).SingleAsync();
        var rv = Rules.Version(version);
        await db.Database.ExecuteSqlInterpolatedAsync($"EXEC dbo.usp_ChapNhanDeXuatTaoLop @YeuCauId={id},@BenHocId={r.BenHocId},@RowVersionCu={rv},@NguoiThucHienId={u.Id}", huy);
        var c = await db.Set<LopHoc>().SingleAsync(x => x.YeuCauKetNoiId == id);
        notices.Tao(u.Id == r.GiaSuId ? r.BenHocId : r.GiaSuId, "KetNoi", c.Id, "Đề xuất được chấp nhận; lớp học đã được tạo.");
        await db.SaveChangesAsync(huy);
        await tx.CommitAsync(huy);
        return c.Id;
    }
    public async Task PhanHoiAsync(Guid id, string action, string version, CancellationToken huy = default)
    {
        Rules.Check(action is "DaRut" or "TuChoi", "Phản hồi không hợp lệ.");
        var u = await current.HienTaiAsync(huy);
        await using var tx = await db.Database.BeginTransactionAsync(huy);
        var r = await db.Set<YeuCauKetNoiLopHoc>()
            .FromSqlInterpolated($"SELECT * FROM dbo.YeuCauKetNoiLopHoc WITH (UPDLOCK,HOLDLOCK) WHERE Id={id}")
            .SingleOrDefaultAsync(x => x.GiaSuId == u.Id || x.BenHocId == u.Id, huy)
            ?? throw new LoiNghiepVu("Không có quyền.", 403);
        var now = await GioMayChuAsync(huy);
        Rules.Check(r.TrangThai is "ChoGiaSu" or "ChoBenHoc" && now < r.HetHanLuc, "Yêu cầu đã hết hiệu lực.", 409);
        var sender = r.NguoiDeXuatId ?? r.NguoiGuiId;
        Rules.Check(action == "DaRut" ? sender == u.Id : sender != u.Id, "Không có quyền phản hồi.", 403);
        Rules.Concurrency(db, r, version);
        r.TrangThai = action;
        notices.Tao(u.Id == r.GiaSuId ? r.BenHocId : r.GiaSuId, "KetNoi", id, "Yêu cầu kết nối: " + Rules.Label(action));
        await db.SaveChangesAsync(huy);
        await tx.CommitAsync(huy);
    }

    public Task TuChoiDeXuatAsync(Guid maYeuCau, string rowVersion) =>
        PhanHoiAsync(maYeuCau, "TuChoi", rowVersion);

    public Task RutYeuCauAsync(Guid maYeuCau, string rowVersion) =>
        PhanHoiAsync(maYeuCau, "DaRut", rowVersion);
}

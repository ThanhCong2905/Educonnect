using EduConnect.Mvc.Infrastructure;
using EduConnect.Mvc.Models;
using EduConnect.Mvc.ViewModels;
using Microsoft.EntityFrameworkCore;

namespace EduConnect.Mvc.Areas.KetNoi.Services;

public sealed partial class KetNoiService
{
    public async Task<(List<YeuCauLienHe> Items, PhanNhomDanhSachViewModel Filter)> TrangLienHeAsync(string muc, int trang)
    {
        Rules.Check(muc is "DangCho" or "ChapNhan" or "LichSu" or "TatCa", "Chọn nhóm liên hệ hợp lệ.");
        Rules.Check(trang is >= 1 and <= 100000, "Số trang phải từ 1 đến 100.000.");
        var me = await current.HienTaiAsync();
        var query = db.Set<YeuCauLienHe>().AsNoTracking().Where(x => x.GiaSuId == me.Id || x.BenHocId == me.Id);
        var counts = await query.GroupBy(x => x.TrangThai == "ChoPhanHoi" ? "DangCho" : x.TrangThai == "ChapNhan" ? "ChapNhan" : "LichSu")
            .Select(g => new { State = g.Key, Count = g.Count() }).ToDictionaryAsync(x => x.State, x => x.Count);
        var tabs = new List<TrangThaiDanhSach> {
            new("DangCho", "Chờ phản hồi", counts.GetValueOrDefault("DangCho")),
            new("ChapNhan", "Đã chấp nhận", counts.GetValueOrDefault("ChapNhan")),
            new("LichSu", "Lịch sử", counts.GetValueOrDefault("LichSu")),
            new("TatCa", "Tất cả", counts.Values.Sum()) };
        query = muc switch
        {
            "DangCho" => query.Where(x => x.TrangThai == "ChoPhanHoi"),
            "ChapNhan" => query.Where(x => x.TrangThai == "ChapNhan"),
            "LichSu" => query.Where(x => x.TrangThai != "ChoPhanHoi" && x.TrangThai != "ChapNhan"),
            _ => query
        };
        var total = tabs.Single(x => x.Ma == muc).SoLuong;
        trang = Math.Min(trang, Math.Max(1, (total + 8) / 9));
        return (await query.OrderByDescending(x => x.GuiLuc).ThenBy(x => x.Id).Skip((trang - 1) * 9).Take(9).ToListAsync(), new(muc, trang, total, tabs));
    }

    public async Task<(List<YeuCauKetNoiLopHoc> Items, PhanNhomDanhSachViewModel Filter)> TrangYeuCauAsync(string muc, int trang)
    {
        Rules.Check(muc is "DangCho" or "DaChapNhan" or "LichSu" or "TatCa", "Chọn nhóm yêu cầu kết nối hợp lệ.");
        Rules.Check(trang is >= 1 and <= 100000, "Số trang phải từ 1 đến 100.000.");
        var me = await current.HienTaiAsync();
        var now = DateTimeOffset.UtcNow;
        var query = db.Set<YeuCauKetNoiLopHoc>().AsNoTracking().Where(x => x.GiaSuId == me.Id || x.BenHocId == me.Id);
        var counts = await query.GroupBy(x => (x.TrangThai == "ChoGiaSu" || x.TrangThai == "ChoBenHoc") && x.HetHanLuc > now ? "DangCho" : x.TrangThai == "DaChapNhan" ? "DaChapNhan" : "LichSu")
            .Select(g => new { State = g.Key, Count = g.Count() }).ToDictionaryAsync(x => x.State, x => x.Count);
        var tabs = new List<TrangThaiDanhSach> {
            new("DangCho", "Đang chờ", counts.GetValueOrDefault("DangCho")),
            new("DaChapNhan", "Đã tạo lớp", counts.GetValueOrDefault("DaChapNhan")),
            new("LichSu", "Lịch sử", counts.GetValueOrDefault("LichSu")),
            new("TatCa", "Tất cả", counts.Values.Sum()) };
        query = muc switch
        {
            "DangCho" => query.Where(x => (x.TrangThai == "ChoGiaSu" || x.TrangThai == "ChoBenHoc") && x.HetHanLuc > now),
            "DaChapNhan" => query.Where(x => x.TrangThai == "DaChapNhan"),
            "LichSu" => query.Where(x => x.TrangThai != "DaChapNhan" && !((x.TrangThai == "ChoGiaSu" || x.TrangThai == "ChoBenHoc") && x.HetHanLuc > now)),
            _ => query
        };
        var total = tabs.Single(x => x.Ma == muc).SoLuong;
        trang = Math.Min(trang, Math.Max(1, (total + 8) / 9));
        return (await query.OrderByDescending(x => x.GuiLuc).ThenBy(x => x.Id).Skip((trang - 1) * 9).Take(9).ToListAsync(), new(muc, trang, total, tabs));
    }

    public async Task<List<YeuCauKetNoiLopHoc>> YeuCauTheoLienHeAsync(IReadOnlyList<Guid> contacts)
    {
        var me = await current.HienTaiAsync();
        return await db.Set<YeuCauKetNoiLopHoc>().AsNoTracking()
            .Where(x => contacts.Contains(x.LienHeId) && (x.GiaSuId == me.Id || x.BenHocId == me.Id))
            .OrderByDescending(x => x.GuiLuc).ToListAsync();
    }

    public async Task<List<YeuCauLienHe>> LienHeTheoYeuCauAsync(IReadOnlyList<Guid> ids)
    {
        var me = await current.HienTaiAsync();
        return await db.Set<YeuCauLienHe>().AsNoTracking().Where(x => ids.Contains(x.Id) && (x.GiaSuId == me.Id || x.BenHocId == me.Id)).ToListAsync();
    }
    public async Task<(string Muc, int Trang)> ViTriLienHeAsync(Guid id)
    {
        var me = await current.HienTaiAsync();
        var query = db.Set<YeuCauLienHe>().AsNoTracking().Where(x => x.GiaSuId == me.Id || x.BenHocId == me.Id);
        var contact = await query.SingleOrDefaultAsync(x => x.Id == id) ?? throw new LoiNghiepVu("Không tìm thấy liên hệ của bạn.", 404);
        var muc = contact.TrangThai == "ChoPhanHoi" ? "DangCho" : contact.TrangThai == "ChapNhan" ? "ChapNhan" : "LichSu";
        query = muc switch
        {
            "DangCho" => query.Where(x => x.TrangThai == "ChoPhanHoi"),
            "ChapNhan" => query.Where(x => x.TrangThai == "ChapNhan"),
            _ => query.Where(x => x.TrangThai != "ChoPhanHoi" && x.TrangThai != "ChapNhan")
        };
        var ids = await query.OrderByDescending(x => x.GuiLuc).ThenBy(x => x.Id).Select(x => x.Id).ToListAsync();
        return (muc, ids.IndexOf(id) / 9 + 1);
    }

}

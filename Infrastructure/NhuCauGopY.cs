using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using EduConnect.Mvc.Data;
using EduConnect.Mvc.Models;
using Microsoft.EntityFrameworkCore;

namespace EduConnect.Mvc.Infrastructure;

public static class NhuCauGopY
{
    public static readonly IReadOnlyDictionary<string, string> CacMuc = new Dictionary<string, string>
    {
        ["MonHoc"] = "Môn học và khối lớp",
        ["MucTieu"] = "Mục tiêu",
        ["SoBuoiTuan"] = "Số buổi mỗi tuần",
        ["HinhThucHoc"] = "Hình thức học",
        ["KhuVuc"] = "Khu vực và địa chỉ",
        ["HocPhi"] = "Học phí",
        ["NguoiHoc"] = "Thông tin người học",
        ["LichRanh"] = "Lịch rảnh"
    };

    public sealed record MucGopY(string NoiDung, string GiaTriGoc);
    public sealed record PhanHoi(string Loai, string LyDo, Dictionary<string, MucGopY> CacMuc);

    public static PhanHoi? Doc(string? detail)
    {
        if (string.IsNullOrWhiteSpace(detail) || !detail.TrimStart().StartsWith('{'))
            return null;
        try
        {
            var result = JsonSerializer.Deserialize<PhanHoi>(detail);
            return result is { Loai: "NhuCau", CacMuc: not null } ? result : null;
        }
        catch (JsonException) { return null; }
    }

    public static string MoTa(string detail) => Doc(detail) is { } data ? data.LyDo : detail;

    public static async Task<Dictionary<string, string>> GiaTriAsync(AppDbContext db, NhuCauHoc need)
    {
        var slots = await db.Set<KhungGioRanh>().AsNoTracking().Where(x => x.NhuCauId == need.Id)
            .OrderBy(x => x.ThuTrongTuan).ThenBy(x => x.GioBatDau).ThenBy(x => x.GioKetThuc)
            .Select(x => new { x.ThuTrongTuan, x.GioBatDau, x.GioKetThuc }).ToListAsync();
        var values = new Dictionary<string, object?>
        {
            ["MonHoc"] = new { need.MonHocId, need.KhoiLop, need.PhanKhoaHoc },
            ["MucTieu"] = ChuanHoa(need.MucTieu),
            ["SoBuoiTuan"] = need.SoBuoiTuan,
            ["HinhThucHoc"] = need.HinhThucHoc,
            ["KhuVuc"] = new { need.KhuVuc, need.PhuongXa, Address = ChuanHoa(need.DiaChiChiTiet) },
            ["HocPhi"] = new { Fee = need.HocPhiDuKien?.ToString("G29", System.Globalization.CultureInfo.InvariantCulture), need.DonViHocPhi },
            ["NguoiHoc"] = new { Name = ChuanHoa(need.TenNguoiHoc), need.TuoiNguoiHoc },
            ["LichRanh"] = slots
        };
        return values.ToDictionary(x => x.Key, x => Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(JsonSerializer.Serialize(x.Value)))));
    }

    public static async Task<string> TaoAsync(AppDbContext db, NhuCauHoc need, string reason, Dictionary<string, string> notes)
    {
        if (notes.Count == 0)
            return reason.Trim();
        Rules.Check(notes.All(x => CacMuc.ContainsKey(x.Key) && !string.IsNullOrWhiteSpace(x.Value) && x.Value.Length <= 300),
            "Chọn đúng mục và nhập góp ý tối đa 300 ký tự mỗi mục.");
        var values = await GiaTriAsync(db, need);
        var text = JsonSerializer.Serialize(new PhanHoi("NhuCau", reason.Trim(), notes.ToDictionary(x => x.Key, x => new MucGopY(x.Value.Trim(), values[x.Key]))),
            new JsonSerializerOptions { Encoder = System.Text.Encodings.Web.JavaScriptEncoder.Create(System.Text.Unicode.UnicodeRanges.All) });
        Rules.Check(text.Length <= 4000, "Góp ý quá dài. Hãy rút gọn nội dung.");
        return text;
    }

    public static async Task<Dictionary<string, string>> ChuaSuaAsync(AppDbContext db, NhuCauHoc need, string? detail)
    {
        var feedback = Doc(detail);
        if (feedback == null)
            return [];
        var values = await GiaTriAsync(db, need);
        return feedback.CacMuc.Where(x => values.GetValueOrDefault(x.Key) == x.Value.GiaTriGoc)
            .ToDictionary(x => x.Key, x => x.Value.NoiDung);
    }

    private static string ChuanHoa(string? value) => string.Join(" ", (value ?? "").Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries));
}

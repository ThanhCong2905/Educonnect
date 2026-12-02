using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using EduConnect.Mvc.Areas.QuanTri.ViewModels;
using EduConnect.Mvc.Models;
using EduConnect.Mvc.Infrastructure;
using Microsoft.EntityFrameworkCore;

namespace EduConnect.Mvc.Areas.NhuCau.Services;

public sealed partial class HoSoGiaSuService
{
    public static string MoTaGopY(string detail)
    {
        if (NhuCauGopY.Doc(detail) != null)
            return detail;
        try
        {
            var data = JsonSerializer.Deserialize<LanGopY>(detail);
            return data?.CacMuc == null ? detail : string.Join("\n", data.CacMuc.Select(x => HoSoDuyetFields.Labels.GetValueOrDefault(x.Key, x.Key) + ": " + x.Value.NoiDung));
        }
        catch (JsonException) { return detail; }
    }
    public sealed record GopYHoSo(string NoiDung, string GiaTriGoc);
    public sealed record LanGopY(Dictionary<string, GopYHoSo> CacMuc);

    private async Task<Dictionary<string, string>> GiaTriGopYAsync(HoSoGiaSu h)
    {
        var person = await db.Users.Where(x => x.Id == h.GiaSuId).Select(x => x.HoTen).SingleAsync();
        var subjects = await db.Set<HoSoGiaSuMonDay>().AsNoTracking().Where(x => x.HoSoGiaSuId == h.Id)
            .OrderBy(x => x.MonHocId).Select(x => new { x.MonHocId, x.PhamViDay, x.PhanKhoaHoc, x.HocPhiDeXuat, x.DonViHocPhi }).ToListAsync();
        var proofs = await db.Set<TepDinhKem>().AsNoTracking().Where(x => x.HoSoGiaSuId == h.Id)
            .Select(x => new { x.Id, x.Checksum }).ToListAsync();
        string Proof(Guid? id) => proofs.FirstOrDefault(x => x.Id == id)?.Checksum ?? "";
        var values = new Dictionary<string, object>
        {
            ["HoTen"] = ChuanHoa(person),
            ["TrinhDo"] = new { Value = ChuanHoa(h.TrinhDo), Proof = Proof(h.MinhChungTrinhDoId) },
            ["KinhNghiem"] = new { Value = ChuanHoa(h.KinhNghiem), Proof = Proof(h.MinhChungKinhNghiemId) },
            ["KhuVuc"] = new { h.KhuVuc, h.PhuongXa, Address = ChuanHoa(h.DiaChiChiTiet) },
            ["HinhThuc"] = new { h.DayTrucTuyen, h.DayTrucTiep },
            ["MoTa"] = ChuanHoa(h.MoTa),
            ["MonDay"] = subjects,
            ["TepKhac"] = proofs.Where(x => x.Id != h.MinhChungTrinhDoId && x.Id != h.MinhChungKinhNghiemId).Select(x => x.Checksum).Order().ToArray()
        };
        return values.ToDictionary(x => x.Key, x => Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(JsonSerializer.Serialize(x.Value)))));
    }

    private static Dictionary<string, string> DocGopYCu(string? reason) => HoSoDuyetFields.Labels
        .Select(field => (field.Key, Note: (reason ?? "").Split("\n\n").FirstOrDefault(line => line.StartsWith(field.Value + ":", StringComparison.Ordinal))?[(field.Value.Length + 1)..].Trim()))
        .Where(x => !string.IsNullOrWhiteSpace(x.Note)).ToDictionary(x => x.Key, x => x.Note!);

    private async Task<string?> TaoGopYAsync(HoSoGiaSu h, IReadOnlyDictionary<string, string>? notes)
    {
        if (notes == null || notes.Count == 0)
            return null;
        foreach (var (key, note) in notes)
            Rules.Check(HoSoDuyetFields.Labels.ContainsKey(key) && !string.IsNullOrWhiteSpace(note) && note.Length <= 300, "Góp ý hồ sơ không hợp lệ.");
        var values = await GiaTriGopYAsync(h);
        var json = JsonSerializer.Serialize(new LanGopY(notes.ToDictionary(x => x.Key, x => new GopYHoSo(x.Value.Trim(), values[x.Key]))), new JsonSerializerOptions { Encoder = System.Text.Encodings.Web.JavaScriptEncoder.Create(System.Text.Unicode.UnicodeRanges.All) });
        Rules.Check(json.Length <= 4000, "Góp ý quá dài. Hãy rút gọn nội dung.");
        return json;
    }

    private async Task<NhatKyQuanTri?> LanDuyetCuoiAsync(Guid id) => await db.Set<NhatKyQuanTri>().AsNoTracking()
        .Where(x => x.LoaiDoiTuong == "HoSoGiaSu" && x.DoiTuongId == id.ToString() && (x.HanhDong == "DuyetHoSo" || x.HanhDong == "GiuGopYHoSo"))
        .OrderByDescending(x => x.ThoiDiem).ThenByDescending(x => x.Id).FirstOrDefaultAsync();

    private async Task GiuGopYCuAsync(HoSoGiaSu h)
    {
        var review = await LanDuyetCuoiAsync(h.Id);
        if (review?.ChiTiet != null || review?.KetQua == "DaDuyet" || (review == null && h.NguoiDuyetId == null))
            return;
        var detail = await TaoGopYAsync(h, DocGopYCu(h.LyDoTuChoi));
        if (detail != null)
            db.Add(new NhatKyQuanTri { NguoiThucHienId = review?.NguoiThucHienId ?? h.NguoiDuyetId!.Value, HanhDong = "GiuGopYHoSo", LoaiDoiTuong = "HoSoGiaSu", DoiTuongId = h.Id.ToString(), KetQua = "CanChinhSua", ChiTiet = detail, ThoiDiem = DateTimeOffset.UtcNow, MaLienKetYeuCau = review?.MaLienKetYeuCau ?? Guid.NewGuid().ToString() });
    }

    private async Task<Dictionary<string, string>> GopYChuaSuaAsync(HoSoGiaSu h)
    {
        var review = await LanDuyetCuoiAsync(h.Id);
        if (review?.KetQua == "DaDuyet")
            return [];
        if (review?.ChiTiet == null)
            return DocGopYCu(h.LyDoTuChoi);
        LanGopY? feedback;
        try
        {
            feedback = JsonSerializer.Deserialize<LanGopY>(review.ChiTiet);
        }
        catch (JsonException) { return DocGopYCu(h.LyDoTuChoi); }
        if (feedback?.CacMuc == null)
            return [];
        var values = await GiaTriGopYAsync(h);
        return feedback.CacMuc.Where(x => values.GetValueOrDefault(x.Key) == x.Value.GiaTriGoc)
            .ToDictionary(x => x.Key, x => x.Value.NoiDung);
    }
}

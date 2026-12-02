using System.ComponentModel.DataAnnotations;
using EduConnect.Mvc.Infrastructure;
using EduConnect.Mvc.Models;

namespace EduConnect.Mvc.Areas.DanhGia.ViewModels;

public sealed class DanhGiaDoiTacViewModel
{
    public Guid? Id
    {
        get; set;
    }
    public string? RowVersion
    {
        get; set;
    }
    public Guid MaLop
    {
        get; set;
    }
    [Range(1, 5, ErrorMessage = "Chọn số sao từ 1 đến 5.")] public int SoSao { get; set; } = 5;
    [Required(ErrorMessage = "Nhập nhận xét về quá trình học."), StringLength(2000, MinimumLength = 10, ErrorMessage = "Nhận xét cần từ 10 đến 2.000 ký tự.")] public string NhanXet { get; set; } = "";
    public bool XacNhanRiengTu
    {
        get; set;
    }
}

public sealed class PhanHoiDoiTacViewModel
{
    public Guid DanhGiaId
    {
        get; set;
    }
    [Required, StringLength(2000)] public string NoiDung { get; set; } = "";
    [Required] public string RowVersion { get; set; } = "";
}

public sealed class TienDoViewModel
{
    public LopHoc Lop { get; set; } = null!;
    public int SoBuoiDaHoc
    {
        get; set;
    }
    public int SoBuoiNghi
    {
        get; set;
    }
    public int SoBuoiChuaGhiNhan
    {
        get; set;
    }
    public int GiaSuCoMat
    {
        get; set;
    }
    public int BenHocCoMat
    {
        get; set;
    }
    public int SoBaiDaGiao
    {
        get; set;
    }
    public int SoBaiDaNop
    {
        get; set;
    }
    public int SoBaiNopMuon
    {
        get; set;
    }
    public int SoBaiDaCham
    {
        get; set;
    }
    public decimal? DiemTrungBinh
    {
        get; set;
    }
    public List<DiemTienDoRow> Diem { get; set; } = [];
    public List<BuoiHoc> Buoi { get; set; } = [];
    public List<BaiTapGiao> Bai { get; set; } = [];
    public List<DotPhanHoi> Dot { get; set; } = [];
    public int TongDot
    {
        get; set;
    }
    public int Trang { get; set; } = 1;
    public List<PhieuDanhGia> Phieu { get; set; } = [];
    public List<QuyetDinhSauPhanHoi> QuyetDinh { get; set; } = [];
    public Dictionary<Guid, string> HoTen { get; set; } = [];
    public DateTimeOffset? TuNgay
    {
        get; set;
    }
    public DateTimeOffset? DenNgay
    {
        get; set;
    }
}

public sealed class DiemTienDoRow
{
    public Guid BaiTapId
    {
        get; set;
    }
    public string TieuDe { get; set; } = "";
    public decimal? Diem
    {
        get; set;
    }
    public DateTimeOffset ChamLuc
    {
        get; set;
    }
}

public sealed class DanhGiaCongKhaiPage
{
    public bool DaGui
    {
        get; set;
    }
    public Dictionary<Guid, DanhGiaNguCanh> NguCanh { get; set; } = [];
    public Guid TaiKhoanId
    {
        get; set;
    }
    public string HoTen { get; set; } = "";
    public decimal? TrungBinh
    {
        get; set;
    }
    public Page<DanhGiaDoiTac> DanhGia { get; set; } = new();
    public IReadOnlyDictionary<int, int> TheoSoSao { get; init; } = new Dictionary<int, int>();
}

public sealed record DanhGiaNguCanh(string NguoiGui, string NguoiNhan, string MonHoc, DateTimeOffset? ChinhSuaLuc);
public sealed record DanhGiaTheViewModel(DanhGiaDoiTac DanhGia, DanhGiaNguCanh NguCanh, Guid? NguoiXem, bool DaGui = false, bool RutGon = false);

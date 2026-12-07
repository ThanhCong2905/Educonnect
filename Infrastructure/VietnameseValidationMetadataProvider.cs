using Microsoft.AspNetCore.Mvc.ModelBinding.Metadata;
using System.ComponentModel.DataAnnotations;
namespace EduConnect.Mvc.Infrastructure;

public sealed class VietnameseValidationMetadataProvider : IValidationMetadataProvider, IDisplayMetadataProvider
{
    static readonly Dictionary<string, string> Labels = new() { ["HoTen"] = "Họ tên", ["TrinhDo"] = "Trình độ", ["ChuyenMon"] = "Chuyên môn", ["KinhNghiem"] = "Kinh nghiệm", ["MoTa"] = "Giới thiệu", ["KhuVuc"] = "Khu vực", ["PhamViDay"] = "Phạm vi dạy", ["MonHocId"] = "Môn học", ["KhoiLop"] = "Khối lớp", ["MucTieu"] = "Mục tiêu", ["SoBuoiTuan"] = "Số buổi mỗi tuần", ["HinhThucHoc"] = "Hình thức học", ["TenNguoiHoc"] = "Tên người học", ["TuoiNguoiHoc"] = "Tuổi người học", ["TenMonKhac"] = "Tên môn học khác", ["TieuDe"] = "Tiêu đề", ["TenLop"] = "Tên lớp", ["NoiDung"] = "Nội dung", ["NhanXet"] = "Nhận xét", ["LoiNhan"] = "Lời nhắn", ["Diem"] = "Điểm", ["ThoiLuongPhut"] = "Thời lượng buổi học", ["HocPhi"] = "Học phí", ["HocPhiDuKien"] = "Học phí dự kiến", ["GioBatDau"] = "Giờ bắt đầu", ["GioKetThuc"] = "Giờ kết thúc" };
    public static string TenTruong(string? name) => name != null && Labels.TryGetValue(name.Split('.').Last(), out var label) ? label : name != null && Labels.ContainsValue(name) ? name : "Thông tin";

    public static void ChuanHoa(ValidationAttribute attribute)
    {
        if (attribute.ErrorMessage != null || attribute.ErrorMessageResourceType != null)
            return;
        attribute.ErrorMessage = attribute switch
        {
            RequiredAttribute => "{0} không được để trống.",
            RangeAttribute => "{0} phải từ {1} đến {2}.",
            StringLengthAttribute { MinimumLength: > 0 } => "{0} phải từ {2} đến {1} ký tự.",
            StringLengthAttribute => "{0} không được vượt quá {1} ký tự.",
            MinLengthAttribute => "{0} phải có ít nhất {1} ký tự hoặc mục.",
            MaxLengthAttribute => "{0} không được vượt quá {1} ký tự hoặc mục.",
            CompareAttribute => "{0} chưa trùng khớp.",
            RegularExpressionAttribute => "{0} chưa đúng định dạng.",
            EmailAddressAttribute => "{0} chưa phải địa chỉ email hợp lệ.",
            PhoneAttribute => "{0} chưa phải số điện thoại hợp lệ.",
            UrlAttribute => "{0} chưa phải địa chỉ liên kết hợp lệ.",
            _ => "{0} chưa hợp lệ."
        };
    }

    public void CreateDisplayMetadata(DisplayMetadataProviderContext context)
    {
        if (context.Key.Name is string name)
            context.DisplayMetadata.DisplayName = () => TenTruong(name);
    }
    static VietnameseValidationMetadataProvider()
    {
        foreach (var (key, label) in new[] { ("Ten", "Tên đợt"), ("TuNgay", "Từ ngày"), ("DenNgay", "Đến ngày"), ("HanGui", "Hạn phản hồi"), ("MucDoHaiLong", "Mức hài lòng"), ("SoSao", "Điểm sao"), ("LyDo", "Lý do"), ("KetLuan", "Kết luận"), ("KetQua", "Kết quả"), ("QuyetDinh", "Hướng xử lý"), ("GhiChu", "Ghi chú"), ("TenMon", "Tên môn"), ("SoDienThoai", "Số điện thoại"), ("MatKhauHienTai", "Mật khẩu hiện tại"), ("MatKhau", "Mật khẩu"), ("XacNhanMatKhau", "Xác nhận mật khẩu") })
            Labels[key] = label;
        foreach (var pair in new Dictionary<string, string>
        {
            ["Email"] = "Email",
            ["DiaChiChiTiet"] = "Địa chỉ chi tiết",
            ["PhuongXa"] = "Phường / xã",
            ["DiaDiem"] = "Địa điểm học",
            ["RowVersion"] = "Phiên bản dữ liệu",
            ["ConcurrencyStamp"] = "Phiên bản tài khoản",
            ["LichRanh"] = "Lịch học",
            ["BatDauHocLuc"] = "Ngày bắt đầu học",
            ["BatDauLuc"] = "Thời điểm bắt đầu",
            ["KetThucLuc"] = "Thời điểm kết thúc",
            ["Files"] = "Tệp đính kèm",
            ["File"] = "Tệp đính kèm",
            ["TepTrinhDo"] = "Minh chứng trình độ",
            ["TepKinhNghiem"] = "Minh chứng kinh nghiệm",
            ["DongYChinhSach"] = "Xác nhận điều khoản",
            ["XacNhanRiengTu"] = "Xác nhận nội dung đánh giá",
            ["SoLuong"] = "Số lượng",
            ["LinkHoc"] = "Liên kết lớp học",
            ["SoBuoi"] = "Số buổi học",
            ["HanNop"] = "Hạn nộp",
            ["TepId"] = "Tệp đính kèm",
            ["TenNhom"] = "Tên nhóm",
            ["DonViHocPhi"] = "Đơn vị học phí",
            ["MaThaoTac"] = "Mã thao tác",
            ["VaiTro"] = "Vai trò",
            ["Id"] = "Mã đối tượng",
            ["LienHeId"] = "Liên hệ",
            ["NhuCauId"] = "Nhu cầu học",
            ["DoiTuongId"] = "Người nhận"
        })
            Labels[pair.Key] = pair.Value;
    }
    public void CreateValidationMetadata(ValidationMetadataProviderContext context)
    {
        foreach (var attribute in context.Attributes.OfType<ValidationAttribute>())
            ChuanHoa(attribute);
    }
}

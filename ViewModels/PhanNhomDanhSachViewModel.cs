namespace EduConnect.Mvc.ViewModels;

public sealed record TrangThaiDanhSach(string Ma, string Ten, int SoLuong);
public sealed record PhanNhomDanhSachViewModel(string Muc, int Trang, int Tong, IReadOnlyList<TrangThaiDanhSach> CacMuc, int KichThuoc = 9);

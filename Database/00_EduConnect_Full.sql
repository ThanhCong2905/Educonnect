/* EduConnect. Cài mới 50 bảng, Identity và nghiệp vụ hiện tại.
NguoiThamGia là view đọc tài khoản và vai trò từ Identity.
Chạy toàn bộ trên database mới. Tạo tài khoản bằng chức năng đăng ký. */
USE [master];
GO
IF DB_ID(N'KLTN_Full_V2') IS NOT NULL
BEGIN
    RAISERROR(N'Database KLTN_Full_V2 đã tồn tại. Hãy dùng database mới hoặc đổi tên trong file; không ghi đè.',16,1);
    SET NOEXEC ON;
END;
GO
CREATE DATABASE [KLTN_Full_V2];
GO
USE [KLTN_Full_V2];
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET ARITHABORT ON;
SET NUMERIC_ROUNDABORT OFF;
SET XACT_ABORT ON;
GO
BEGIN TRY
BEGIN TRANSACTION;
CREATE TABLE dbo.[MonHoc] (
    [Id] int IDENTITY(1,1) NOT NULL,
    [TenMon] nvarchar(256) NOT NULL,
    [DangSuDung] bit NOT NULL CONSTRAINT [DF_MonHoc_DangSuDung] DEFAULT (1),
    CONSTRAINT [PK_MonHoc] PRIMARY KEY ([Id])
);
CREATE TABLE dbo.[HoSoGiaSu] (
    [Id] uniqueidentifier NOT NULL CONSTRAINT [DF_HoSoGiaSu_Id] DEFAULT (NEWSEQUENTIALID()),
    [GiaSuId] uniqueidentifier NOT NULL,
    [TrinhDo] nvarchar(256) NOT NULL,
    [ChuyenMon] nvarchar(256) NOT NULL,
    [KinhNghiem] nvarchar(256) NOT NULL,
    [MoTa] nvarchar(max) NOT NULL,
    [KhuVuc] nvarchar(256) NOT NULL,
    [TrangThaiDuyet] varchar(32) NOT NULL,
    [LyDoTuChoi] nvarchar(2000) NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_HoSoGiaSu] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_HoSoGiaSu_1] CHECK ([TrangThaiDuyet] IN (N'ChoDuyet', N'DaDuyet', N'TuChoi'))
);
CREATE TABLE dbo.[HoSoGiaSuMonDay] (
    [HoSoGiaSuId] uniqueidentifier NOT NULL,
    [MonHocId] int NOT NULL,
    [PhamViDay] nvarchar(256) NOT NULL,
    CONSTRAINT [PK_HoSoGiaSuMonDay] PRIMARY KEY ([HoSoGiaSuId], [MonHocId])
);
CREATE TABLE dbo.[NhuCauHoc] (
    [Id] uniqueidentifier NOT NULL CONSTRAINT [DF_NhuCauHoc_Id] DEFAULT (NEWSEQUENTIALID()),
    [ChuSoHuuId] uniqueidentifier NOT NULL,
    [LoaiNhuCau] varchar(32) NOT NULL,
    [MonHocId] int NOT NULL,
    [KhoiLop] nvarchar(256) NULL,
    [HocLuc] nvarchar(256) NULL,
    [MucTieu] nvarchar(256) NULL,
    [SoBuoiTuan] int NULL,
    [HinhThucHoc] varchar(32) NOT NULL,
    [KhuVuc] nvarchar(256) NULL,
    [DiaChiChiTiet] nvarchar(256) NULL,
    [HocPhiDuKien] decimal(18,2) NULL,
    [TenNguoiHoc] nvarchar(256) NULL,
    [TuoiNguoiHoc] int NULL,
    [TrangThai] varchar(32) NOT NULL,
    [RowVersion] rowversion NOT NULL,
    [DonViHocPhi] varchar(16) NULL,
    [TaoLuc] datetimeoffset(0) NOT NULL CONSTRAINT [DF_NhuCauHoc_TaoLuc] DEFAULT (TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00')),
    CONSTRAINT [PK_NhuCauHoc] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_NhuCauHoc_1] CHECK ([LoaiNhuCau] IN (N'TimGiaSu', N'NhanLop')),
    CONSTRAINT [CK_NhuCauHoc_2] CHECK ([SoBuoiTuan] > 0),
    CONSTRAINT [CK_NhuCauHoc_3] CHECK ([HinhThucHoc] IN ('TrucTuyen', 'TrucTiep', 'CaHai')),
    CONSTRAINT [CK_NhuCauHoc_4] CHECK ([HocPhiDuKien] >= 0),
    CONSTRAINT [CK_NhuCauHoc_5] CHECK ([TuoiNguoiHoc] > 0),
    CONSTRAINT [CK_NhuCauHoc_6] CHECK ([TrangThai] IN (N'BanNhap', N'DangMo', N'DaDong')),
    CONSTRAINT [CK_NhuCauHoc_7] CHECK ([DonViHocPhi] IN ('VND/Gio','VND/Buoi')),
    CONSTRAINT [CK_NhuCauHoc_8] CHECK ((([HocPhiDuKien] IS NULL AND [DonViHocPhi] IS NULL) OR ([HocPhiDuKien] IS NOT NULL AND [DonViHocPhi] IS NOT NULL))),
    CONSTRAINT [CK_NhuCauHoc_9] CHECK ([SoBuoiTuan] BETWEEN 1 AND 7),
    CONSTRAINT [CK_NhuCauHoc_10] CHECK ([TuoiNguoiHoc] BETWEEN 1 AND 120)
);
CREATE TABLE dbo.[KhungGioRanh] (
    [Id] uniqueidentifier NOT NULL CONSTRAINT [DF_KhungGioRanh_Id] DEFAULT (NEWSEQUENTIALID()),
    [NhuCauId] uniqueidentifier NOT NULL,
    [ThuTrongTuan] tinyint NOT NULL,
    [GioBatDau] time(0) NOT NULL,
    [GioKetThuc] time(0) NOT NULL,
    CONSTRAINT [PK_KhungGioRanh] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_KhungGioRanh_1] CHECK ([ThuTrongTuan] BETWEEN 0 AND 6),
    CONSTRAINT [CK_KhungGioRanh_2] CHECK ([GioBatDau] < [GioKetThuc])
);
CREATE TABLE dbo.[YeuCauKetNoiLopHoc] (
    [Id] uniqueidentifier NOT NULL CONSTRAINT [DF_YeuCauKetNoiLopHoc_Id] DEFAULT (NEWSEQUENTIALID()),
    [GiaSuId] uniqueidentifier NOT NULL,
    [BenHocId] uniqueidentifier NOT NULL,
    [NguoiGuiId] uniqueidentifier NOT NULL,
    [NhuCauId] uniqueidentifier NULL,
    [LoiNhan] nvarchar(256) NULL,
    [TrangThai] varchar(32) NOT NULL,
    [GuiLuc] datetimeoffset(0) NOT NULL CONSTRAINT [DF_YeuCauKetNoiLopHoc_GuiLuc] DEFAULT (TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00')),
    [HetHanLuc] datetimeoffset(0) NOT NULL,
    [TenLopDuKien] nvarchar(256) NULL,
    [MonHocId] int NULL,
    [MucTieu] nvarchar(256) NULL,
    [SoBuoiTuan] int NULL,
    [ThoiLuongPhut] int NULL,
    [BatDauHocLuc] datetimeoffset(0) NULL,
    [HinhThucHoc] varchar(32) NULL,
    [DiaDiem] nvarchar(256) NULL,
    [HocPhi] decimal(18,2) NULL,
    [RowVersion] rowversion NOT NULL,
    [DonViHocPhi] varchar(16) NULL,
    [LienHeId] uniqueidentifier NOT NULL,
    [NguoiDeXuatId] uniqueidentifier NULL,
    [DeXuatLuc] datetimeoffset(0) NULL,
    CONSTRAINT [PK_YeuCauKetNoiLopHoc] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_YeuCauKetNoiLopHoc_1] CHECK ([TrangThai] IN (N'ChoGiaSu', N'ChoBenHoc', N'DaChapNhan', N'TuChoi', N'DaRut', N'HetHan', N'NhuCauDaKetNoi')),
    CONSTRAINT [CK_YeuCauKetNoiLopHoc_2] CHECK ([SoBuoiTuan] > 0),
    CONSTRAINT [CK_YeuCauKetNoiLopHoc_3] CHECK ([ThoiLuongPhut] > 0),
    CONSTRAINT [CK_YeuCauKetNoiLopHoc_4] CHECK ([HinhThucHoc] IN (N'TrucTuyen', N'TrucTiep')),
    CONSTRAINT [CK_YeuCauKetNoiLopHoc_5] CHECK ([HocPhi] >= 0),
    CONSTRAINT [CK_YeuCauKetNoiLopHoc_6] CHECK ([DonViHocPhi] IN ('VND/Gio','VND/Buoi')),
    CONSTRAINT [CK_YeuCauKetNoiLopHoc_7] CHECK ((([HocPhi] IS NULL AND [DonViHocPhi] IS NULL) OR ([HocPhi] IS NOT NULL AND [DonViHocPhi] IS NOT NULL))),
    CONSTRAINT [CK_YeuCauKetNoiLopHoc_8] CHECK ([GiaSuId] <> [BenHocId]),
    CONSTRAINT [CK_YeuCauKetNoiLopHoc_9] CHECK ([NguoiGuiId] IN ([GiaSuId],[BenHocId])),
    CONSTRAINT [CK_YeuCauKetNoiLopHoc_10] CHECK ([SoBuoiTuan] BETWEEN 1 AND 7),
    CONSTRAINT [CK_YeuCauKetNoiLopHoc_11] CHECK ([ThoiLuongPhut] BETWEEN 1 AND 480),
    CONSTRAINT [CK_YeuCauKetNoiLopHoc_12] CHECK ([HetHanLuc] = DATEADD(hour,72,COALESCE([DeXuatLuc],[GuiLuc]))),
    CONSTRAINT [CK_YeuCauKetNoiLopHoc_13] CHECK ([NguoiDeXuatId] IS NULL OR [NguoiDeXuatId]=[GiaSuId]),
    CONSTRAINT [CK_YeuCauKetNoiLopHoc_14] CHECK (([DeXuatLuc] IS NULL AND [NguoiDeXuatId] IS NULL) OR ([DeXuatLuc] IS NOT NULL AND [NguoiDeXuatId] IS NOT NULL AND [DeXuatLuc]>=[GuiLuc])),
    CONSTRAINT [CK_YeuCauKetNoiLopHoc_15] CHECK ([TrangThai] NOT IN ('ChoBenHoc','DaChapNhan') OR ([NguoiDeXuatId]=[GiaSuId] AND [NguoiDeXuatId] IS NOT NULL AND [TenLopDuKien] IS NOT NULL AND LEN(LTRIM(RTRIM([TenLopDuKien])))>0 AND [MonHocId] IS NOT NULL AND [MucTieu] IS NOT NULL AND [SoBuoiTuan] IS NOT NULL AND [ThoiLuongPhut] IS NOT NULL AND [BatDauHocLuc] IS NOT NULL AND [HinhThucHoc] IS NOT NULL AND [HocPhi] IS NOT NULL AND [DonViHocPhi] IS NOT NULL)),
    CONSTRAINT [CK_YeuCauKetNoiLopHoc_16] CHECK ([NguoiGuiId]<>[BenHocId] OR ([LoiNhan] IS NOT NULL AND LEN(LTRIM(RTRIM([LoiNhan])))>0))
);
CREATE TABLE dbo.[YeuCauHuyKetNoi] (
    [Id] uniqueidentifier NOT NULL CONSTRAINT [DF_YeuCauHuyKetNoi_Id] DEFAULT (NEWSEQUENTIALID()),
    [LopHocId] uniqueidentifier NOT NULL,
    [NguoiGuiId] uniqueidentifier NOT NULL,
    [LyDo] nvarchar(2000) NOT NULL,
    [TrangThai] varchar(32) NOT NULL,
    [GuiLuc] datetimeoffset(0) NOT NULL CONSTRAINT [DF_YeuCauHuyKetNoi_GuiLuc] DEFAULT (TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00')),
    [HetHanLuc] datetimeoffset(0) NOT NULL,
    [PhanHoiLuc] datetimeoffset(0) NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_YeuCauHuyKetNoi] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_YeuCauHuyKetNoi_1] CHECK ([TrangThai] IN (N'ChoPhanHoi', N'ChapNhan', N'TuChoi', N'TuDongChapNhan')),
    CONSTRAINT [CK_YeuCauHuyKetNoi_2] CHECK ([HetHanLuc] = DATEADD(hour,72,[GuiLuc])),
    CONSTRAINT [CK_YeuCauHuyKetNoi_3] CHECK ([PhanHoiLuc] IS NULL OR [PhanHoiLuc] >= [GuiLuc])
);
CREATE TABLE dbo.[CuocHoiThoai] (
    [Id] uniqueidentifier NOT NULL CONSTRAINT [DF_CuocHoiThoai_Id] DEFAULT (NEWSEQUENTIALID()),
    [LoaiHoiThoai] varchar(32) NOT NULL,
    [GiaSuId] uniqueidentifier NULL,
    [BenHocId] uniqueidentifier NULL,
    [LopHocId] uniqueidentifier NULL,
    [HoiThoaiTruocKetNoiId] uniqueidentifier NULL,
    [TaoLuc] datetimeoffset(0) NOT NULL CONSTRAINT [DF_CuocHoiThoai_TaoLuc] DEFAULT (TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00')),
    [LienHeId] uniqueidentifier NULL,
    CONSTRAINT [PK_CuocHoiThoai] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_CuocHoiThoai_1] CHECK ([LoaiHoiThoai] IN (N'TruocKetNoi', N'TheoLop')),
    CONSTRAINT [CK_CuocHoiThoai_2] CHECK ([HoiThoaiTruocKetNoiId] IS NULL OR [HoiThoaiTruocKetNoiId] <> [Id]),
    CONSTRAINT [CK_CuocHoiThoai_3] CHECK (([LoaiHoiThoai]='TruocKetNoi' AND [GiaSuId] IS NOT NULL AND [BenHocId] IS NOT NULL AND [GiaSuId]<>[BenHocId] AND [LopHocId] IS NULL AND [HoiThoaiTruocKetNoiId] IS NULL) OR ([LoaiHoiThoai]='TheoLop' AND [LopHocId] IS NOT NULL)),
    CONSTRAINT [CK_CuocHoiThoai_4] CHECK ([LoaiHoiThoai]<>'TruocKetNoi' OR [LienHeId] IS NOT NULL)
);
CREATE TABLE dbo.[TinNhan] (
    [Id] uniqueidentifier NOT NULL CONSTRAINT [DF_TinNhan_Id] DEFAULT (NEWSEQUENTIALID()),
    [CuocHoiThoaiId] uniqueidentifier NOT NULL,
    [NguoiGuiId] uniqueidentifier NOT NULL,
    [NoiDung] nvarchar(max) NOT NULL,
    [GuiLuc] datetimeoffset(0) NOT NULL CONSTRAINT [DF_TinNhan_GuiLuc] DEFAULT (TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00')),
    [MaThaoTac] uniqueidentifier NOT NULL,
    CONSTRAINT [PK_TinNhan] PRIMARY KEY ([Id])
);
CREATE TABLE dbo.[LopHoc] (
    [Id] uniqueidentifier NOT NULL CONSTRAINT [DF_LopHoc_Id] DEFAULT (NEWSEQUENTIALID()),
    [YeuCauKetNoiId] uniqueidentifier NOT NULL,
    [GiaSuId] uniqueidentifier NOT NULL,
    [BenHocId] uniqueidentifier NOT NULL,
    [TenLop] nvarchar(256) NOT NULL,
    [MonHocId] int NOT NULL,
    [MucTieu] nvarchar(256) NOT NULL,
    [SoBuoiTuan] int NOT NULL,
    [ThoiLuongPhut] int NOT NULL,
    [HinhThucHoc] varchar(32) NOT NULL,
    [DiaDiem] nvarchar(256) NULL,
    [HocPhi] decimal(18,2) NOT NULL,
    [TrangThai] varchar(32) NOT NULL,
    [GiaSuXacNhanKetThucLuc] datetimeoffset(0) NULL,
    [BenHocXacNhanKetThucLuc] datetimeoffset(0) NULL,
    [RowVersion] rowversion NOT NULL,
    [DonViHocPhi] varchar(16) NOT NULL,
    [TenNguoiHoc] nvarchar(256) NOT NULL,
    [TuoiNguoiHoc] int NULL,
    CONSTRAINT [PK_LopHoc] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_LopHoc_1] CHECK ([SoBuoiTuan] > 0),
    CONSTRAINT [CK_LopHoc_2] CHECK ([ThoiLuongPhut] > 0),
    CONSTRAINT [CK_LopHoc_3] CHECK ([HinhThucHoc] IN (N'TrucTuyen', N'TrucTiep')),
    CONSTRAINT [CK_LopHoc_4] CHECK ([HocPhi] >= 0),
    CONSTRAINT [CK_LopHoc_5] CHECK ([TrangThai] IN (N'DangHoatDong', N'DaHuy', N'DaKetThuc')),
    CONSTRAINT [CK_LopHoc_6] CHECK ([TuoiNguoiHoc] > 0),
    CONSTRAINT [CK_LopHoc_7] CHECK ([DonViHocPhi] IN ('VND/Gio','VND/Buoi')),
    CONSTRAINT [CK_LopHoc_8] CHECK ((([HocPhi] IS NULL AND [DonViHocPhi] IS NULL) OR ([HocPhi] IS NOT NULL AND [DonViHocPhi] IS NOT NULL))),
    CONSTRAINT [CK_LopHoc_9] CHECK ([GiaSuId] <> [BenHocId]),
    CONSTRAINT [CK_LopHoc_10] CHECK ([SoBuoiTuan] BETWEEN 1 AND 7),
    CONSTRAINT [CK_LopHoc_11] CHECK ([ThoiLuongPhut] BETWEEN 1 AND 480),
    CONSTRAINT [CK_LopHoc_12] CHECK ([TuoiNguoiHoc] BETWEEN 1 AND 120),
    CONSTRAINT [CK_LopHoc_13] CHECK (LEN(LTRIM(RTRIM([TenNguoiHoc])))>0)
);
CREATE TABLE dbo.[ThanhVienLopHoc] (
    [DongYThamGiaLuc] datetimeoffset(0) NULL,
    [Id] uniqueidentifier NOT NULL CONSTRAINT [DF_ThanhVienLopHoc_Id] DEFAULT (NEWSEQUENTIALID()),
    [LopHocId] uniqueidentifier NOT NULL,
    [TaiKhoanId] uniqueidentifier NOT NULL,
    [NguoiDeNghiId] uniqueidentifier NOT NULL,
    [TrangThaiDuyet] varchar(32) NOT NULL,
    [MucQuyen] varchar(32) NULL,
    [DeNghiLuc] datetimeoffset(0) NOT NULL CONSTRAINT [DF_ThanhVienLopHoc_DeNghiLuc] DEFAULT (TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00')),
    [DuyetLuc] datetimeoffset(0) NULL,
    [RoiLopLuc] datetimeoffset(0) NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_ThanhVienLopHoc] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_ThanhVienLopHoc_1] CHECK ([TrangThaiDuyet] IN (N'ChoDuyet', N'DaDuyet', N'TuChoi', N'DaRoiLop')),
    CONSTRAINT [CK_ThanhVienLopHoc_2] CHECK ([MucQuyen] IN (N'Xem', N'ChinhSua')),
    CONSTRAINT [CK_ThanhVienLopHoc_3] CHECK ([TrangThaiDuyet] <> 'DaDuyet' OR ([MucQuyen] IS NOT NULL AND [DuyetLuc] IS NOT NULL)),
    CONSTRAINT [CK_ThanhVienLopHoc_4] CHECK ([DuyetLuc] IS NULL OR [DuyetLuc] >= [DeNghiLuc]),
    CONSTRAINT [CK_ThanhVienLopHoc_5] CHECK ([RoiLopLuc] IS NULL OR [RoiLopLuc] >= [DeNghiLuc])
);
CREATE TABLE dbo.[LichHoc] (
    [Id] uniqueidentifier NOT NULL CONSTRAINT [DF_LichHoc_Id] DEFAULT (NEWSEQUENTIALID()),
    [LopHocId] uniqueidentifier NOT NULL,
    [TieuDe] nvarchar(256) NOT NULL,
    [BatDauLuc] datetimeoffset(0) NOT NULL,
    [KetThucLuc] datetimeoffset(0) NOT NULL,
    [LaBuoiBu] bit NOT NULL CONSTRAINT [DF_LichHoc_LaBuoiBu] DEFAULT (0),
    [TrangThai] varchar(32) NOT NULL,
    [RowVersion] rowversion NOT NULL,
    [LichGocId] uniqueidentifier NULL,
    CONSTRAINT [PK_LichHoc] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_LichHoc_1] CHECK ([TrangThai] IN (N'DaLenLich', N'DaDieuChinh', N'DaHuy')),
    CONSTRAINT [CK_LichHoc_2] CHECK ([BatDauLuc] < [KetThucLuc]),
    CONSTRAINT [CK_LichHoc_3] CHECK ([LichGocId] IS NULL OR [LichGocId] <> [Id]),
    CONSTRAINT [CK_LichHoc_4] CHECK ([LaBuoiBu] = 0 OR [LichGocId] IS NOT NULL)
);
CREATE TABLE dbo.[BuoiHoc] (
    [Id] uniqueidentifier NOT NULL CONSTRAINT [DF_BuoiHoc_Id] DEFAULT (NEWSEQUENTIALID()),
    [LichHocId] uniqueidentifier NOT NULL,
    [TieuDe] nvarchar(256) NOT NULL,
    [NoiDungGiangDay] nvarchar(max) NULL,
    [NhanXet] nvarchar(2000) NOT NULL,
    [TrangThaiThamDu] varchar(32) NOT NULL,
    [GhiNhanLuc] datetimeoffset(0) NOT NULL CONSTRAINT [DF_BuoiHoc_GhiNhanLuc] DEFAULT (TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00')),
    [NguoiGhiNhanId] uniqueidentifier NOT NULL,
    [RowVersion] rowversion NOT NULL,
    [TrangThaiThamDuGiaSu] varchar(32) NOT NULL CONSTRAINT [DF_BuoiHoc_TrangThaiThamDuGiaSu] DEFAULT ('CoMat'),
    [TrangThaiThamDuBenHoc] varchar(32) NOT NULL CONSTRAINT [DF_BuoiHoc_TrangThaiThamDuBenHoc] DEFAULT ('CoMat'),
    [KetQuaBuoiHoc] varchar(32) NOT NULL,
    [CapNhatLuc] datetimeoffset(0) NOT NULL CONSTRAINT [DF_BuoiHoc_CapNhatLuc] DEFAULT (TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00')),
    [PhienBan] int NOT NULL CONSTRAINT [DF_BuoiHoc_PhienBan] DEFAULT (1),
    CONSTRAINT [PK_BuoiHoc] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_BuoiHoc_1] CHECK ([TrangThaiThamDu] IN (N'CoMat', N'VangCoBaoTruoc', N'VangKhongBaoTruoc')),
    CONSTRAINT [CK_BuoiHoc_2] CHECK ([TrangThaiThamDuGiaSu] IN (N'CoMat', N'VangCoBaoTruoc', N'VangKhongBaoTruoc')),
    CONSTRAINT [CK_BuoiHoc_3] CHECK ([TrangThaiThamDuBenHoc] IN (N'CoMat', N'VangCoBaoTruoc', N'VangKhongBaoTruoc')),
    CONSTRAINT [CK_BuoiHoc_4] CHECK ([KetQuaBuoiHoc] IN ('DaDienRa','KhongDienRa')),
    CONSTRAINT [CK_BuoiHoc_5] CHECK ([PhienBan]>0),
    CONSTRAINT [CK_BuoiHoc_6] CHECK (LEN(LTRIM(RTRIM([NhanXet])))>0),
    CONSTRAINT [CK_BuoiHoc_7] CHECK ([KetQuaBuoiHoc]<>'DaDienRa' OR ([NoiDungGiangDay] IS NOT NULL AND LEN(LTRIM(RTRIM([NoiDungGiangDay])))>0)),
    CONSTRAINT [CK_BuoiHoc_8] CHECK ([KetQuaBuoiHoc]<>'KhongDienRa' OR [TrangThaiThamDuGiaSu]<>'CoMat' OR [TrangThaiThamDuBenHoc]<>'CoMat')
);
CREATE TABLE dbo.[BaiTapGiao] (
    [Id] uniqueidentifier NOT NULL CONSTRAINT [DF_BaiTapGiao_Id] DEFAULT (NEWSEQUENTIALID()),
    [LopHocId] uniqueidentifier NOT NULL,
    [BuoiHocId] uniqueidentifier NULL,
    [NguoiGiaoId] uniqueidentifier NOT NULL,
    [TieuDe] nvarchar(256) NOT NULL,
    [NoiDung] nvarchar(max) NOT NULL,
    [HanNopLuc] datetimeoffset(0) NOT NULL,
    [TieuChiCham] nvarchar(max) NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_BaiTapGiao] PRIMARY KEY ([Id])
);
CREATE TABLE dbo.[BaiTapNop] (
    [Id] uniqueidentifier NOT NULL CONSTRAINT [DF_BaiTapNop_Id] DEFAULT (NEWSEQUENTIALID()),
    [BaiTapGiaoId] uniqueidentifier NOT NULL,
    [NguoiNopId] uniqueidentifier NOT NULL,
    [NoiDung] nvarchar(max) NULL,
    [NopLuc] datetimeoffset(0) NOT NULL CONSTRAINT [DF_BaiTapNop_NopLuc] DEFAULT (TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00')),
    [MaThaoTac] uniqueidentifier NOT NULL,
    [RowVersion] rowversion NOT NULL,
    [LanNop] int NOT NULL,
    CONSTRAINT [PK_BaiTapNop] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_BaiTapNop_1] CHECK ([LanNop] > 0)
);
CREATE TABLE dbo.[KetQuaChamBai] (
    [Id] uniqueidentifier NOT NULL CONSTRAINT [DF_KetQuaChamBai_Id] DEFAULT (NEWSEQUENTIALID()),
    [BaiTapNopId] uniqueidentifier NOT NULL,
    [NguoiChamId] uniqueidentifier NOT NULL,
    [Diem] decimal(4,2) NULL,
    [NhanXet] nvarchar(2000) NOT NULL,
    [ChamLuc] datetimeoffset(0) NOT NULL CONSTRAINT [DF_KetQuaChamBai_ChamLuc] DEFAULT (TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00')),
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_KetQuaChamBai] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_KetQuaChamBai_1] CHECK ([Diem] IS NULL OR [Diem] BETWEEN 0 AND 10)
);
CREATE TABLE dbo.[GiaSu] (
    [TaiKhoanId] uniqueidentifier NOT NULL,
    CONSTRAINT [PK_GiaSu] PRIMARY KEY ([TaiKhoanId])
);
CREATE TABLE dbo.[TepDinhKem] (
    [Id] uniqueidentifier NOT NULL CONSTRAINT [DF_TepDinhKem_Id] DEFAULT (NEWSEQUENTIALID()),
    [NguoiTaiLenId] uniqueidentifier NOT NULL,
    [TenGoc] nvarchar(256) NOT NULL,
    [TenLuuTru] nvarchar(512) NOT NULL,
    [LoaiNoiDung] nvarchar(256) NOT NULL,
    [KichThuoc] bigint NOT NULL,
    [Checksum] nvarchar(256) NOT NULL,
    [TrangThaiQuet] varchar(32) NOT NULL,
    [TaoLuc] datetimeoffset(0) NOT NULL CONSTRAINT [DF_TepDinhKem_TaoLuc] DEFAULT (TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00')),
    [HoSoGiaSuId] uniqueidentifier NULL,
    [BaiTapGiaoId] uniqueidentifier NULL,
    [BaiTapNopId] uniqueidentifier NULL,
    [TinNhanId] uniqueidentifier NULL,
    [BaoCaoViPhamId] uniqueidentifier NULL,
    CONSTRAINT [PK_TepDinhKem] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_TepDinhKem_1] CHECK ([TrangThaiQuet] IN (N'ChoQuet', N'CachLy', N'Sach', N'TuChoi')),
    CONSTRAINT [CK_TepDinhKem_2] CHECK ([KichThuoc] BETWEEN 1 AND 10000000),
    CONSTRAINT [CK_TepDinhKem_3] CHECK (CASE WHEN [HoSoGiaSuId] IS NULL THEN 0 ELSE 1 END + CASE WHEN [BaiTapGiaoId] IS NULL THEN 0 ELSE 1 END + CASE WHEN [BaiTapNopId] IS NULL THEN 0 ELSE 1 END + CASE WHEN [TinNhanId] IS NULL THEN 0 ELSE 1 END + CASE WHEN [BaoCaoViPhamId] IS NULL THEN 0 ELSE 1 END <= 1)
);
CREATE TABLE dbo.[ThongBao] (
    [Id] uniqueidentifier NOT NULL CONSTRAINT [DF_ThongBao_Id] DEFAULT (NEWSEQUENTIALID()),
    [NguoiNhanId] uniqueidentifier NOT NULL,
    [LoaiThongBao] varchar(32) NOT NULL,
    [DoiTuongId] uniqueidentifier NOT NULL,
    [NoiDungTomTat] nvarchar(256) NOT NULL,
    [TaoLuc] datetimeoffset(0) NOT NULL CONSTRAINT [DF_ThongBao_TaoLuc] DEFAULT (TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00')),
    [DaDocLuc] datetimeoffset(0) NULL,
    [MaSuKien] uniqueidentifier NOT NULL,
    CONSTRAINT [PK_ThongBao] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_ThongBao_1] CHECK ([LoaiThongBao] IN (N'KetNoi', N'LichHoc', N'BaiTap', N'ThanhVien', N'NhacViec', N'QuanTri'))
);
CREATE TABLE dbo.[SuKienChoXuLy] (
    [Id] uniqueidentifier NOT NULL CONSTRAINT [DF_SuKienChoXuLy_Id] DEFAULT (NEWSEQUENTIALID()),
    [LoaiSuKien] nvarchar(256) NOT NULL,
    [DuLieuToiThieu] nvarchar(max) NOT NULL,
    [TaoLuc] datetimeoffset(0) NOT NULL CONSTRAINT [DF_SuKienChoXuLy_TaoLuc] DEFAULT (TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00')),
    [TrangThai] varchar(32) NOT NULL,
    [SoLanThu] int NOT NULL CONSTRAINT [DF_SuKienChoXuLy_SoLanThu] DEFAULT (0),
    [ThuLaiLuc] datetimeoffset(0) NULL,
    [XuLyXongLuc] datetimeoffset(0) NULL,
    [RowVersion] rowversion NOT NULL,
    [LeaseId] uniqueidentifier NULL,
    [LeaseHetHanLuc] datetimeoffset(0) NULL,
    CONSTRAINT [PK_SuKienChoXuLy] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_SuKienChoXuLy_1] CHECK ([TrangThai] IN (N'ChoXuLy', N'DangXuLy', N'ChoThuLai', N'HoanTat')),
    CONSTRAINT [CK_SuKienChoXuLy_2] CHECK ([SoLanThu] >= 0),
    CONSTRAINT [CK_SuKienChoXuLy_3] CHECK (([LeaseId] IS NULL AND [LeaseHetHanLuc] IS NULL) OR ([LeaseId] IS NOT NULL AND [LeaseHetHanLuc] IS NOT NULL)),
    CONSTRAINT [CK_SuKienChoXuLy_4] CHECK (ISJSON([DuLieuToiThieu])=1)
);
CREATE TABLE dbo.[YeuCauLienHe] (
    [Id] uniqueidentifier NOT NULL CONSTRAINT [DF_YeuCauLienHe_Id] DEFAULT (NEWSEQUENTIALID()),
    [GiaSuId] uniqueidentifier NOT NULL,
    [BenHocId] uniqueidentifier NOT NULL,
    [NguoiGuiId] uniqueidentifier NOT NULL,
    [LoiNhan] nvarchar(256) NOT NULL,
    [TrangThai] varchar(32) NOT NULL,
    [GuiLuc] datetimeoffset(0) NOT NULL CONSTRAINT [DF_YeuCauLienHe_GuiLuc] DEFAULT (TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00')),
    [NguoiPhanHoiId] uniqueidentifier NULL,
    [PhanHoiLuc] datetimeoffset(0) NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_YeuCauLienHe] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_YeuCauLienHe_1] CHECK ([GiaSuId]<>[BenHocId]),
    CONSTRAINT [CK_YeuCauLienHe_2] CHECK ([NguoiGuiId] IN ([GiaSuId],[BenHocId])),
    CONSTRAINT [CK_YeuCauLienHe_3] CHECK ([TrangThai] IN ('ChoPhanHoi','ChapNhan','TuChoi','DaRut')),
    CONSTRAINT [CK_YeuCauLienHe_4] CHECK (LEN(LTRIM(RTRIM([LoiNhan])))>0),
    CONSTRAINT [CK_YeuCauLienHe_5] CHECK ([PhanHoiLuc] IS NULL OR [PhanHoiLuc]>=[GuiLuc]),
    CONSTRAINT [CK_YeuCauLienHe_6] CHECK ([NguoiPhanHoiId] IS NULL OR ([NguoiPhanHoiId] IN ([GiaSuId],[BenHocId]) AND [NguoiPhanHoiId]<>[NguoiGuiId])),
    CONSTRAINT [CK_YeuCauLienHe_7] CHECK ([TrangThai] NOT IN ('ChapNhan','TuChoi') OR ([PhanHoiLuc] IS NOT NULL AND [NguoiPhanHoiId] IS NOT NULL))
);
CREATE TABLE dbo.[KhungGioDeXuat] (
    [Id] uniqueidentifier NOT NULL CONSTRAINT [DF_KhungGioDeXuat_Id] DEFAULT (NEWSEQUENTIALID()),
    [YeuCauKetNoiId] uniqueidentifier NOT NULL,
    [ThuTrongTuan] tinyint NOT NULL,
    [GioBatDau] time(0) NOT NULL,
    [GioKetThuc] time(0) NOT NULL,
    CONSTRAINT [PK_KhungGioDeXuat] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_KhungGioDeXuat_1] CHECK ([ThuTrongTuan] BETWEEN 0 AND 6),
    CONSTRAINT [CK_KhungGioDeXuat_2] CHECK ([GioBatDau]<[GioKetThuc])
);
CREATE TABLE dbo.[LichSuGhiNhanBuoiHoc] (
    [Id] uniqueidentifier NOT NULL CONSTRAINT [DF_LichSuGhiNhanBuoiHoc_Id] DEFAULT (NEWSEQUENTIALID()),
    [BuoiHocId] uniqueidentifier NOT NULL,
    [PhienBan] int NOT NULL,
    [TieuDe] nvarchar(256) NOT NULL,
    [KetQuaBuoiHoc] varchar(32) NOT NULL,
    [NoiDungGiangDay] nvarchar(max) NULL,
    [NhanXet] nvarchar(2000) NOT NULL,
    [TrangThaiThamDuGiaSu] varchar(32) NOT NULL CONSTRAINT [DF_LichSuGhiNhanBuoiHoc_TrangThaiThamDuGiaSu] DEFAULT ('CoMat'),
    [TrangThaiThamDuBenHoc] varchar(32) NOT NULL CONSTRAINT [DF_LichSuGhiNhanBuoiHoc_TrangThaiThamDuBenHoc] DEFAULT ('CoMat'),
    [NguoiGhiNhanId] uniqueidentifier NOT NULL,
    [GhiNhanLuc] datetimeoffset(0) NOT NULL CONSTRAINT [DF_LichSuGhiNhanBuoiHoc_GhiNhanLuc] DEFAULT (TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00')),
    [NguoiSuaId] uniqueidentifier NOT NULL,
    [ThayDoiLuc] datetimeoffset(0) NOT NULL CONSTRAINT [DF_LichSuGhiNhanBuoiHoc_ThayDoiLuc] DEFAULT (TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00')),
    CONSTRAINT [PK_LichSuGhiNhanBuoiHoc] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_LichSuGhiNhanBuoiHoc_1] CHECK ([KetQuaBuoiHoc] IN ('DaDienRa','KhongDienRa')),
    CONSTRAINT [CK_LichSuGhiNhanBuoiHoc_2] CHECK ([PhienBan]>0),
    CONSTRAINT [CK_LichSuGhiNhanBuoiHoc_3] CHECK (LEN(LTRIM(RTRIM([NhanXet])))>0),
    CONSTRAINT [CK_LichSuGhiNhanBuoiHoc_4] CHECK ([KetQuaBuoiHoc]<>'DaDienRa' OR ([NoiDungGiangDay] IS NOT NULL AND LEN(LTRIM(RTRIM([NoiDungGiangDay])))>0)),
    CONSTRAINT [CK_LichSuGhiNhanBuoiHoc_5] CHECK ([KetQuaBuoiHoc]<>'KhongDienRa' OR [TrangThaiThamDuGiaSu]<>'CoMat' OR [TrangThaiThamDuBenHoc]<>'CoMat')
);

-- Dữ liệu định danh để thử nghiệm nghiệp vụ, không là tài khoản.
CREATE TABLE dbo.[PhieuDanhGia] (
    [Id] uniqueidentifier NOT NULL CONSTRAINT [DF_PhieuDanhGia_Id] DEFAULT (NEWSEQUENTIALID()),
    [LopHocId] uniqueidentifier NOT NULL,
    [NguoiGuiId] uniqueidentifier NOT NULL,
    [MocDanhGia] nvarchar(256) NOT NULL,
    [NoiDung] nvarchar(max) NOT NULL,
    [MucDoHaiLong] int NULL,
    [GuiLuc] datetimeoffset(0) NOT NULL CONSTRAINT [DF_PhieuDanhGia_GuiLuc] DEFAULT (TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00')),
    [RowVersion] rowversion NOT NULL,
    [QuyetDinhDeXuat] varchar(16) NULL,
    CONSTRAINT [PK_PhieuDanhGia] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_PhieuDanhGia_1] CHECK ([QuyetDinhDeXuat] IN (N'TiepTuc', N'DieuChinh', N'Dung')),
    CONSTRAINT [CK_PhieuDanhGia_2] CHECK ([MucDoHaiLong] IS NULL OR [MucDoHaiLong] BETWEEN 1 AND 5)
);
CREATE TABLE dbo.[AspNetUsers] (
    [Id] uniqueidentifier NOT NULL CONSTRAINT [DF_AspNetUsers_Id] DEFAULT (NEWSEQUENTIALID()),
    [UserName] nvarchar(256) NULL,
    [NormalizedUserName] nvarchar(256) NULL,
    [Email] nvarchar(256) NOT NULL,
    [NormalizedEmail] nvarchar(256) NOT NULL,
    [EmailConfirmed] bit NOT NULL CONSTRAINT [DF_AspNetUsers_EmailConfirmed] DEFAULT (0),
    [PasswordHash] nvarchar(max) NULL,
    [SecurityStamp] nvarchar(max) NULL,
    [ConcurrencyStamp] nvarchar(max) NULL,
    [PhoneNumber] nvarchar(32) NULL,
    [PhoneNumberConfirmed] bit NOT NULL CONSTRAINT [DF_AspNetUsers_PhoneNumberConfirmed] DEFAULT (0),
    [TwoFactorEnabled] bit NOT NULL CONSTRAINT [DF_AspNetUsers_TwoFactorEnabled] DEFAULT (0),
    [LockoutEnd] datetimeoffset(0) NULL,
    [LockoutEnabled] bit NOT NULL CONSTRAINT [DF_AspNetUsers_LockoutEnabled] DEFAULT (0),
    [AccessFailedCount] int NOT NULL CONSTRAINT [DF_AspNetUsers_AccessFailedCount] DEFAULT (0),
    [HoTen] nvarchar(256) NOT NULL,
    [AnhDaiDien] nvarchar(512) NULL,
    [TrangThai] varchar(32) NOT NULL CONSTRAINT [DF_AspNetUsers_TrangThai] DEFAULT ('HoatDong'),
    CONSTRAINT [PK_AspNetUsers] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_AspNetUsers_1] CHECK ([AccessFailedCount] >= 0),
    CONSTRAINT [CK_AspNetUsers_2] CHECK ([TrangThai] IN (N'HoatDong', N'BiKhoa'))
);
CREATE TABLE dbo.[AspNetRoles] (
    [Id] uniqueidentifier NOT NULL CONSTRAINT [DF_AspNetRoles_Id] DEFAULT (NEWSEQUENTIALID()),
    [Name] nvarchar(256) NULL,
    [NormalizedName] nvarchar(256) NULL,
    [ConcurrencyStamp] nvarchar(max) NULL,
    CONSTRAINT [PK_AspNetRoles] PRIMARY KEY ([Id])
);
CREATE TABLE dbo.[AspNetUserRoles] (
    [UserId] uniqueidentifier NOT NULL,
    [RoleId] uniqueidentifier NOT NULL,
    CONSTRAINT [PK_AspNetUserRoles] PRIMARY KEY ([UserId], [RoleId])
);
CREATE TABLE dbo.[AspNetUserClaims] (
    [Id] int IDENTITY(1,1) NOT NULL,
    [UserId] uniqueidentifier NOT NULL,
    [ClaimType] nvarchar(max) NULL,
    [ClaimValue] nvarchar(max) NULL,
    CONSTRAINT [PK_AspNetUserClaims] PRIMARY KEY ([Id])
);
CREATE TABLE dbo.[AspNetRoleClaims] (
    [Id] int IDENTITY(1,1) NOT NULL,
    [RoleId] uniqueidentifier NOT NULL,
    [ClaimType] nvarchar(max) NULL,
    [ClaimValue] nvarchar(max) NULL,
    CONSTRAINT [PK_AspNetRoleClaims] PRIMARY KEY ([Id])
);
CREATE TABLE dbo.[AspNetUserLogins] (
    [LoginProvider] nvarchar(128) NOT NULL,
    [ProviderKey] nvarchar(128) NOT NULL,
    [ProviderDisplayName] nvarchar(max) NULL,
    [UserId] uniqueidentifier NOT NULL,
    CONSTRAINT [PK_AspNetUserLogins] PRIMARY KEY ([LoginProvider], [ProviderKey])
);
CREATE TABLE dbo.[AspNetUserTokens] (
    [UserId] uniqueidentifier NOT NULL,
    [LoginProvider] nvarchar(128) NOT NULL,
    [Name] nvarchar(128) NOT NULL,
    [Value] nvarchar(max) NULL,
    CONSTRAINT [PK_AspNetUserTokens] PRIMARY KEY ([UserId], [LoginProvider], [Name])
);
CREATE TABLE dbo.[HocSinh] (
    [TaiKhoanId] uniqueidentifier NOT NULL,
    CONSTRAINT [PK_HocSinh] PRIMARY KEY ([TaiKhoanId])
);
CREATE TABLE dbo.[PhuHuynh] (
    [TaiKhoanId] uniqueidentifier NOT NULL,
    CONSTRAINT [PK_PhuHuynh] PRIMARY KEY ([TaiKhoanId])
);
CREATE TABLE dbo.[PhienDangNhap] (
    [Id] uniqueidentifier NOT NULL CONSTRAINT [DF_PhienDangNhap_Id] DEFAULT (NEWSEQUENTIALID()),
    [TaiKhoanId] uniqueidentifier NOT NULL,
    [TaoLuc] datetimeoffset(0) NOT NULL CONSTRAINT [DF_PhienDangNhap_TaoLuc] DEFAULT (TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00')),
    [HoatDongCuoiLuc] datetimeoffset(0) NOT NULL CONSTRAINT [DF_PhienDangNhap_HoatDongCuoiLuc] DEFAULT (TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00')),
    [ThuHoiLuc] datetimeoffset(0) NULL,
    [LyDoThuHoi] nvarchar(2000) NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_PhienDangNhap] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_PhienDangNhap_1] CHECK ([HoatDongCuoiLuc] >= [TaoLuc]),
    CONSTRAINT [CK_PhienDangNhap_2] CHECK ([ThuHoiLuc] IS NULL OR [ThuHoiLuc] >= [TaoLuc])
);
CREATE TABLE dbo.[TrangThaiThuDangNhap] (
    [LoaiKhoa] varchar(32) NOT NULL,
    [GiaTriKhoa] nvarchar(256) NOT NULL,
    [SoLanSai] int NOT NULL CONSTRAINT [DF_TrangThaiThuDangNhap_SoLanSai] DEFAULT (0),
    [LanSaiCuoiLuc] datetimeoffset(0) NOT NULL CONSTRAINT [DF_TrangThaiThuDangNhap_LanSaiCuoiLuc] DEFAULT (TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00')),
    [ChoDenLuc] datetimeoffset(0) NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_TrangThaiThuDangNhap] PRIMARY KEY ([LoaiKhoa], [GiaTriKhoa]),
    CONSTRAINT [CK_TrangThaiThuDangNhap_1] CHECK ([LoaiKhoa] IN (N'TaiKhoan', N'DiaChiIp')),
    CONSTRAINT [CK_TrangThaiThuDangNhap_2] CHECK ([SoLanSai] >= 0)
);
CREATE TABLE dbo.[BaoCaoViPham] (
    [Id] uniqueidentifier NOT NULL CONSTRAINT [DF_BaoCaoViPham_Id] DEFAULT (NEWSEQUENTIALID()),
    [NguoiBaoCaoId] uniqueidentifier NOT NULL,
    [LoaiDoiTuong] varchar(32) NOT NULL,
    [DoiTuongId] uniqueidentifier NOT NULL,
    [LyDo] nvarchar(2000) NOT NULL,
    [MoTa] nvarchar(max) NOT NULL,
    [TrangThai] varchar(32) NOT NULL,
    [NguoiXuLyId] uniqueidentifier NULL,
    [KetLuan] nvarchar(2000) NULL,
    [XuLyLuc] datetimeoffset(0) NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_BaoCaoViPham] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_BaoCaoViPham_1] CHECK ([LoaiDoiTuong] IN (N'TaiKhoan', N'HoSoGiaSu', N'NhuCauHoc', N'LopHoc')),
    CONSTRAINT [CK_BaoCaoViPham_2] CHECK ([TrangThai] IN (N'ChoXuLy', N'DangXuLy', N'DaXuLy'))
);
CREATE TABLE dbo.[NhatKyQuanTri] (
    [Id] uniqueidentifier NOT NULL CONSTRAINT [DF_NhatKyQuanTri_Id] DEFAULT (NEWSEQUENTIALID()),
    [NguoiThucHienId] uniqueidentifier NOT NULL,
    [ThoiDiem] datetimeoffset(0) NOT NULL CONSTRAINT [DF_NhatKyQuanTri_ThoiDiem] DEFAULT (TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00')),
    [HanhDong] nvarchar(256) NOT NULL,
    [LoaiDoiTuong] nvarchar(256) NOT NULL,
    [DoiTuongId] nvarchar(256) NOT NULL,
    [KetQua] nvarchar(256) NOT NULL,
    [MaLienKetYeuCau] nvarchar(256) NOT NULL,
    CONSTRAINT [PK_NhatKyQuanTri] PRIMARY KEY ([Id])
);
ALTER TABLE dbo.[HoSoGiaSu] WITH CHECK ADD CONSTRAINT [FK_HoSoGiaSu_GiaSuId] FOREIGN KEY ([GiaSuId]) REFERENCES dbo.[GiaSu]([TaiKhoanId]) ON DELETE NO ACTION ON UPDATE NO ACTION;
CREATE UNIQUE INDEX [UQ_GiaSu_HoSoGiaSu] ON dbo.[HoSoGiaSu] ([GiaSuId]);
ALTER TABLE dbo.[HoSoGiaSuMonDay] WITH CHECK ADD CONSTRAINT [FK_HoSoGiaSuMonDay_HoSoGiaSuId] FOREIGN KEY ([HoSoGiaSuId]) REFERENCES dbo.[HoSoGiaSu]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[HoSoGiaSuMonDay] WITH CHECK ADD CONSTRAINT [FK_HoSoGiaSuMonDay_MonHocId] FOREIGN KEY ([MonHocId]) REFERENCES dbo.[MonHoc]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
CREATE INDEX [IX_Mon_HoSoGiaSuMonDay] ON dbo.[HoSoGiaSuMonDay] ([MonHocId], [HoSoGiaSuId]);
ALTER TABLE dbo.[NhuCauHoc] WITH CHECK ADD CONSTRAINT [FK_NhuCauHoc_ChuSoHuuId] FOREIGN KEY ([ChuSoHuuId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[NhuCauHoc] WITH CHECK ADD CONSTRAINT [FK_NhuCauHoc_MonHocId] FOREIGN KEY ([MonHocId]) REFERENCES dbo.[MonHoc]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
CREATE INDEX [IX_TimKiem_NhuCauHoc] ON dbo.[NhuCauHoc] ([TrangThai], [MonHocId], [LoaiNhuCau]);
ALTER TABLE dbo.[KhungGioRanh] WITH CHECK ADD CONSTRAINT [FK_KhungGioRanh_NhuCauId] FOREIGN KEY ([NhuCauId]) REFERENCES dbo.[NhuCauHoc]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[YeuCauKetNoiLopHoc] WITH CHECK ADD CONSTRAINT [FK_YeuCauKetNoiLopHoc_GiaSuId] FOREIGN KEY ([GiaSuId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[YeuCauKetNoiLopHoc] WITH CHECK ADD CONSTRAINT [FK_YeuCauKetNoiLopHoc_BenHocId] FOREIGN KEY ([BenHocId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[YeuCauKetNoiLopHoc] WITH CHECK ADD CONSTRAINT [FK_YeuCauKetNoiLopHoc_NguoiGuiId] FOREIGN KEY ([NguoiGuiId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[YeuCauKetNoiLopHoc] WITH CHECK ADD CONSTRAINT [FK_YeuCauKetNoiLopHoc_NhuCauId] FOREIGN KEY ([NhuCauId]) REFERENCES dbo.[NhuCauHoc]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[YeuCauKetNoiLopHoc] WITH CHECK ADD CONSTRAINT [FK_YeuCauKetNoiLopHoc_MonHocId] FOREIGN KEY ([MonHocId]) REFERENCES dbo.[MonHoc]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[YeuCauKetNoiLopHoc] WITH CHECK ADD CONSTRAINT [FK_YeuCauKetNoiLopHoc_LienHeId] FOREIGN KEY ([LienHeId]) REFERENCES dbo.[YeuCauLienHe]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[YeuCauKetNoiLopHoc] WITH CHECK ADD CONSTRAINT [FK_YeuCauKetNoiLopHoc_NguoiDeXuatId] FOREIGN KEY ([NguoiDeXuatId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
CREATE INDEX [IX_HetHan_YeuCauKetNoiLopHoc] ON dbo.[YeuCauKetNoiLopHoc] ([TrangThai], [HetHanLuc]);
ALTER TABLE dbo.[YeuCauHuyKetNoi] WITH CHECK ADD CONSTRAINT [FK_YeuCauHuyKetNoi_LopHocId] FOREIGN KEY ([LopHocId]) REFERENCES dbo.[LopHoc]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[YeuCauHuyKetNoi] WITH CHECK ADD CONSTRAINT [FK_YeuCauHuyKetNoi_NguoiGuiId] FOREIGN KEY ([NguoiGuiId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
CREATE INDEX [IX_HetHan_YeuCauHuyKetNoi] ON dbo.[YeuCauHuyKetNoi] ([TrangThai], [HetHanLuc]);
ALTER TABLE dbo.[CuocHoiThoai] WITH CHECK ADD CONSTRAINT [FK_CuocHoiThoai_GiaSuId] FOREIGN KEY ([GiaSuId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[CuocHoiThoai] WITH CHECK ADD CONSTRAINT [FK_CuocHoiThoai_BenHocId] FOREIGN KEY ([BenHocId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[CuocHoiThoai] WITH CHECK ADD CONSTRAINT [FK_CuocHoiThoai_LopHocId] FOREIGN KEY ([LopHocId]) REFERENCES dbo.[LopHoc]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[CuocHoiThoai] WITH CHECK ADD CONSTRAINT [FK_CuocHoiThoai_HoiThoaiTruocKetNoiId] FOREIGN KEY ([HoiThoaiTruocKetNoiId]) REFERENCES dbo.[CuocHoiThoai]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[CuocHoiThoai] WITH CHECK ADD CONSTRAINT [FK_CuocHoiThoai_LienHeId] FOREIGN KEY ([LienHeId]) REFERENCES dbo.[YeuCauLienHe]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
CREATE UNIQUE INDEX [UQ_TruocKetNoi_CuocHoiThoai] ON dbo.[CuocHoiThoai] ([LienHeId]) WHERE [LoaiHoiThoai]='TruocKetNoi';
ALTER TABLE dbo.[TinNhan] WITH CHECK ADD CONSTRAINT [FK_TinNhan_CuocHoiThoaiId] FOREIGN KEY ([CuocHoiThoaiId]) REFERENCES dbo.[CuocHoiThoai]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[TinNhan] WITH CHECK ADD CONSTRAINT [FK_TinNhan_NguoiGuiId] FOREIGN KEY ([NguoiGuiId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
CREATE UNIQUE INDEX [UQ_Retry_TinNhan] ON dbo.[TinNhan] ([NguoiGuiId], [MaThaoTac]);
CREATE INDEX [IX_LichSu_TinNhan] ON dbo.[TinNhan] ([CuocHoiThoaiId], [GuiLuc], [Id]);
ALTER TABLE dbo.[LopHoc] WITH CHECK ADD CONSTRAINT [FK_LopHoc_YeuCauKetNoiId] FOREIGN KEY ([YeuCauKetNoiId]) REFERENCES dbo.[YeuCauKetNoiLopHoc]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[LopHoc] WITH CHECK ADD CONSTRAINT [FK_LopHoc_GiaSuId] FOREIGN KEY ([GiaSuId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[LopHoc] WITH CHECK ADD CONSTRAINT [FK_LopHoc_BenHocId] FOREIGN KEY ([BenHocId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[LopHoc] WITH CHECK ADD CONSTRAINT [FK_LopHoc_MonHocId] FOREIGN KEY ([MonHocId]) REFERENCES dbo.[MonHoc]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
CREATE UNIQUE INDEX [UQ_YeuCau_LopHoc] ON dbo.[LopHoc] ([YeuCauKetNoiId]);
ALTER TABLE dbo.[ThanhVienLopHoc] WITH CHECK ADD CONSTRAINT [FK_ThanhVienLopHoc_LopHocId] FOREIGN KEY ([LopHocId]) REFERENCES dbo.[LopHoc]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[ThanhVienLopHoc] WITH CHECK ADD CONSTRAINT [FK_ThanhVienLopHoc_TaiKhoanId] FOREIGN KEY ([TaiKhoanId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[ThanhVienLopHoc] WITH CHECK ADD CONSTRAINT [FK_ThanhVienLopHoc_NguoiDeNghiId] FOREIGN KEY ([NguoiDeNghiId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
CREATE UNIQUE INDEX [UQ_ChuaRoi_ThanhVienLopHoc] ON dbo.[ThanhVienLopHoc] ([LopHocId], [TaiKhoanId]) WHERE [RoiLopLuc] IS NULL AND [TrangThaiDuyet] <> 'TuChoi';
ALTER TABLE dbo.[LichHoc] WITH CHECK ADD CONSTRAINT [FK_LichHoc_LopHocId] FOREIGN KEY ([LopHocId]) REFERENCES dbo.[LopHoc]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[LichHoc] WITH CHECK ADD CONSTRAINT [FK_LichHoc_LichGocId] FOREIGN KEY ([LichGocId]) REFERENCES dbo.[LichHoc]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
CREATE INDEX [IX_Lop_LichHoc] ON dbo.[LichHoc] ([LopHocId], [BatDauLuc]);
ALTER TABLE dbo.[BuoiHoc] WITH CHECK ADD CONSTRAINT [FK_BuoiHoc_LichHocId] FOREIGN KEY ([LichHocId]) REFERENCES dbo.[LichHoc]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[BuoiHoc] WITH CHECK ADD CONSTRAINT [FK_BuoiHoc_NguoiGhiNhanId] FOREIGN KEY ([NguoiGhiNhanId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
CREATE UNIQUE INDEX [UQ_Lich_BuoiHoc] ON dbo.[BuoiHoc] ([LichHocId]);
ALTER TABLE dbo.[BaiTapGiao] WITH CHECK ADD CONSTRAINT [FK_BaiTapGiao_LopHocId] FOREIGN KEY ([LopHocId]) REFERENCES dbo.[LopHoc]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[BaiTapGiao] WITH CHECK ADD CONSTRAINT [FK_BaiTapGiao_BuoiHocId] FOREIGN KEY ([BuoiHocId]) REFERENCES dbo.[BuoiHoc]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[BaiTapGiao] WITH CHECK ADD CONSTRAINT [FK_BaiTapGiao_NguoiGiaoId] FOREIGN KEY ([NguoiGiaoId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[BaiTapNop] WITH CHECK ADD CONSTRAINT [FK_BaiTapNop_BaiTapGiaoId] FOREIGN KEY ([BaiTapGiaoId]) REFERENCES dbo.[BaiTapGiao]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[BaiTapNop] WITH CHECK ADD CONSTRAINT [FK_BaiTapNop_NguoiNopId] FOREIGN KEY ([NguoiNopId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
CREATE UNIQUE INDEX [UQ_Retry_BaiTapNop] ON dbo.[BaiTapNop] ([NguoiNopId], [MaThaoTac]);
CREATE UNIQUE INDEX [UQ_Lan_BaiTapNop] ON dbo.[BaiTapNop] ([BaiTapGiaoId], [LanNop]);
ALTER TABLE dbo.[KetQuaChamBai] WITH CHECK ADD CONSTRAINT [FK_KetQuaChamBai_BaiTapNopId] FOREIGN KEY ([BaiTapNopId]) REFERENCES dbo.[BaiTapNop]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[KetQuaChamBai] WITH CHECK ADD CONSTRAINT [FK_KetQuaChamBai_NguoiChamId] FOREIGN KEY ([NguoiChamId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
CREATE UNIQUE INDEX [UQ_BaiNop_KetQuaChamBai] ON dbo.[KetQuaChamBai] ([BaiTapNopId]);
ALTER TABLE dbo.[GiaSu] WITH CHECK ADD CONSTRAINT [FK_GiaSu_TaiKhoanId] FOREIGN KEY ([TaiKhoanId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[TepDinhKem] WITH CHECK ADD CONSTRAINT [FK_TepDinhKem_NguoiTaiLenId] FOREIGN KEY ([NguoiTaiLenId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[TepDinhKem] WITH CHECK ADD CONSTRAINT [FK_TepDinhKem_HoSoGiaSuId] FOREIGN KEY ([HoSoGiaSuId]) REFERENCES dbo.[HoSoGiaSu]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[TepDinhKem] WITH CHECK ADD CONSTRAINT [FK_TepDinhKem_BaiTapGiaoId] FOREIGN KEY ([BaiTapGiaoId]) REFERENCES dbo.[BaiTapGiao]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[TepDinhKem] WITH CHECK ADD CONSTRAINT [FK_TepDinhKem_BaiTapNopId] FOREIGN KEY ([BaiTapNopId]) REFERENCES dbo.[BaiTapNop]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[TepDinhKem] WITH CHECK ADD CONSTRAINT [FK_TepDinhKem_TinNhanId] FOREIGN KEY ([TinNhanId]) REFERENCES dbo.[TinNhan]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
CREATE UNIQUE INDEX [UQ_KhoaLuuTru_TepDinhKem] ON dbo.[TepDinhKem] ([TenLuuTru]);
ALTER TABLE dbo.[ThongBao] WITH CHECK ADD CONSTRAINT [FK_ThongBao_NguoiNhanId] FOREIGN KEY ([NguoiNhanId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[ThongBao] WITH CHECK ADD CONSTRAINT [FK_ThongBao_MaSuKien] FOREIGN KEY ([MaSuKien]) REFERENCES dbo.[SuKienChoXuLy]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
CREATE UNIQUE INDEX [UQ_SuKien_ThongBao] ON dbo.[ThongBao] ([MaSuKien], [NguoiNhanId]);
CREATE INDEX [IX_HopTin_ThongBao] ON dbo.[ThongBao] ([NguoiNhanId], [DaDocLuc], [TaoLuc]);
CREATE INDEX [IX_HangDoi_SuKienChoXuLy] ON dbo.[SuKienChoXuLy] ([TrangThai], [ThuLaiLuc], [LeaseHetHanLuc]);
ALTER TABLE dbo.[YeuCauLienHe] WITH CHECK ADD CONSTRAINT [FK_YeuCauLienHe_GiaSuId] FOREIGN KEY ([GiaSuId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[YeuCauLienHe] WITH CHECK ADD CONSTRAINT [FK_YeuCauLienHe_BenHocId] FOREIGN KEY ([BenHocId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[YeuCauLienHe] WITH CHECK ADD CONSTRAINT [FK_YeuCauLienHe_NguoiGuiId] FOREIGN KEY ([NguoiGuiId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[YeuCauLienHe] WITH CHECK ADD CONSTRAINT [FK_YeuCauLienHe_NguoiPhanHoiId] FOREIGN KEY ([NguoiPhanHoiId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
CREATE UNIQUE INDEX [UQ_DangDung_YeuCauLienHe] ON dbo.[YeuCauLienHe] ([GiaSuId], [BenHocId]) WHERE [TrangThai] IN ('ChoPhanHoi','ChapNhan');
CREATE INDEX [IX_NguoiNhan_YeuCauLienHe] ON dbo.[YeuCauLienHe] ([GiaSuId], [BenHocId], [TrangThai]);
ALTER TABLE dbo.[KhungGioDeXuat] WITH CHECK ADD CONSTRAINT [FK_KhungGioDeXuat_YeuCauKetNoiId] FOREIGN KEY ([YeuCauKetNoiId]) REFERENCES dbo.[YeuCauKetNoiLopHoc]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
CREATE UNIQUE INDEX [UQ_Khung_KhungGioDeXuat] ON dbo.[KhungGioDeXuat] ([YeuCauKetNoiId], [ThuTrongTuan], [GioBatDau]);
ALTER TABLE dbo.[LichSuGhiNhanBuoiHoc] WITH CHECK ADD CONSTRAINT [FK_LichSuGhiNhanBuoiHoc_BuoiHocId] FOREIGN KEY ([BuoiHocId]) REFERENCES dbo.[BuoiHoc]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[LichSuGhiNhanBuoiHoc] WITH CHECK ADD CONSTRAINT [FK_LichSuGhiNhanBuoiHoc_NguoiGhiNhanId] FOREIGN KEY ([NguoiGhiNhanId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[LichSuGhiNhanBuoiHoc] WITH CHECK ADD CONSTRAINT [FK_LichSuGhiNhanBuoiHoc_NguoiSuaId] FOREIGN KEY ([NguoiSuaId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
CREATE UNIQUE INDEX [UQ_PhienBan_LichSuGhiNhanBuoiHoc] ON dbo.[LichSuGhiNhanBuoiHoc] ([BuoiHocId], [PhienBan]);
INSERT dbo.MonHoc(TenMon,DangSuDung) VALUES(N'Toán Học',1),(N'Ngữ Văn',1),(N'Tiếng Anh',1),(N'Vật Lý',1),(N'Hóa Học',1),(N'Lịch Sử',1),(N'Địa Lý',1),(N'Sinh học',1),(N'GDCD',1);
ALTER TABLE dbo.[PhieuDanhGia] WITH CHECK ADD CONSTRAINT [FK_PhieuDanhGia_LopHocId] FOREIGN KEY ([LopHocId]) REFERENCES dbo.[LopHoc]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[PhieuDanhGia] WITH CHECK ADD CONSTRAINT [FK_PhieuDanhGia_NguoiGuiId] FOREIGN KEY ([NguoiGuiId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
CREATE UNIQUE INDEX [UserNameIndex_AspNetUsers] ON dbo.[AspNetUsers] ([NormalizedUserName]) WHERE [NormalizedUserName] IS NOT NULL;
CREATE UNIQUE INDEX [EmailIndex_AspNetUsers] ON dbo.[AspNetUsers] ([NormalizedEmail]);
CREATE UNIQUE INDEX [RoleNameIndex_AspNetRoles] ON dbo.[AspNetRoles] ([NormalizedName]) WHERE [NormalizedName] IS NOT NULL;
ALTER TABLE dbo.[AspNetUserRoles] WITH CHECK ADD CONSTRAINT [FK_AspNetUserRoles_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[AspNetUserRoles] WITH CHECK ADD CONSTRAINT [FK_AspNetUserRoles_RoleId] FOREIGN KEY ([RoleId]) REFERENCES dbo.[AspNetRoles]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
CREATE UNIQUE INDEX [UQ_MotVaiTro_AspNetUserRoles] ON dbo.[AspNetUserRoles] ([UserId]);
ALTER TABLE dbo.[AspNetUserClaims] WITH CHECK ADD CONSTRAINT [FK_AspNetUserClaims_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[AspNetRoleClaims] WITH CHECK ADD CONSTRAINT [FK_AspNetRoleClaims_RoleId] FOREIGN KEY ([RoleId]) REFERENCES dbo.[AspNetRoles]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[AspNetUserLogins] WITH CHECK ADD CONSTRAINT [FK_AspNetUserLogins_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[AspNetUserTokens] WITH CHECK ADD CONSTRAINT [FK_AspNetUserTokens_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[HocSinh] WITH CHECK ADD CONSTRAINT [FK_HocSinh_TaiKhoanId] FOREIGN KEY ([TaiKhoanId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[PhuHuynh] WITH CHECK ADD CONSTRAINT [FK_PhuHuynh_TaiKhoanId] FOREIGN KEY ([TaiKhoanId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[PhienDangNhap] WITH CHECK ADD CONSTRAINT [FK_PhienDangNhap_TaiKhoanId] FOREIGN KEY ([TaiKhoanId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
CREATE INDEX [IX_TaiKhoan_PhienDangNhap] ON dbo.[PhienDangNhap] ([TaiKhoanId], [ThuHoiLuc], [HoatDongCuoiLuc]);
ALTER TABLE dbo.[BaoCaoViPham] WITH CHECK ADD CONSTRAINT [FK_BaoCaoViPham_NguoiBaoCaoId] FOREIGN KEY ([NguoiBaoCaoId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[BaoCaoViPham] WITH CHECK ADD CONSTRAINT [FK_BaoCaoViPham_NguoiXuLyId] FOREIGN KEY ([NguoiXuLyId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.[NhatKyQuanTri] WITH CHECK ADD CONSTRAINT [FK_NhatKyQuanTri_NguoiThucHienId] FOREIGN KEY ([NguoiThucHienId]) REFERENCES dbo.[AspNetUsers]([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE dbo.TepDinhKem ADD CONSTRAINT FK_TepDinhKem_BaoCaoViPhamId FOREIGN KEY(BaoCaoViPhamId) REFERENCES dbo.BaoCaoViPham(Id);
INSERT dbo.AspNetRoles(Id,Name,NormalizedName,ConcurrencyStamp) VALUES
('00000001-0000-0000-0000-000000000000',N'HocSinh',N'HOCSINH',CONVERT(nvarchar(36),NEWID())),
('00000002-0000-0000-0000-000000000000',N'PhuHuynh',N'PHUHUYNH',CONVERT(nvarchar(36),NEWID())),
('00000003-0000-0000-0000-000000000000',N'GiaSu',N'GIASU',CONVERT(nvarchar(36),NEWID())),
('00000004-0000-0000-0000-000000000000',N'QuanTri',N'QUANTRI',CONVERT(nvarchar(36),NEWID()));
COMMIT TRANSACTION;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW;
END CATCH;
GO

CREATE OR ALTER VIEW dbo.NguoiThamGia AS
SELECT u.Id,u.HoTen,r.Name AS LoaiNguoi
FROM dbo.AspNetUsers u
JOIN dbo.AspNetUserRoles ur ON ur.UserId=u.Id
JOIN dbo.AspNetRoles r ON r.Id=ur.RoleId
WHERE u.TrangThai='HoatDong';
GO
CREATE OR ALTER VIEW dbo.vw_GiaSuCongKhai AS
SELECT h.Id, h.GiaSuId, n.HoTen, h.TrinhDo, h.ChuyenMon, h.KinhNghiem, h.MoTa,
       h.KhuVuc, h.RowVersion
FROM dbo.HoSoGiaSu h JOIN dbo.GiaSu g ON g.TaiKhoanId=h.GiaSuId
JOIN dbo.NguoiThamGia n ON n.Id=g.TaiKhoanId
WHERE h.TrangThaiDuyet='DaDuyet';
GO
CREATE OR ALTER VIEW dbo.vw_NhuCauCongKhai AS
SELECT Id, ChuSoHuuId, LoaiNhuCau, MonHocId, KhoiLop, HocLuc, MucTieu, SoBuoiTuan,
       HinhThucHoc, KhuVuc, HocPhiDuKien, DonViHocPhi, RowVersion
FROM dbo.NhuCauHoc WHERE TrangThai='DangMo';
GO
CREATE OR ALTER VIEW dbo.vw_TienDoBaiTap AS
SELECT g.Id AS BaiTapGiaoId, g.LopHocId, g.TieuDe, g.HanNopLuc,
       n.Id AS BaiTapNopMoiNhatId, n.LanNop, n.NopLuc, k.Diem, k.NhanXet, k.ChamLuc
FROM dbo.BaiTapGiao g
OUTER APPLY (SELECT TOP(1) * FROM dbo.BaiTapNop x WHERE x.BaiTapGiaoId=g.Id ORDER BY x.LanNop DESC) n
LEFT JOIN dbo.KetQuaChamBai k ON k.BaiTapNopId=n.Id;
GO
CREATE OR ALTER VIEW dbo.vw_DanhSachBuoiHoc AS
SELECT l.Id AS LichHocId,l.LopHocId,l.TieuDe,l.BatDauLuc,l.KetThucLuc,b.Id AS BuoiHocId,b.KetQuaBuoiHoc,b.NhanXet,b.PhienBan,b.CapNhatLuc,
 CASE WHEN l.TrangThai='DaHuy' THEN 'DaHuy' WHEN b.Id IS NOT NULL THEN 'DaGhiNhan' WHEN l.KetThucLuc<=SYSDATETIMEOFFSET() THEN 'DaQuaGio' WHEN l.BatDauLuc<=SYSDATETIMEOFFSET() THEN 'DangDienRa' ELSE 'SapDienRa' END AS TrangThaiHienThi
FROM dbo.LichHoc l LEFT JOIN dbo.BuoiHoc b ON b.LichHocId=l.Id;
GO
CREATE OR ALTER TRIGGER dbo.tr_BaiTapGiao_CungLop ON dbo.BaiTapGiao AFTER INSERT,UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i JOIN dbo.BuoiHoc b ON b.Id=i.BuoiHocId JOIN dbo.LichHoc l ON l.Id=b.LichHocId WHERE l.LopHocId<>i.LopHocId)
   THROW 51020,N'Buổi học của bài tập phải thuộc đúng lớp.',1;
END;
GO
CREATE OR ALTER TRIGGER dbo.tr_LichHoc_BuoiBu ON dbo.LichHoc AFTER INSERT,UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i JOIN dbo.LichHoc g ON g.Id=i.LichGocId WHERE i.LopHocId<>g.LopHocId OR i.Id=g.Id)
   THROW 51021,N'Lịch gốc phải thuộc cùng lớp và không được trỏ chính nó.',1;
END;
GO
CREATE OR ALTER TRIGGER dbo.tr_NhuCau_MonDangKy ON dbo.NhuCauHoc AFTER INSERT,UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i WHERE i.LoaiNhuCau='NhanLop' AND NOT EXISTS(SELECT 1 FROM dbo.HoSoGiaSu h JOIN dbo.HoSoGiaSuMonDay m ON m.HoSoGiaSuId=h.Id WHERE h.GiaSuId=i.ChuSoHuuId AND m.MonHocId=i.MonHocId))
 THROW 51110,N'Nhu cầu nhận lớp chỉ dùng môn đã đăng ký trong hồ sơ.',1;
END;
GO
CREATE OR ALTER TRIGGER dbo.tr_MonDay_GiuNhuCauMo ON dbo.HoSoGiaSuMonDay AFTER DELETE,UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM deleted d JOIN dbo.HoSoGiaSu h ON h.Id=d.HoSoGiaSuId JOIN dbo.NhuCauHoc n ON n.ChuSoHuuId=h.GiaSuId AND n.MonHocId=d.MonHocId AND n.LoaiNhuCau='NhanLop' AND n.TrangThai='DangMo' WHERE NOT EXISTS(SELECT 1 FROM dbo.HoSoGiaSuMonDay m WHERE m.HoSoGiaSuId=d.HoSoGiaSuId AND m.MonHocId=d.MonHocId))
 THROW 51111,N'Đóng nhu cầu đang mở trước khi bỏ môn khỏi hồ sơ.',1;
END;
GO
CREATE OR ALTER TRIGGER dbo.tr_KhungGioRanh_KhongChongLan ON dbo.KhungGioRanh AFTER INSERT,UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i JOIN dbo.KhungGioRanh a ON a.NhuCauId=i.NhuCauId AND a.ThuTrongTuan=i.ThuTrongTuan AND a.Id<>i.Id AND a.GioBatDau<i.GioKetThuc AND i.GioBatDau<a.GioKetThuc)
 THROW 51112,N'Khung giờ trong cùng ngày không được chồng lấn.',1;
END;
GO
CREATE OR ALTER TRIGGER dbo.tr_KhungGioDeXuat_KhongChongLan ON dbo.KhungGioDeXuat AFTER INSERT,UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i JOIN dbo.KhungGioDeXuat a ON a.YeuCauKetNoiId=i.YeuCauKetNoiId AND a.ThuTrongTuan=i.ThuTrongTuan AND a.Id<>i.Id AND a.GioBatDau<i.GioKetThuc AND i.GioBatDau<a.GioKetThuc)
 THROW 51112,N'Khung giờ trong cùng ngày không được chồng lấn.',1;
END;
GO
CREATE OR ALTER TRIGGER dbo.tr_KetNoi_LienHeChapNhan ON dbo.YeuCauKetNoiLopHoc AFTER INSERT,UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i JOIN dbo.YeuCauLienHe h ON h.Id=i.LienHeId WHERE h.TrangThai<>'ChapNhan' OR h.GiaSuId<>i.GiaSuId OR h.BenHocId<>i.BenHocId)
 THROW 51113,N'Kết nối phải có liên hệ đã chấp nhận của đúng hai bên.',1;
 IF EXISTS(SELECT 1 FROM inserted i JOIN dbo.NhuCauHoc n ON n.Id=i.NhuCauId WHERE n.ChuSoHuuId<>i.BenHocId OR n.LoaiNhuCau<>'TimGiaSu')
 THROW 51114,N'Nhu cầu gắn yêu cầu kết nối phải thuộc bên học.',1;
 IF EXISTS(SELECT 1 FROM inserted i WHERE i.TrangThai='ChoGiaSu' AND (i.NguoiGuiId<>i.BenHocId OR i.NguoiDeXuatId IS NOT NULL))
 THROW 51115,N'Chờ gia sư là yêu cầu ban đầu của bên học, chưa có đề xuất.',1;
 IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON d.Id=i.Id WHERE d.TrangThai IN ('DaChapNhan','TuChoi','DaRut','HetHan'))
 THROW 51116,N'Yêu cầu đã đóng không được sửa hoặc chuyển trạng thái lại.',1;
END;
GO
CREATE OR ALTER TRIGGER dbo.tr_HoiThoai_LienHe ON dbo.CuocHoiThoai AFTER INSERT,UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i JOIN dbo.YeuCauLienHe h ON h.Id=i.LienHeId WHERE i.LoaiHoiThoai='TruocKetNoi' AND (h.TrangThai<>'ChapNhan' OR h.GiaSuId<>i.GiaSuId OR h.BenHocId<>i.BenHocId))
 THROW 51117,N'Hội thoại trước kết nối cần liên hệ đã chấp nhận đúng hai bên.',1;
END;
GO
CREATE OR ALTER TRIGGER dbo.tr_BuoiHoc_SauGioKetThuc ON dbo.BuoiHoc AFTER INSERT,UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i JOIN dbo.LichHoc l ON l.Id=i.LichHocId JOIN dbo.LopHoc c ON c.Id=l.LopHocId WHERE l.TrangThai='DaHuy' OR l.KetThucLuc>SYSDATETIMEOFFSET() OR i.GhiNhanLuc<l.KetThucLuc OR i.NguoiGhiNhanId<>c.GiaSuId)
 THROW 51118,N'Chỉ gia sư của lớp ghi nhận sau giờ kết thúc, không ghi nhận buổi đã hủy.',1;
 IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON d.Id=i.Id WHERE i.LichHocId<>d.LichHocId OR i.PhienBan<>d.PhienBan+1 OR i.CapNhatLuc<d.CapNhatLuc)
 THROW 51119,N'Không đổi lịch của ghi nhận; cập nhật phải tăng đúng một phiên bản.',1;
END;
GO
CREATE OR ALTER TRIGGER dbo.tr_LichHoc_GiuLichSu ON dbo.LichHoc AFTER UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON d.Id=i.Id WHERE d.BatDauLuc<=SYSDATETIMEOFFSET() OR EXISTS(SELECT 1 FROM dbo.BuoiHoc b WHERE b.LichHocId=d.Id))
 THROW 51120,N'Không điều chỉnh hoặc hủy lịch đã bắt đầu/đã ghi nhận.',1;
END;
GO
CREATE OR ALTER TRIGGER dbo.tr_BuoiHoc_LuuPhienBan ON dbo.BuoiHoc AFTER UPDATE AS
BEGIN
 SET NOCOUNT ON;
 INSERT dbo.LichSuGhiNhanBuoiHoc(BuoiHocId,PhienBan,TieuDe,KetQuaBuoiHoc,NoiDungGiangDay,NhanXet,TrangThaiThamDuGiaSu,TrangThaiThamDuBenHoc,NguoiGhiNhanId,GhiNhanLuc,NguoiSuaId,ThayDoiLuc)
 SELECT d.Id,d.PhienBan,d.TieuDe,d.KetQuaBuoiHoc,d.NoiDungGiangDay,d.NhanXet,d.TrangThaiThamDuGiaSu,d.TrangThaiThamDuBenHoc,d.NguoiGhiNhanId,d.GhiNhanLuc,i.NguoiGhiNhanId,i.CapNhatLuc FROM deleted d JOIN inserted i ON i.Id=d.Id;
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_TimKiemGiaSu
 @TuKhoa nvarchar(256)=NULL,@MonHocId int=NULL,@KhuVuc nvarchar(256)=NULL,
 @HocPhiToiDa decimal(18,2)=NULL,@DonViHocPhi varchar(16)=NULL,
 @KhoiLop nvarchar(256)=NULL,@HinhThucHoc varchar(32)=NULL,
 @ThuTrongTuan tinyint=NULL,@GioBatDau time(0)=NULL,@GioKetThuc time(0)=NULL,
 @SapXep varchar(16)='MoiNhat',@Trang int=1,@KichThuocTrang int=20
AS
BEGIN
 SET NOCOUNT ON;
 IF @Trang<1 OR @KichThuocTrang NOT BETWEEN 1 AND 100 THROW 51100,N'Phân trang không hợp lệ.',1;
 IF @SapXep NOT IN ('MoiNhat','HocPhiTang','HocPhiGiam','Ten') THROW 51101,N'Kiểu sắp xếp không hợp lệ.',1;
 IF (@HocPhiToiDa IS NOT NULL OR @SapXep IN ('HocPhiTang','HocPhiGiam')) AND (@DonViHocPhi IS NULL OR @DonViHocPhi NOT IN ('VND/Gio','VND/Buoi')) THROW 51102,N'Lọc/sắp xếp học phí phải cùng đơn vị.',1;
 IF @HocPhiToiDa<0 OR @ThuTrongTuan>6 OR (@GioBatDau IS NOT NULL AND @GioKetThuc IS NOT NULL AND @GioBatDau>=@GioKetThuc) THROW 51103,N'Bộ lọc không hợp lệ.',1;
 ;WITH KetQua AS (
 SELECT v.*,n.Id AS NhuCauId,n.MonHocId,n.KhoiLop,n.MucTieu,n.HinhThucHoc,n.KhuVuc AS KhuVucNhanLop,n.HocPhiDuKien,n.DonViHocPhi,n.TaoLuc AS TaoNhuCauLuc,
 ROW_NUMBER() OVER(PARTITION BY v.Id ORDER BY CASE WHEN @SapXep='HocPhiTang' THEN n.HocPhiDuKien END ASC,CASE WHEN @SapXep='HocPhiGiam' THEN n.HocPhiDuKien END DESC,n.TaoLuc DESC,n.Id DESC) AS ViTri
 FROM dbo.vw_GiaSuCongKhai v JOIN dbo.NhuCauHoc n ON n.ChuSoHuuId=v.GiaSuId AND n.LoaiNhuCau='NhanLop' AND n.TrangThai='DangMo'
 JOIN dbo.HoSoGiaSuMonDay m ON m.HoSoGiaSuId=v.Id AND m.MonHocId=n.MonHocId JOIN dbo.MonHoc mh ON mh.Id=n.MonHocId
 WHERE (@TuKhoa IS NULL OR v.HoTen LIKE N'%'+@TuKhoa+N'%' OR v.ChuyenMon LIKE N'%'+@TuKhoa+N'%' OR mh.TenMon LIKE N'%'+@TuKhoa+N'%' OR n.MucTieu LIKE N'%'+@TuKhoa+N'%')
 AND (@MonHocId IS NULL OR n.MonHocId=@MonHocId) AND (@KhoiLop IS NULL OR n.KhoiLop=@KhoiLop)
 AND (@HinhThucHoc IS NULL OR n.HinhThucHoc=@HinhThucHoc) AND (@KhuVuc IS NULL OR n.KhuVuc LIKE N'%'+@KhuVuc+N'%')
 AND (@HocPhiToiDa IS NULL OR (n.HocPhiDuKien<=@HocPhiToiDa AND n.DonViHocPhi=@DonViHocPhi))
 AND (@SapXep NOT IN ('HocPhiTang','HocPhiGiam') OR (n.HocPhiDuKien IS NOT NULL AND n.DonViHocPhi=@DonViHocPhi))
 AND ((@ThuTrongTuan IS NULL AND @GioBatDau IS NULL AND @GioKetThuc IS NULL) OR EXISTS(SELECT 1 FROM dbo.KhungGioRanh k WHERE k.NhuCauId=n.Id AND (@ThuTrongTuan IS NULL OR k.ThuTrongTuan=@ThuTrongTuan) AND (@GioBatDau IS NULL OR k.GioBatDau<=@GioBatDau) AND (@GioKetThuc IS NULL OR k.GioKetThuc>=@GioKetThuc)))
 ) SELECT *,COUNT_BIG(*) OVER() AS TongKetQua FROM KetQua WHERE ViTri=1
 ORDER BY CASE WHEN @SapXep='Ten' THEN HoTen END,CASE WHEN @SapXep='HocPhiTang' THEN HocPhiDuKien END ASC,CASE WHEN @SapXep='HocPhiGiam' THEN HocPhiDuKien END DESC,TaoNhuCauLuc DESC,Id DESC
 OFFSET (CONVERT(bigint,@Trang)-1)*@KichThuocTrang ROWS FETCH NEXT @KichThuocTrang ROWS ONLY;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_NopBaiTap
 @BaiTapGiaoId uniqueidentifier,@NguoiNopId uniqueidentifier,@MaThaoTac uniqueidentifier,@NoiDung nvarchar(max)=NULL
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 BEGIN TRY
  BEGIN TRANSACTION;
  DECLARE @LopId uniqueidentifier,@Lan int,@Id uniqueidentifier;
  SELECT @LopId=LopHocId FROM dbo.BaiTapGiao WITH(UPDLOCK,HOLDLOCK) WHERE Id=@BaiTapGiaoId;
  IF @LopId IS NULL THROW 51032,N'Bài giao không tồn tại.',1;
  IF NOT EXISTS(SELECT 1 FROM dbo.LopHoc c WITH(UPDLOCK,HOLDLOCK)
   WHERE c.Id=@LopId AND c.GiaSuId<>@NguoiNopId AND (c.BenHocId=@NguoiNopId OR EXISTS(
    SELECT 1 FROM dbo.ThanhVienLopHoc m WHERE m.LopHocId=c.Id AND m.TaiKhoanId=@NguoiNopId
    AND m.TrangThaiDuyet='DaDuyet' AND m.RoiLopLuc IS NULL AND m.MucQuyen='ChinhSua')))
   THROW 51160,N'Không có quyền nộp bài trong lớp.',1;
  IF NOT EXISTS(SELECT 1 FROM dbo.LopHoc WHERE Id=@LopId AND TrangThai='DangHoatDong') THROW 51162,N'Lớp không còn hoạt động.',1;
  IF @MaThaoTac IS NULL OR @MaThaoTac='00000000-0000-0000-0000-000000000000' OR LEN(ISNULL(@NoiDung,N''))>10000 THROW 51164,N'Mã thao tác hoặc nội dung bài làm không hợp lệ.',1;
  SELECT @Id=Id FROM dbo.BaiTapNop WHERE NguoiNopId=@NguoiNopId AND MaThaoTac=@MaThaoTac;
  IF @Id IS NOT NULL
  BEGIN
   IF NOT EXISTS(SELECT 1 FROM dbo.BaiTapNop WHERE Id=@Id AND BaiTapGiaoId=@BaiTapGiaoId AND ISNULL(NoiDung,N'')=ISNULL(@NoiDung,N'')) THROW 51033,N'Mã thao tác đã dùng với dữ liệu khác.',1;
   COMMIT; SELECT * FROM dbo.BaiTapNop WHERE Id=@Id; RETURN;
  END;
  IF EXISTS(SELECT 1 FROM dbo.BaiTapNop n JOIN dbo.KetQuaChamBai k ON k.BaiTapNopId=n.Id WHERE n.BaiTapGiaoId=@BaiTapGiaoId)
    THROW 51034,N'Bài đã chấm; không nhận lần nộp mới.',1;
  SELECT @Lan=ISNULL(MAX(LanNop),0)+1 FROM dbo.BaiTapNop WHERE BaiTapGiaoId=@BaiTapGiaoId;
  SET @Id=NEWID();
  INSERT dbo.BaiTapNop(Id,BaiTapGiaoId,NguoiNopId,NoiDung,MaThaoTac,LanNop) VALUES(@Id,@BaiTapGiaoId,@NguoiNopId,@NoiDung,@MaThaoTac,@Lan);
  COMMIT; SELECT * FROM dbo.BaiTapNop WHERE Id=@Id;
 END TRY
 BEGIN CATCH
  IF XACT_STATE()<>0 ROLLBACK; THROW;
 END CATCH;
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_ChamBaiTap
 @BaiTapNopId uniqueidentifier,@NguoiChamId uniqueidentifier,@Diem decimal(18,6)=NULL,
 @NhanXet nvarchar(max)=N'',@RowVersionCu binary(8)=NULL
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 BEGIN TRY
  BEGIN TRANSACTION;
  DECLARE @Giao uniqueidentifier,@LopId uniqueidentifier,@Id uniqueidentifier;
  SELECT @Giao=BaiTapGiaoId FROM dbo.BaiTapNop WHERE Id=@BaiTapNopId;
  SELECT @LopId=LopHocId FROM dbo.BaiTapGiao WITH(UPDLOCK,HOLDLOCK) WHERE Id=@Giao;
  IF @LopId IS NULL THROW 51035,N'Bài nộp không tồn tại.',1;
  IF NOT EXISTS(SELECT 1 FROM dbo.LopHoc WITH(UPDLOCK,HOLDLOCK) WHERE Id=@LopId AND GiaSuId=@NguoiChamId) THROW 51161,N'Chỉ gia sư phụ trách được chấm bài.',1;
  IF NOT EXISTS(SELECT 1 FROM dbo.LopHoc WHERE Id=@LopId AND TrangThai='DangHoatDong') THROW 51162,N'Lớp không còn hoạt động.',1;
  IF @NhanXet IS NULL OR LEN(LTRIM(RTRIM(@NhanXet)))=0 OR LEN(@NhanXet)>2000 THROW 51164,N'Cần nhận xét tối đa 2000 ký tự.',1;
  IF @Diem IS NOT NULL AND (@Diem NOT BETWEEN 0 AND 10 OR @Diem<>ROUND(@Diem,2)) THROW 51036,N'Điểm bài tập từ 0 đến 10.',1;
  IF EXISTS(SELECT 1 FROM dbo.BaiTapNop n JOIN dbo.BaiTapNop c ON c.Id=@BaiTapNopId WHERE n.BaiTapGiaoId=@Giao AND n.LanNop>c.LanNop)
    THROW 51037,N'Chỉ chấm lần nộp mới nhất.',1;
  SELECT @Id=Id FROM dbo.KetQuaChamBai WHERE BaiTapNopId=@BaiTapNopId;
  IF @Id IS NULL
  BEGIN
   IF @RowVersionCu IS NOT NULL THROW 51038,N'Kết quả không còn tồn tại.',1;
   SET @Id=NEWID(); INSERT dbo.KetQuaChamBai(Id,BaiTapNopId,NguoiChamId,Diem,NhanXet) VALUES(@Id,@BaiTapNopId,@NguoiChamId,@Diem,@NhanXet);
  END
  ELSE
  BEGIN
   UPDATE dbo.KetQuaChamBai SET NguoiChamId=@NguoiChamId,Diem=@Diem,NhanXet=@NhanXet,ChamLuc=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00') WHERE Id=@Id AND RowVersion=@RowVersionCu;
   IF @@ROWCOUNT<>1 THROW 51039,N'Kết quả đã thay đổi; tải lại trước khi sửa.',1;
  END;
  COMMIT; SELECT * FROM dbo.KetQuaChamBai WHERE Id=@Id;
 END TRY
 BEGIN CATCH
  IF XACT_STATE()<>0 ROLLBACK; THROW;
 END CATCH;
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_GuiYeuCauKetNoi
 @LienHeId uniqueidentifier,@BenHocId uniqueidentifier,@LoiNhan nvarchar(256),@NhuCauId uniqueidentifier=NULL
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRAN;
 DECLARE @GiaSuId uniqueidentifier,@Id uniqueidentifier=NEWID(),@Now datetimeoffset(0)=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
 SELECT @GiaSuId=GiaSuId FROM dbo.YeuCauLienHe WITH(UPDLOCK,HOLDLOCK) WHERE Id=@LienHeId AND BenHocId=@BenHocId AND TrangThai='ChapNhan';
 SET @Now=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
 IF @GiaSuId IS NULL OR @LoiNhan IS NULL OR LEN(LTRIM(RTRIM(@LoiNhan)))=0 THROW 51130,N'Liên hệ chưa được chấp nhận hoặc lời nhắn trống.',1;
 IF @NhuCauId IS NOT NULL AND NOT EXISTS(SELECT 1 FROM dbo.NhuCauHoc WHERE Id=@NhuCauId AND ChuSoHuuId=@BenHocId AND LoaiNhuCau='TimGiaSu' AND TrangThai='DangMo') THROW 51131,N'Nhu cầu học không hợp lệ.',1;
 IF EXISTS(SELECT 1 FROM dbo.YeuCauKetNoiLopHoc WHERE LienHeId=@LienHeId AND TrangThai IN ('ChoGiaSu','ChoBenHoc') AND HetHanLuc>@Now) THROW 51132,N'Đang có yêu cầu kết nối chờ phản hồi.',1;
 INSERT dbo.YeuCauKetNoiLopHoc(Id,GiaSuId,BenHocId,NguoiGuiId,NhuCauId,LoiNhan,TrangThai,GuiLuc,HetHanLuc,LienHeId)
 VALUES(@Id,@GiaSuId,@BenHocId,@BenHocId,@NhuCauId,@LoiNhan,'ChoGiaSu',@Now,DATEADD(hour,72,@Now),@LienHeId);
 COMMIT;SELECT * FROM dbo.YeuCauKetNoiLopHoc WHERE Id=@Id;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK;THROW;END CATCH;
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_GuiDeXuatLop
 @LienHeId uniqueidentifier,@GiaSuId uniqueidentifier,@TenLop nvarchar(256),@MonHocId int,@MucTieu nvarchar(256),
 @SoBuoiTuan int,@ThoiLuongPhut int,@BatDauHocLuc datetimeoffset(0),@HinhThucHoc varchar(32),
 @HocPhi decimal(18,2),@DonViHocPhi varchar(16),@KhungGioJson nvarchar(max),
 @DiaDiem nvarchar(256)=NULL,@NhuCauId uniqueidentifier=NULL,@YeuCauId uniqueidentifier=NULL,@RowVersionCu binary(8)=NULL
AS
BEGIN
 SET NOCOUNT ON;SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRAN;
 DECLARE @BenHocId uniqueidentifier,@Now datetimeoffset(0)=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
 SELECT @BenHocId=BenHocId FROM dbo.YeuCauLienHe WITH(UPDLOCK,HOLDLOCK) WHERE Id=@LienHeId AND GiaSuId=@GiaSuId AND TrangThai='ChapNhan';
 SET @Now=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
 IF @BenHocId IS NULL THROW 51133,N'Chỉ gia sư của liên hệ đã chấp nhận được đề xuất lớp.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.HoSoGiaSu h JOIN dbo.HoSoGiaSuMonDay m ON m.HoSoGiaSuId=h.Id WHERE h.GiaSuId=@GiaSuId AND m.MonHocId=@MonHocId) THROW 51134,N'Môn học chưa đăng ký trong hồ sơ gia sư.',1;
 IF ISJSON(@KhungGioJson)<>1 THROW 51135,N'Lịch đề xuất phải là danh sách khung giờ hợp lệ.',1;
 DECLARE @Slots TABLE(Thu tinyint NOT NULL,BatDau time(0) NOT NULL,KetThuc time(0) NOT NULL);
 INSERT @Slots SELECT ThuTrongTuan,GioBatDau,GioKetThuc FROM OPENJSON(@KhungGioJson) WITH(ThuTrongTuan tinyint,GioBatDau time(0),GioKetThuc time(0));
 IF NOT EXISTS(SELECT 1 FROM @Slots) OR EXISTS(SELECT 1 FROM @Slots WHERE Thu>6 OR BatDau>=KetThuc OR DATEDIFF(second,BatDau,KetThuc)<>@ThoiLuongPhut*60) OR (SELECT COUNT(*) FROM @Slots)<>@SoBuoiTuan THROW 51136,N'Số khung giờ, thời lượng hoặc thứ chưa hợp lệ.',1;
 IF @HocPhi IS NULL OR @HocPhi<0 OR @DonViHocPhi IS NULL OR @DonViHocPhi NOT IN ('VND/Gio','VND/Buoi') OR @SoBuoiTuan NOT BETWEEN 1 AND 7 OR @ThoiLuongPhut NOT BETWEEN 1 AND 480 OR @TenLop IS NULL OR LEN(LTRIM(RTRIM(@TenLop)))=0 THROW 51137,N'Điều kiện lớp hoặc học phí chưa hợp lệ.',1;
 IF @YeuCauId IS NULL
 BEGIN
  IF EXISTS(SELECT 1 FROM dbo.YeuCauKetNoiLopHoc WHERE LienHeId=@LienHeId AND TrangThai IN ('ChoGiaSu','ChoBenHoc') AND HetHanLuc>@Now) THROW 51138,N'Đang có yêu cầu chờ; phản hồi trên yêu cầu đó.',1;
  SET @YeuCauId=NEWID();
  INSERT dbo.YeuCauKetNoiLopHoc(Id,GiaSuId,BenHocId,NguoiGuiId,NhuCauId,TrangThai,GuiLuc,HetHanLuc,TenLopDuKien,MonHocId,MucTieu,SoBuoiTuan,ThoiLuongPhut,BatDauHocLuc,HinhThucHoc,DiaDiem,HocPhi,DonViHocPhi,LienHeId,NguoiDeXuatId,DeXuatLuc)
  VALUES(@YeuCauId,@GiaSuId,@BenHocId,@GiaSuId,@NhuCauId,'ChoBenHoc',@Now,DATEADD(hour,72,@Now),@TenLop,@MonHocId,@MucTieu,@SoBuoiTuan,@ThoiLuongPhut,@BatDauHocLuc,@HinhThucHoc,@DiaDiem,@HocPhi,@DonViHocPhi,@LienHeId,@GiaSuId,@Now);
 END
 ELSE
 BEGIN
  DECLARE @LockedId uniqueidentifier;
  SELECT @LockedId=Id FROM dbo.YeuCauKetNoiLopHoc WITH(UPDLOCK,HOLDLOCK) WHERE Id=@YeuCauId;
  SET @Now=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
  UPDATE dbo.YeuCauKetNoiLopHoc SET TrangThai='ChoBenHoc',TenLopDuKien=@TenLop,MonHocId=@MonHocId,MucTieu=@MucTieu,SoBuoiTuan=@SoBuoiTuan,ThoiLuongPhut=@ThoiLuongPhut,BatDauHocLuc=@BatDauHocLuc,HinhThucHoc=@HinhThucHoc,DiaDiem=@DiaDiem,HocPhi=@HocPhi,DonViHocPhi=@DonViHocPhi,NguoiDeXuatId=@GiaSuId,DeXuatLuc=@Now,HetHanLuc=DATEADD(hour,72,@Now)
  WHERE Id=@YeuCauId AND LienHeId=@LienHeId AND GiaSuId=@GiaSuId AND TrangThai IN ('ChoGiaSu','ChoBenHoc') AND HetHanLuc>@Now AND RowVersion=@RowVersionCu;
  IF @@ROWCOUNT<>1 THROW 51139,N'Yêu cầu đã đổi phiên bản, hết hạn hoặc không thuộc gia sư.',1;
 END;
 DELETE dbo.KhungGioDeXuat WHERE YeuCauKetNoiId=@YeuCauId;
 INSERT dbo.KhungGioDeXuat(YeuCauKetNoiId,ThuTrongTuan,GioBatDau,GioKetThuc) SELECT @YeuCauId,Thu,BatDau,KetThuc FROM @Slots;
 COMMIT;SELECT * FROM dbo.YeuCauKetNoiLopHoc WHERE Id=@YeuCauId;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK;THROW;END CATCH;
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_ThemLichHocHangLoat
 @LopHocId uniqueidentifier,@GiaSuId uniqueidentifier,@DanhSachBuoiJson nvarchar(max)
AS
BEGIN
 SET NOCOUNT ON;SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRAN;
 DECLARE @BenHocId uniqueidentifier,@Lock uniqueidentifier;
 SELECT @BenHocId=BenHocId FROM dbo.LopHoc WHERE Id=@LopHocId AND GiaSuId=@GiaSuId;
 IF @BenHocId IS NULL THROW 51140,N'Chỉ gia sư phụ trách được thêm lịch.',1;
 DECLARE @First uniqueidentifier=CASE WHEN @GiaSuId<@BenHocId THEN @GiaSuId ELSE @BenHocId END,@Second uniqueidentifier=CASE WHEN @GiaSuId<@BenHocId THEN @BenHocId ELSE @GiaSuId END;
 SELECT @Lock=Id FROM dbo.NguoiThamGia WITH(UPDLOCK,HOLDLOCK) WHERE Id=@First;
 SELECT @Lock=Id FROM dbo.NguoiThamGia WITH(UPDLOCK,HOLDLOCK) WHERE Id=@Second;
 IF NOT EXISTS(SELECT 1 FROM dbo.LopHoc WITH(UPDLOCK,HOLDLOCK) WHERE Id=@LopHocId AND GiaSuId=@GiaSuId AND TrangThai='DangHoatDong') THROW 51141,N'Lớp không còn hoạt động.',1;
 IF ISJSON(@DanhSachBuoiJson)<>1 THROW 51142,N'Danh sách buổi học không hợp lệ.',1;
 DECLARE @Rows TABLE(Stt int IDENTITY PRIMARY KEY,TieuDe nvarchar(256) NOT NULL,BatDau datetimeoffset(0) NOT NULL,KetThuc datetimeoffset(0) NOT NULL);
 INSERT @Rows(TieuDe,BatDau,KetThuc) SELECT TieuDe,BatDauLuc,KetThucLuc FROM OPENJSON(@DanhSachBuoiJson) WITH(TieuDe nvarchar(256),BatDauLuc datetimeoffset(0),KetThucLuc datetimeoffset(0));
 IF (SELECT COUNT(*) FROM @Rows) NOT BETWEEN 1 AND 100 OR EXISTS(SELECT 1 FROM @Rows WHERE BatDau>=KetThuc OR BatDau<=SYSDATETIMEOFFSET() OR LEN(LTRIM(RTRIM(TieuDe)))=0) THROW 51143,N'Ngày giờ đã qua hoặc khoảng giờ không hợp lệ.',1;
 IF EXISTS(SELECT 1 FROM @Rows a JOIN @Rows b ON a.Stt<b.Stt AND a.BatDau<b.KetThuc AND b.BatDau<a.KetThuc) THROW 51144,N'Danh sách chọn có các buổi trùng giờ.',1;
 IF EXISTS(SELECT 1 FROM @Rows r JOIN dbo.LichHoc l ON l.BatDauLuc<r.KetThuc AND r.BatDau<l.KetThucLuc JOIN dbo.LopHoc c ON c.Id=l.LopHocId WHERE l.TrangThai='DaLenLich' AND c.TrangThai='DangHoatDong' AND (c.Id=@LopHocId OR c.GiaSuId=@GiaSuId OR c.BenHocId=@BenHocId)) THROW 51145,N'Lịch trùng lớp hiện tại hoặc lịch của gia sư/bên học.',1;
 INSERT dbo.LichHoc(LopHocId,TieuDe,BatDauLuc,KetThucLuc,LaBuoiBu,TrangThai) SELECT @LopHocId,TieuDe,BatDau,KetThuc,0,'DaLenLich' FROM @Rows;
 COMMIT;SELECT COUNT(*) AS SoBuoiDaTao FROM @Rows;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK;THROW;END CATCH;
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_GhiNhanBuoiHoc
 @LichHocId uniqueidentifier,@GiaSuId uniqueidentifier,@KetQuaBuoiHoc varchar(32),@NhanXet nvarchar(max),
 @TrangThaiGiaSu varchar(32),@TrangThaiBenHoc varchar(32),@NoiDung nvarchar(max)=NULL,@RowVersionCu binary(8)=NULL
AS
BEGIN
 SET NOCOUNT ON;SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRAN;
 DECLARE @LopId uniqueidentifier,@Id uniqueidentifier,@Now datetimeoffset(0)=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00'),@Title nvarchar(256);
 SELECT @LopId=LopHocId FROM dbo.LichHoc WHERE Id=@LichHocId;
 IF NOT EXISTS(SELECT 1 FROM dbo.LopHoc WITH(UPDLOCK,HOLDLOCK) WHERE Id=@LopId AND GiaSuId=@GiaSuId) THROW 51146,N'Chỉ gia sư phụ trách được ghi nhận.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.LopHoc WHERE Id=@LopId AND TrangThai='DangHoatDong') THROW 51162,N'Lớp không còn hoạt động.',1;
 SET @Now=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
 SELECT @Title=TieuDe FROM dbo.LichHoc WITH(UPDLOCK,HOLDLOCK) WHERE Id=@LichHocId AND TrangThai='DaLenLich' AND KetThucLuc<=@Now;
 IF @Title IS NULL THROW 51147,N'Buổi đã hủy hoặc chưa qua giờ kết thúc.',1;
 IF @NhanXet IS NULL OR LEN(LTRIM(RTRIM(@NhanXet)))=0 OR LEN(@NhanXet)>2000 OR LEN(ISNULL(@NoiDung,N''))>10000 THROW 51148,N'Cần nhận xét hoặc lý do không diễn ra.',1;
 IF @KetQuaBuoiHoc NOT IN('DaDienRa','KhongDienRa') OR @TrangThaiGiaSu NOT IN('CoMat','VangCoBaoTruoc','VangKhongBaoTruoc') OR @TrangThaiBenHoc NOT IN('CoMat','VangCoBaoTruoc','VangKhongBaoTruoc')
 OR (@KetQuaBuoiHoc='DaDienRa' AND LEN(LTRIM(RTRIM(ISNULL(@NoiDung,N''))))=0)
 OR (@KetQuaBuoiHoc='KhongDienRa' AND @TrangThaiGiaSu='CoMat' AND @TrangThaiBenHoc='CoMat') THROW 51164,N'Kết quả, nội dung hoặc trạng thái tham dự không hợp lệ.',1;
 SELECT @Id=Id FROM dbo.BuoiHoc WITH(UPDLOCK,HOLDLOCK) WHERE LichHocId=@LichHocId;
 IF @Id IS NULL
 BEGIN
  IF @RowVersionCu IS NOT NULL THROW 51149,N'Ghi nhận không còn tồn tại.',1;
  SET @Id=NEWID();INSERT dbo.BuoiHoc(Id,LichHocId,TieuDe,NoiDungGiangDay,NhanXet,TrangThaiThamDu,NguoiGhiNhanId,TrangThaiThamDuGiaSu,TrangThaiThamDuBenHoc,KetQuaBuoiHoc,CapNhatLuc)
  VALUES(@Id,@LichHocId,@Title,@NoiDung,@NhanXet,@TrangThaiBenHoc,@GiaSuId,@TrangThaiGiaSu,@TrangThaiBenHoc,@KetQuaBuoiHoc,@Now);
 END
 ELSE
 BEGIN
  UPDATE dbo.BuoiHoc SET NoiDungGiangDay=@NoiDung,NhanXet=@NhanXet,TrangThaiThamDu=@TrangThaiBenHoc,TrangThaiThamDuGiaSu=@TrangThaiGiaSu,TrangThaiThamDuBenHoc=@TrangThaiBenHoc,KetQuaBuoiHoc=@KetQuaBuoiHoc,CapNhatLuc=@Now,PhienBan=PhienBan+1 WHERE Id=@Id AND RowVersion=@RowVersionCu;
  IF @@ROWCOUNT<>1 THROW 51150,N'Ghi nhận đã thay đổi, hãy tải lại trước khi sửa.',1;
 END;
 COMMIT;SELECT * FROM dbo.BuoiHoc WHERE Id=@Id;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK;THROW;END CATCH;
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_ChapNhanDeXuatTaoLop
 @YeuCauId uniqueidentifier,@BenHocId uniqueidentifier,@RowVersionCu binary(8)
AS
BEGIN
 SET NOCOUNT ON;SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRAN;
 DECLARE @GiaSuId uniqueidentifier,@LienHeId uniqueidentifier,@Lock uniqueidentifier,@TrangThai varchar(32),@NhuCauId uniqueidentifier,@LopId uniqueidentifier,@Now datetimeoffset(0)=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
 SELECT @GiaSuId=GiaSuId,@LienHeId=LienHeId FROM dbo.YeuCauKetNoiLopHoc WHERE Id=@YeuCauId AND BenHocId=@BenHocId;
 IF @GiaSuId IS NULL THROW 51151,N'Yêu cầu không thuộc bên học.',1;
 DECLARE @First uniqueidentifier=CASE WHEN @GiaSuId<@BenHocId THEN @GiaSuId ELSE @BenHocId END,@Second uniqueidentifier=CASE WHEN @GiaSuId<@BenHocId THEN @BenHocId ELSE @GiaSuId END;
 SELECT @Lock=Id FROM dbo.NguoiThamGia WITH(UPDLOCK,HOLDLOCK) WHERE Id=@First;
 SELECT @Lock=Id FROM dbo.NguoiThamGia WITH(UPDLOCK,HOLDLOCK) WHERE Id=@Second;
 SELECT @Lock=Id FROM dbo.YeuCauLienHe WITH(UPDLOCK,HOLDLOCK) WHERE Id=@LienHeId AND TrangThai='ChapNhan';
 SELECT @TrangThai=TrangThai,@NhuCauId=NhuCauId FROM dbo.YeuCauKetNoiLopHoc WITH(UPDLOCK,HOLDLOCK) WHERE Id=@YeuCauId;
 SET @Now=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
 IF @TrangThai='DaChapNhan'
 BEGIN
  SELECT @LopId=Id FROM dbo.LopHoc WHERE YeuCauKetNoiId=@YeuCauId;
  COMMIT;SELECT * FROM dbo.LopHoc WHERE Id=@LopId;RETURN;
 END;
 IF NOT EXISTS(SELECT 1 FROM dbo.YeuCauKetNoiLopHoc WHERE Id=@YeuCauId AND TrangThai='ChoBenHoc' AND NguoiDeXuatId=@GiaSuId AND RowVersion=@RowVersionCu AND HetHanLuc>@Now) THROW 51152,N'Đề xuất không còn hiệu lực hoặc đã đổi phiên bản.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.KhungGioDeXuat WHERE YeuCauKetNoiId=@YeuCauId) THROW 51153,N'Đề xuất chưa có lịch dự kiến.',1;
 DECLARE @Ten nvarchar(256),@Tuoi int,@TenTaiKhoan nvarchar(256);
 SELECT @TenTaiKhoan=HoTen FROM dbo.NguoiThamGia WHERE Id=@BenHocId;
 SELECT @Ten=TenNguoiHoc,@Tuoi=TuoiNguoiHoc FROM dbo.NhuCauHoc WITH(UPDLOCK,HOLDLOCK) WHERE Id=@NhuCauId AND ChuSoHuuId=@BenHocId;
 IF EXISTS(SELECT 1 FROM dbo.NguoiThamGia WHERE Id=@BenHocId AND LoaiNguoi='PhuHuynh')
 BEGIN
  IF @Ten IS NULL OR LEN(LTRIM(RTRIM(@Ten)))=0 OR @Tuoi IS NULL THROW 51154,N'Phụ huynh cần nhu cầu có tên và tuổi người học trước khi tạo lớp.',1;
 END
 ELSE SET @Ten=@TenTaiKhoan;
 SET @LopId=NEWID();
 INSERT dbo.LopHoc(Id,YeuCauKetNoiId,GiaSuId,BenHocId,TenLop,MonHocId,MucTieu,SoBuoiTuan,ThoiLuongPhut,HinhThucHoc,DiaDiem,HocPhi,TrangThai,DonViHocPhi,TenNguoiHoc,TuoiNguoiHoc)
 SELECT @LopId,Id,GiaSuId,BenHocId,TenLopDuKien,MonHocId,MucTieu,SoBuoiTuan,ThoiLuongPhut,HinhThucHoc,DiaDiem,HocPhi,'DangHoatDong',DonViHocPhi,@Ten,@Tuoi FROM dbo.YeuCauKetNoiLopHoc WHERE Id=@YeuCauId;
 INSERT dbo.ThanhVienLopHoc(LopHocId,TaiKhoanId,NguoiDeNghiId,TrangThaiDuyet,MucQuyen,DeNghiLuc,DuyetLuc) VALUES(@LopId,@GiaSuId,@GiaSuId,'DaDuyet','ChinhSua',@Now,@Now),(@LopId,@BenHocId,@GiaSuId,'DaDuyet','ChinhSua',@Now,@Now);
 INSERT dbo.CuocHoiThoai(LoaiHoiThoai,GiaSuId,BenHocId,LopHocId,LienHeId) VALUES('TheoLop',@GiaSuId,@BenHocId,@LopId,@LienHeId);
 DECLARE @Start datetimeoffset(0),@StartDate date,@Offset int,@Json nvarchar(max);
 SELECT @Start=BatDauHocLuc FROM dbo.YeuCauKetNoiLopHoc WHERE Id=@YeuCauId;
 SET @StartDate=CONVERT(date,@Start);SET @Offset=DATEPART(TZOFFSET,@Start);
 SELECT @Json=(SELECT c.TenLop AS TieuDe,
 TODATETIMEOFFSET(DATEADD(second,DATEDIFF(second,CONVERT(time(0),'00:00'),s.GioBatDau),DATEADD(day,(s.ThuTrongTuan-((DATEDIFF(day,'19000107',@StartDate)%7+7)%7)+7)%7,CONVERT(datetime2(0),@StartDate))),@Offset) AS BatDauLuc,
 TODATETIMEOFFSET(DATEADD(second,DATEDIFF(second,CONVERT(time(0),'00:00'),s.GioKetThuc),DATEADD(day,(s.ThuTrongTuan-((DATEDIFF(day,'19000107',@StartDate)%7+7)%7)+7)%7,CONVERT(datetime2(0),@StartDate))),@Offset) AS KetThucLuc
 FROM dbo.KhungGioDeXuat s CROSS JOIN dbo.LopHoc c WHERE s.YeuCauKetNoiId=@YeuCauId AND c.Id=@LopId FOR JSON PATH);
 EXEC dbo.usp_ThemLichHocHangLoat @LopHocId=@LopId,@GiaSuId=@GiaSuId,@DanhSachBuoiJson=@Json;
 UPDATE dbo.YeuCauKetNoiLopHoc SET TrangThai='DaChapNhan' WHERE Id=@YeuCauId;
 COMMIT;SELECT * FROM dbo.LopHoc WHERE Id=@LopId;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK;THROW;END CATCH;
END;
GO
UPDATE m SET MucQuyen='ChinhSua' FROM dbo.ThanhVienLopHoc m JOIN dbo.LopHoc c ON c.Id=m.LopHocId AND c.BenHocId=m.TaiKhoanId WHERE m.TrangThaiDuyet='DaDuyet' AND m.RoiLopLuc IS NULL AND m.MucQuyen='Xem';
INSERT dbo.ThanhVienLopHoc(LopHocId,TaiKhoanId,NguoiDeNghiId,TrangThaiDuyet,MucQuyen,DuyetLuc) SELECT c.Id,p.Id,c.GiaSuId,'DaDuyet','ChinhSua',SYSDATETIMEOFFSET() FROM dbo.LopHoc c CROSS APPLY(VALUES(c.GiaSuId),(c.BenHocId)) p(Id) WHERE NOT EXISTS(SELECT 1 FROM dbo.ThanhVienLopHoc m WHERE m.LopHocId=c.Id AND m.TaiKhoanId=p.Id AND m.RoiLopLuc IS NULL AND m.TrangThaiDuyet<>'TuChoi');


GO
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET XACT_ABORT ON;
BEGIN TRAN;
INSERT dbo.CuocHoiThoai(LoaiHoiThoai,GiaSuId,BenHocId,LienHeId)
SELECT 'TruocKetNoi',h.GiaSuId,h.BenHocId,h.Id FROM dbo.YeuCauLienHe h WHERE h.TrangThai='ChapNhan' AND NOT EXISTS(SELECT 1 FROM dbo.CuocHoiThoai c WHERE c.LienHeId=h.Id AND c.LoaiHoiThoai='TruocKetNoi');
COMMIT;
GO

INSERT dbo.CuocHoiThoai(LoaiHoiThoai,GiaSuId,BenHocId,LopHocId,LienHeId,HoiThoaiTruocKetNoiId)
SELECT 'TheoLop',c.GiaSuId,c.BenHocId,c.Id,r.LienHeId,p.Id
FROM dbo.LopHoc c JOIN dbo.YeuCauKetNoiLopHoc r ON r.Id=c.YeuCauKetNoiId
LEFT JOIN dbo.CuocHoiThoai p ON p.LienHeId=r.LienHeId AND p.LoaiHoiThoai='TruocKetNoi'
WHERE NOT EXISTS(SELECT 1 FROM dbo.CuocHoiThoai x WHERE x.LopHocId=c.Id AND x.LoaiHoiThoai='TheoLop');
GO
/* Hồ sơ gia sư và điều kiện công khai. */
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
IF COL_LENGTH('dbo.HoSoGiaSu','DangHienThi') IS NULL
BEGIN
 ALTER TABLE dbo.HoSoGiaSu ADD DangHienThi bit NOT NULL CONSTRAINT DF_HoSo_HienThi DEFAULT(0),
 DayTrucTuyen bit NOT NULL CONSTRAINT DF_HoSo_Online DEFAULT(0),DayTrucTiep bit NOT NULL CONSTRAINT DF_HoSo_Offline DEFAULT(0),
 GuiDuyetLuc datetimeoffset(0) NULL,DuyetLuc datetimeoffset(0) NULL,NguoiDuyetId uniqueidentifier NULL;
END;
IF COL_LENGTH('dbo.HoSoGiaSuMonDay','HocPhiDeXuat') IS NULL
 ALTER TABLE dbo.HoSoGiaSuMonDay ADD HocPhiDeXuat decimal(18,2) NULL,DonViHocPhi varchar(16) NULL;
GO
SET XACT_ABORT ON;
BEGIN TRAN;
IF EXISTS(SELECT 1 FROM sys.check_constraints WHERE name='CK_ThongBao_1') ALTER TABLE dbo.ThongBao DROP CONSTRAINT CK_ThongBao_1;
IF NOT EXISTS(SELECT 1 FROM sys.check_constraints WHERE name='CK_ThongBao_Profile') ALTER TABLE dbo.ThongBao WITH CHECK ADD CONSTRAINT CK_ThongBao_Profile CHECK(LoaiThongBao IN('KetNoi','LichHoc','BaiTap','ThanhVien','NhacViec','QuanTri','HoSo','LoiMoiLop'));
IF EXISTS(SELECT 1 FROM sys.check_constraints WHERE name='CK_HoSoGiaSu_1') ALTER TABLE dbo.HoSoGiaSu DROP CONSTRAINT CK_HoSoGiaSu_1;
IF NOT EXISTS(SELECT 1 FROM sys.check_constraints WHERE name='CK_HoSo_Workflow')
 ALTER TABLE dbo.HoSoGiaSu WITH CHECK ADD CONSTRAINT CK_HoSo_Workflow CHECK(TrangThaiDuyet IN ('BanNhap','ChoDuyet','DaDuyet','CanChinhSua','TuChoi'));
IF NOT EXISTS(SELECT 1 FROM sys.extended_properties WHERE major_id=OBJECT_ID('dbo.HoSoGiaSu') AND name='ProfileWorkflowV1')
BEGIN
 ;WITH Prices AS(
 SELECT h.Id,d.MonHocId,MIN(n.HocPhiDuKien) Fee,MIN(n.DonViHocPhi) Unit,
 COUNT(DISTINCT CONCAT(COALESCE(CONVERT(varchar(40),n.HocPhiDuKien),'NULL'),'|',COALESCE(n.DonViHocPhi,'NULL'))) Variants
 FROM dbo.HoSoGiaSu h JOIN dbo.HoSoGiaSuMonDay d ON d.HoSoGiaSuId=h.Id
 JOIN dbo.NhuCauHoc n ON n.ChuSoHuuId=h.GiaSuId AND n.MonHocId=d.MonHocId AND n.LoaiNhuCau='NhanLop'
 GROUP BY h.Id,d.MonHocId)
 UPDATE d SET HocPhiDeXuat=p.Fee,DonViHocPhi=p.Unit FROM dbo.HoSoGiaSuMonDay d JOIN Prices p ON p.Id=d.HoSoGiaSuId AND p.MonHocId=d.MonHocId
 WHERE p.Variants=1 AND p.Fee IS NOT NULL AND p.Unit IN('VND/Gio','VND/Buoi') AND d.HocPhiDeXuat IS NULL;
 UPDATE h SET DayTrucTuyen=CASE WHEN EXISTS(SELECT 1 FROM dbo.NhuCauHoc n WHERE n.ChuSoHuuId=h.GiaSuId AND n.LoaiNhuCau='NhanLop' AND n.HinhThucHoc='TrucTuyen') THEN 1 ELSE 0 END,
 DayTrucTiep=CASE WHEN EXISTS(SELECT 1 FROM dbo.NhuCauHoc n WHERE n.ChuSoHuuId=h.GiaSuId AND n.LoaiNhuCau='NhanLop' AND n.HinhThucHoc='TrucTiep') THEN 1 ELSE 0 END,
 DangHienThi=0,TrangThaiDuyet='BanNhap' FROM dbo.HoSoGiaSu h;
 EXEC sys.sp_addextendedproperty @name='ProfileWorkflowV1',@value=N'2026-10-27; legacy preserved; conflicting fees NULL',@level0type='SCHEMA',@level0name='dbo',@level1type='TABLE',@level1name='HoSoGiaSu';
END;
IF NOT EXISTS(SELECT 1 FROM sys.check_constraints WHERE name='CK_MonDay_Fee')
 ALTER TABLE dbo.HoSoGiaSuMonDay WITH CHECK ADD CONSTRAINT CK_MonDay_Fee CHECK((HocPhiDeXuat IS NULL AND DonViHocPhi IS NULL) OR (HocPhiDeXuat IS NOT NULL AND HocPhiDeXuat>=0 AND DonViHocPhi IS NOT NULL AND DonViHocPhi IN('VND/Gio','VND/Buoi')));
IF NOT EXISTS(SELECT 1 FROM sys.check_constraints WHERE name='CK_HoSo_Visibility')
 ALTER TABLE dbo.HoSoGiaSu WITH CHECK ADD CONSTRAINT CK_HoSo_Visibility CHECK(DangHienThi=0 OR (TrangThaiDuyet='DaDuyet' AND (DayTrucTuyen=1 OR DayTrucTiep=1)));
IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name='FK_HoSo_Reviewer') ALTER TABLE dbo.HoSoGiaSu ADD CONSTRAINT FK_HoSo_Reviewer FOREIGN KEY(NguoiDuyetId) REFERENCES dbo.AspNetUsers(Id);
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name='IX_HoSo_Public' AND object_id=OBJECT_ID('dbo.HoSoGiaSu')) CREATE INDEX IX_HoSo_Public ON dbo.HoSoGiaSu(TrangThaiDuyet,DangHienThi) INCLUDE(GiaSuId,DayTrucTuyen,DayTrucTiep);
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name='IX_MonDay_Search' AND object_id=OBJECT_ID('dbo.HoSoGiaSuMonDay')) CREATE INDEX IX_MonDay_Search ON dbo.HoSoGiaSuMonDay(MonHocId,DonViHocPhi,HocPhiDeXuat) INCLUDE(HoSoGiaSuId,PhamViDay);
COMMIT;
GO
/* Bỏ ràng buộc cũ buộc giữ môn chỉ vì có nhu cầu nhận dạy cũ. Lịch sử vẫn giữ nguyên. */
DROP TRIGGER IF EXISTS dbo.tr_MonDay_GiuNhuCauMo;
GO
CREATE OR ALTER TRIGGER dbo.tr_LienHe_HoSoCongKhai ON dbo.YeuCauLienHe AFTER INSERT AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i WHERE NOT EXISTS(SELECT 1 FROM dbo.HoSoGiaSu h WITH(UPDLOCK,HOLDLOCK) WHERE h.GiaSuId=i.GiaSuId AND h.DangHienThi=1 AND h.TrangThaiDuyet='DaDuyet'))
 THROW 51201,N'Hồ sơ gia sư đang ẩn hoặc chưa được duyệt. Không thể gửi liên hệ mới.',1;
END;
GO
CREATE OR ALTER VIEW dbo.vw_GiaSuCongKhai AS
SELECT h.Id,h.GiaSuId,n.HoTen,h.TrinhDo,h.ChuyenMon,h.KinhNghiem,h.MoTa,h.KhuVuc,h.RowVersion
FROM dbo.HoSoGiaSu h JOIN dbo.GiaSu g ON g.TaiKhoanId=h.GiaSuId JOIN dbo.NguoiThamGia n ON n.Id=g.TaiKhoanId
WHERE h.TrangThaiDuyet='DaDuyet' AND h.DangHienThi=1 AND n.LoaiNguoi='GiaSu'
AND(h.DayTrucTuyen=1 OR h.DayTrucTiep=1)
AND EXISTS(SELECT 1 FROM dbo.HoSoGiaSuMonDay d WHERE d.HoSoGiaSuId=h.Id)
AND NOT EXISTS(SELECT 1 FROM dbo.HoSoGiaSuMonDay d JOIN dbo.MonHoc m ON m.Id=d.MonHocId WHERE d.HoSoGiaSuId=h.Id AND(d.HocPhiDeXuat IS NULL OR d.DonViHocPhi IS NULL OR m.DangSuDung=0));
GO
SELECT h.GiaSuId,d.MonHocId,m.TenMon,d.HocPhiDeXuat,d.DonViHocPhi FROM dbo.HoSoGiaSu h JOIN dbo.HoSoGiaSuMonDay d ON d.HoSoGiaSuId=h.Id JOIN dbo.MonHoc m ON m.Id=d.MonHocId WHERE d.HocPhiDeXuat IS NULL;
GO
CREATE OR ALTER VIEW dbo.vw_NhuCauCongKhai AS
SELECT Id,ChuSoHuuId,LoaiNhuCau,MonHocId,KhoiLop,HocLuc,MucTieu,SoBuoiTuan,HinhThucHoc,KhuVuc,HocPhiDuKien,DonViHocPhi,RowVersion
FROM dbo.NhuCauHoc WHERE TrangThai='DangMo' AND LoaiNhuCau='TimGiaSu';
GO
/* Giữ chữ ký để phát hiện caller cũ; lịch rảnh gia sư không còn là bộ lọc. MVC dùng LINQ. */
CREATE OR ALTER PROCEDURE dbo.usp_TimKiemGiaSu
 @TuKhoa nvarchar(256)=NULL,@MonHocId int=NULL,@KhuVuc nvarchar(256)=NULL,@HocPhiToiDa decimal(18,2)=NULL,@DonViHocPhi varchar(16)=NULL,
 @KhoiLop nvarchar(256)=NULL,@HinhThucHoc varchar(32)=NULL,@ThuTrongTuan tinyint=NULL,@GioBatDau time(0)=NULL,@GioKetThuc time(0)=NULL,
 @SapXep varchar(16)='MoiNhat',@Trang int=1,@KichThuocTrang int=20
AS
BEGIN
 SET NOCOUNT ON;
 IF @Trang<1 OR @KichThuocTrang NOT BETWEEN 1 AND 100 THROW 51100,N'Phân trang không hợp lệ.',1;
 IF @SapXep NOT IN('MoiNhat','Ten','HocPhiTang','HocPhiGiam') THROW 51101,N'Sắp xếp không hợp lệ.',1;
 IF @ThuTrongTuan IS NOT NULL OR @GioBatDau IS NOT NULL OR @GioKetThuc IS NOT NULL THROW 51202,N'Hồ sơ gia sư không dùng bộ lọc lịch rảnh.',1;
 IF (@HocPhiToiDa IS NOT NULL OR @SapXep IN('HocPhiTang','HocPhiGiam')) AND ISNULL(@DonViHocPhi,'') NOT IN('VND/Gio','VND/Buoi') THROW 51102,N'Chọn đúng đơn vị học phí.',1;
 ;WITH Results AS(
 SELECT h.Id,h.GiaSuId,u.HoTen,h.TrinhDo,h.ChuyenMon,h.KinhNghiem,h.MoTa,h.KhuVuc,h.DayTrucTuyen,h.DayTrucTiep,h.DuyetLuc,p.Fee
 FROM dbo.HoSoGiaSu h JOIN dbo.NguoiThamGia u ON u.Id=h.GiaSuId AND u.LoaiNguoi='GiaSu'
 CROSS APPLY(SELECT MIN(d.HocPhiDeXuat) Fee,COUNT(*) Matches FROM dbo.HoSoGiaSuMonDay d JOIN dbo.MonHoc m ON m.Id=d.MonHocId AND m.DangSuDung=1
 WHERE d.HoSoGiaSuId=h.Id AND(@MonHocId IS NULL OR d.MonHocId=@MonHocId) AND(@KhoiLop IS NULL OR d.PhamViDay COLLATE Vietnamese_100_CI_AS LIKE N'%'+@KhoiLop+N'%')
 AND(@HocPhiToiDa IS NULL OR(d.HocPhiDeXuat<=@HocPhiToiDa AND d.DonViHocPhi=@DonViHocPhi))
 AND(@SapXep NOT IN('HocPhiTang','HocPhiGiam') OR d.DonViHocPhi=@DonViHocPhi))p
 WHERE h.DangHienThi=1 AND h.TrangThaiDuyet='DaDuyet' AND(h.DayTrucTuyen=1 OR h.DayTrucTiep=1) AND p.Matches>0
 AND NOT EXISTS(SELECT 1 FROM dbo.HoSoGiaSuMonDay bad LEFT JOIN dbo.MonHoc m ON m.Id=bad.MonHocId WHERE bad.HoSoGiaSuId=h.Id AND(bad.HocPhiDeXuat IS NULL OR bad.DonViHocPhi IS NULL OR m.DangSuDung<>1))
 AND EXISTS(SELECT 1 FROM dbo.GiaSu g WHERE g.TaiKhoanId=h.GiaSuId)
 AND(@KhuVuc IS NULL OR h.KhuVuc COLLATE Vietnamese_100_CI_AS LIKE N'%'+LTRIM(RTRIM(@KhuVuc))+N'%')
 AND(@HinhThucHoc IS NULL OR(@HinhThucHoc='TrucTuyen' AND h.DayTrucTuyen=1) OR(@HinhThucHoc='TrucTiep' AND h.DayTrucTiep=1))
 AND(@TuKhoa IS NULL OR u.HoTen COLLATE Vietnamese_100_CI_AS LIKE N'%'+@TuKhoa+N'%' OR h.ChuyenMon COLLATE Vietnamese_100_CI_AS LIKE N'%'+@TuKhoa+N'%'
 OR EXISTS(SELECT 1 FROM dbo.HoSoGiaSuMonDay d JOIN dbo.MonHoc m ON m.Id=d.MonHocId WHERE d.HoSoGiaSuId=h.Id AND m.TenMon COLLATE Vietnamese_100_CI_AS LIKE N'%'+@TuKhoa+N'%')))
 SELECT *,COUNT_BIG(*) OVER() TongKetQua FROM Results ORDER BY CASE WHEN @SapXep='Ten' THEN HoTen END,CASE WHEN @SapXep='HocPhiTang' THEN Fee END,CASE WHEN @SapXep='HocPhiGiam' THEN Fee END DESC,DuyetLuc DESC,Id
 OFFSET (CONVERT(bigint,@Trang)-1)*@KichThuocTrang ROWS FETCH NEXT @KichThuocTrang ROWS ONLY;
END;
GO
-- Chỉ báo hoàn tất sau khi toàn bộ cấu trúc và phần hồ sơ đã được tạo.
IF COL_LENGTH('dbo.HoSoGiaSu','DangHienThi') IS NULL
 OR COL_LENGTH('dbo.HoSoGiaSuMonDay','HocPhiDeXuat') IS NULL
 OR COL_LENGTH('dbo.TepDinhKem','TinNhanId') IS NULL
 THROW 51210,N'Cấu trúc cài đặt chưa đầy đủ. Kiểm tra lỗi ở các batch trước.',1;
GO
-- Đặt ở cuối để database đã tồn tại không chạy phần nâng cấp bên trên.


-- UC2: metadata kết thúc lớp.
SET XACT_ABORT ON;
BEGIN TRANSACTION;
IF COL_LENGTH('dbo.LopHoc','KetThucLuc') IS NULL
    ALTER TABLE dbo.LopHoc ADD KetThucLuc datetimeoffset NULL;
IF COL_LENGTH('dbo.LopHoc','CachKetThuc') IS NULL
    ALTER TABLE dbo.LopHoc ADD CachKetThuc nvarchar(32) NULL;
IF COL_LENGTH('dbo.YeuCauHuyKetNoi','NguoiPhanHoiId') IS NULL
    ALTER TABLE dbo.YeuCauHuyKetNoi ADD NguoiPhanHoiId uniqueidentifier NULL;
COMMIT;
GO

GO
CREATE OR ALTER PROCEDURE dbo.usp_GhiNhanDangNhapSai
 @TaiKhoanChuanHoa nvarchar(256),@DiaChiIp nvarchar(256)
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 BEGIN TRY
  BEGIN TRANSACTION;
  DECLARE @Now datetimeoffset(0)=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
  -- Giữ khóa hai dải PK theo thứ tự cố định để tránh mất lượt sai và giảm deadlock.
  DECLARE @A int,@B int;
  SELECT @A=SoLanSai FROM dbo.TrangThaiThuDangNhap WITH(UPDLOCK,HOLDLOCK) WHERE LoaiKhoa='TaiKhoan' AND GiaTriKhoa=@TaiKhoanChuanHoa;
  SELECT @B=SoLanSai FROM dbo.TrangThaiThuDangNhap WITH(UPDLOCK,HOLDLOCK) WHERE LoaiKhoa='DiaChiIp' AND GiaTriKhoa=@DiaChiIp;
  IF EXISTS(SELECT 1 FROM dbo.TrangThaiThuDangNhap WHERE ((LoaiKhoa='TaiKhoan' AND GiaTriKhoa=@TaiKhoanChuanHoa) OR (LoaiKhoa='DiaChiIp' AND GiaTriKhoa=@DiaChiIp)) AND LanSaiCuoiLuc>DATEADD(minute,-15,@Now) AND ChoDenLuc>@Now)
  BEGIN
   COMMIT;
   SELECT CAST(0 AS bit) AS DuocGhiNhan,MAX(ChoDenLuc) AS ChoDenLuc FROM dbo.TrangThaiThuDangNhap WHERE (LoaiKhoa='TaiKhoan' AND GiaTriKhoa=@TaiKhoanChuanHoa) OR (LoaiKhoa='DiaChiIp' AND GiaTriKhoa=@DiaChiIp);
   RETURN;
  END;
  DELETE dbo.TrangThaiThuDangNhap WHERE ((LoaiKhoa='TaiKhoan' AND GiaTriKhoa=@TaiKhoanChuanHoa) OR (LoaiKhoa='DiaChiIp' AND GiaTriKhoa=@DiaChiIp)) AND LanSaiCuoiLuc<=DATEADD(minute,-15,@Now);
  UPDATE dbo.TrangThaiThuDangNhap SET SoLanSai=SoLanSai+1,LanSaiCuoiLuc=@Now,
   ChoDenLuc=CASE WHEN SoLanSai+1<5 THEN NULL ELSE DATEADD(second,CASE SoLanSai+1 WHEN 5 THEN 30 WHEN 6 THEN 60 WHEN 7 THEN 120 ELSE 300 END,@Now) END
  WHERE (LoaiKhoa='TaiKhoan' AND GiaTriKhoa=@TaiKhoanChuanHoa) OR (LoaiKhoa='DiaChiIp' AND GiaTriKhoa=@DiaChiIp);
  IF NOT EXISTS(SELECT 1 FROM dbo.TrangThaiThuDangNhap WHERE LoaiKhoa='TaiKhoan' AND GiaTriKhoa=@TaiKhoanChuanHoa)
   INSERT dbo.TrangThaiThuDangNhap(LoaiKhoa,GiaTriKhoa,SoLanSai,LanSaiCuoiLuc) VALUES('TaiKhoan',@TaiKhoanChuanHoa,1,@Now);
  IF NOT EXISTS(SELECT 1 FROM dbo.TrangThaiThuDangNhap WHERE LoaiKhoa='DiaChiIp' AND GiaTriKhoa=@DiaChiIp)
   INSERT dbo.TrangThaiThuDangNhap(LoaiKhoa,GiaTriKhoa,SoLanSai,LanSaiCuoiLuc) VALUES('DiaChiIp',@DiaChiIp,1,@Now);
  COMMIT;
  SELECT CAST(1 AS bit) AS DuocGhiNhan,MAX(ChoDenLuc) AS ChoDenLuc FROM dbo.TrangThaiThuDangNhap WHERE (LoaiKhoa='TaiKhoan' AND GiaTriKhoa=@TaiKhoanChuanHoa) OR (LoaiKhoa='DiaChiIp' AND GiaTriKhoa=@DiaChiIp);
 END TRY
 BEGIN CATCH
  IF XACT_STATE()<>0 ROLLBACK; THROW;
 END CATCH;
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_DangNhapThanhCong
 @TaiKhoanId uniqueidentifier,@TaiKhoanChuanHoa nvarchar(256),@DiaChiIp nvarchar(256)
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 -- Chỉ gọi từ máy chủ SAU khi UserManager/SignInManager xác minh mật khẩu.
 -- Không cấp trực tiếp cho trình duyệt hoặc người dùng cuối.
 BEGIN TRY
  BEGIN TRANSACTION;
  DECLARE @Now datetimeoffset(0)=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00'),@A int,@B int;
  SELECT @A=SoLanSai FROM dbo.TrangThaiThuDangNhap WITH(UPDLOCK,HOLDLOCK) WHERE LoaiKhoa='TaiKhoan' AND GiaTriKhoa=@TaiKhoanChuanHoa;
  SELECT @B=SoLanSai FROM dbo.TrangThaiThuDangNhap WITH(UPDLOCK,HOLDLOCK) WHERE LoaiKhoa='DiaChiIp' AND GiaTriKhoa=@DiaChiIp;
  IF EXISTS(SELECT 1 FROM dbo.TrangThaiThuDangNhap WHERE ((LoaiKhoa='TaiKhoan' AND GiaTriKhoa=@TaiKhoanChuanHoa) OR (LoaiKhoa='DiaChiIp' AND GiaTriKhoa=@DiaChiIp)) AND LanSaiCuoiLuc>DATEADD(minute,-15,@Now) AND ChoDenLuc>@Now)
   THROW 51040,N'Chưa hết thời gian chờ đăng nhập.',1;
  IF NOT EXISTS(SELECT 1 FROM dbo.AspNetUsers WITH(UPDLOCK,HOLDLOCK) WHERE Id=@TaiKhoanId AND NormalizedEmail=@TaiKhoanChuanHoa AND TrangThai='HoatDong')
   THROW 51041,N'Tài khoản không hợp lệ hoặc bị khóa.',1;
  DELETE dbo.TrangThaiThuDangNhap WHERE LoaiKhoa='TaiKhoan' AND GiaTriKhoa=@TaiKhoanChuanHoa;
  DECLARE @Id uniqueidentifier=NEWID();
  INSERT dbo.PhienDangNhap(Id,TaiKhoanId,TaoLuc,HoatDongCuoiLuc) VALUES(@Id,@TaiKhoanId,@Now,@Now);
  COMMIT; SELECT @Id AS PhienDangNhapId;
 END TRY
 BEGIN CATCH
  IF XACT_STATE()<>0 ROLLBACK; THROW;
 END CATCH;
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_KiemTraPhien
 @PhienId uniqueidentifier,@TaiKhoanId uniqueidentifier,@LaHoatDongChuDong bit=0
AS
BEGIN
 SET NOCOUNT ON;
 DECLARE @Now datetimeoffset(0)=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
 IF @LaHoatDongChuDong=1
  UPDATE p SET HoatDongCuoiLuc=@Now FROM dbo.PhienDangNhap p JOIN dbo.AspNetUsers u ON u.Id=p.TaiKhoanId
  WHERE p.Id=@PhienId AND p.TaiKhoanId=@TaiKhoanId AND p.ThuHoiLuc IS NULL AND p.HoatDongCuoiLuc>DATEADD(minute,-30,@Now) AND u.TrangThai='HoatDong';
 SELECT CAST(CASE WHEN EXISTS(SELECT 1 FROM dbo.PhienDangNhap p JOIN dbo.AspNetUsers u ON u.Id=p.TaiKhoanId WHERE p.Id=@PhienId AND p.TaiKhoanId=@TaiKhoanId AND p.ThuHoiLuc IS NULL AND p.HoatDongCuoiLuc>DATEADD(minute,-30,@Now) AND u.TrangThai='HoatDong') THEN 1 ELSE 0 END AS bit) AS HopLe;
END;
GO

GO
CREATE ROLE [KLTN_App] AUTHORIZATION dbo;
GO
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.[MonHoc] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.[HoSoGiaSu] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.[HoSoGiaSuMonDay] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.[NhuCauHoc] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.[KhungGioRanh] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.[YeuCauKetNoiLopHoc] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.[YeuCauHuyKetNoi] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.[CuocHoiThoai] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.[TinNhan] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.[LopHoc] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.[ThanhVienLopHoc] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.[LichHoc] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.[BuoiHoc] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.[BaiTapGiao] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.[BaiTapNop] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.[KetQuaChamBai] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.[PhieuDanhGia] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.[AspNetUsers] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.[AspNetRoles] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.[AspNetUserRoles] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.[AspNetUserClaims] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.[AspNetRoleClaims] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.[AspNetUserLogins] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.[AspNetUserTokens] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.[GiaSu] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.[HocSinh] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.[PhuHuynh] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.[PhienDangNhap] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.[TrangThaiThuDangNhap] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.[BaoCaoViPham] TO [KLTN_App];
GRANT SELECT, INSERT ON OBJECT::dbo.[NhatKyQuanTri] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.[TepDinhKem] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.[ThongBao] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.[SuKienChoXuLy] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.[YeuCauLienHe] TO [KLTN_App];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.[KhungGioDeXuat] TO [KLTN_App];
GRANT SELECT, INSERT ON OBJECT::dbo.[LichSuGhiNhanBuoiHoc] TO [KLTN_App];
DENY UPDATE, DELETE ON OBJECT::dbo.NhatKyQuanTri TO [KLTN_App];
DENY UPDATE, DELETE ON OBJECT::dbo.LichSuGhiNhanBuoiHoc TO [KLTN_App];
DENY ALTER ON SCHEMA::dbo TO [KLTN_App];
GRANT SELECT ON OBJECT::dbo.[vw_GiaSuCongKhai] TO [KLTN_App];
GRANT SELECT ON OBJECT::dbo.[vw_NhuCauCongKhai] TO [KLTN_App];
GRANT SELECT ON OBJECT::dbo.[vw_TienDoBaiTap] TO [KLTN_App];
GRANT SELECT ON OBJECT::dbo.[vw_DanhSachBuoiHoc] TO [KLTN_App];
GRANT EXECUTE ON OBJECT::dbo.[usp_TimKiemGiaSu] TO [KLTN_App];
GRANT EXECUTE ON OBJECT::dbo.[usp_NopBaiTap] TO [KLTN_App];
GRANT EXECUTE ON OBJECT::dbo.[usp_ChamBaiTap] TO [KLTN_App];
GRANT EXECUTE ON OBJECT::dbo.[usp_GuiYeuCauKetNoi] TO [KLTN_App];
GRANT EXECUTE ON OBJECT::dbo.[usp_GuiDeXuatLop] TO [KLTN_App];
GRANT EXECUTE ON OBJECT::dbo.[usp_ThemLichHocHangLoat] TO [KLTN_App];
GRANT EXECUTE ON OBJECT::dbo.[usp_GhiNhanBuoiHoc] TO [KLTN_App];
GRANT EXECUTE ON OBJECT::dbo.[usp_ChapNhanDeXuatTaoLop] TO [KLTN_App];
GRANT EXECUTE ON OBJECT::dbo.[usp_GhiNhanDangNhapSai] TO [KLTN_App];
GRANT EXECUTE ON OBJECT::dbo.[usp_DangNhapThanhCong] TO [KLTN_App];
GRANT EXECUTE ON OBJECT::dbo.[usp_KiemTraPhien] TO [KLTN_App];
-- DBA tự tạo database user gắn SQL/Windows login của ứng dụng, rồi ALTER ROLE KLTN_App ADD MEMBER [ten_user]; không cấp db_owner.
GO

GRANT SELECT ON OBJECT::dbo.NguoiThamGia TO KLTN_App;
GRANT DELETE ON OBJECT::dbo.HoSoGiaSuMonDay TO KLTN_App;
GRANT DELETE ON OBJECT::dbo.KhungGioRanh TO KLTN_App;
GRANT DELETE ON OBJECT::dbo.TepDinhKem TO KLTN_App;
GO

SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
BEGIN TRANSACTION;
GO
IF OBJECT_ID(N'dbo.NhuCauMonHoc',N'U') IS NULL
BEGIN
    CREATE TABLE dbo.NhuCauMonHoc (
        NhuCauId uniqueidentifier NOT NULL,
        MonHocId int NOT NULL,
        CONSTRAINT PK_NhuCauMonHoc PRIMARY KEY (NhuCauId,MonHocId),
        CONSTRAINT FK_NhuCauMonHoc_NhuCau FOREIGN KEY (NhuCauId) REFERENCES dbo.NhuCauHoc(Id) ON DELETE CASCADE,
        CONSTRAINT FK_NhuCauMonHoc_MonHoc FOREIGN KEY (MonHocId) REFERENCES dbo.MonHoc(Id)
    );
    CREATE INDEX IX_NhuCauMonHoc_MonHoc ON dbo.NhuCauMonHoc(MonHocId,NhuCauId);
END;
GO
CREATE TABLE #MonCanChuyen(NhuCauId uniqueidentifier NOT NULL,MonHocId int NOT NULL,PRIMARY KEY(NhuCauId,MonHocId));
INSERT #MonCanChuyen SELECT Id,MonHocId FROM dbo.NhuCauHoc WITH(TABLOCKX,HOLDLOCK);
IF COL_LENGTH('dbo.NhuCauHoc','MonHocIds') IS NOT NULL
BEGIN
    EXEC(N'
        IF EXISTS(SELECT 1 FROM dbo.NhuCauHoc WHERE ISJSON(MonHocIds)<>1 OR LEFT(LTRIM(MonHocIds),1)<>N''['')
            THROW 51152,N''Dữ liệu JSON chưa hợp lệ, dừng chuyển môn.'',1;
        IF EXISTS(SELECT 1 FROM dbo.NhuCauHoc n CROSS APPLY OPENJSON(n.MonHocIds) j
                  WHERE j.type<>2 OR TRY_CONVERT(int,j.value) IS NULL
                     OR NOT EXISTS(SELECT 1 FROM dbo.MonHoc m WHERE m.Id=TRY_CONVERT(int,j.value)))
            THROW 51152,N''Dữ liệu chứa môn không hợp lệ, dừng chuyển môn.'',1;
        INSERT #MonCanChuyen(NhuCauId,MonHocId)
        SELECT DISTINCT n.Id,CONVERT(int,j.value) FROM dbo.NhuCauHoc n CROSS APPLY OPENJSON(n.MonHocIds) j
        WHERE NOT EXISTS(SELECT 1 FROM #MonCanChuyen t WHERE t.NhuCauId=n.Id AND t.MonHocId=CONVERT(int,j.value));
    ');
END;
INSERT dbo.NhuCauMonHoc(NhuCauId,MonHocId)
SELECT t.NhuCauId,t.MonHocId FROM #MonCanChuyen t
WHERE NOT EXISTS(SELECT 1 FROM dbo.NhuCauMonHoc m WHERE m.NhuCauId=t.NhuCauId AND m.MonHocId=t.MonHocId);
IF EXISTS(SELECT NhuCauId,MonHocId FROM #MonCanChuyen EXCEPT SELECT NhuCauId,MonHocId FROM dbo.NhuCauMonHoc)
    THROW 51153,N'Chưa chuyển đủ môn học, hủy nâng cấp.',1;
DROP TABLE #MonCanChuyen;
DROP TRIGGER IF EXISTS dbo.trg_NhuCauHoc_DanhSachMon;
DROP TRIGGER IF EXISTS dbo.trg_MonHoc_KiemTraNhuCau;
IF EXISTS(SELECT 1 FROM sys.check_constraints WHERE name='CK_NhuCauHoc_MonHocIds')
    ALTER TABLE dbo.NhuCauHoc DROP CONSTRAINT CK_NhuCauHoc_MonHocIds;
IF COL_LENGTH('dbo.NhuCauHoc','MonHocIds') IS NOT NULL
BEGIN
    DECLARE @DefaultName sysname;
    SELECT @DefaultName=d.name FROM sys.default_constraints d JOIN sys.columns c ON c.object_id=d.parent_object_id AND c.column_id=d.parent_column_id
    WHERE d.parent_object_id=OBJECT_ID('dbo.NhuCauHoc') AND c.name='MonHocIds';
    IF @DefaultName IS NOT NULL
    BEGIN
        DECLARE @DropDefault nvarchar(4000)=N'ALTER TABLE dbo.NhuCauHoc DROP CONSTRAINT '+QUOTENAME(@DefaultName);
        EXEC(@DropDefault);
    END;
    ALTER TABLE dbo.NhuCauHoc DROP COLUMN MonHocIds;
END;
IF DATABASE_PRINCIPAL_ID(N'KLTN_App') IS NOT NULL
    GRANT SELECT,INSERT,UPDATE,DELETE ON dbo.NhuCauMonHoc TO KLTN_App;
GO
CREATE OR ALTER PROCEDURE dbo.usp_GuiDeXuatLop
 @LienHeId uniqueidentifier,@GiaSuId uniqueidentifier,@TenLop nvarchar(256),@MonHocId int,@MucTieu nvarchar(256),
 @SoBuoiTuan int,@ThoiLuongPhut int,@BatDauHocLuc datetimeoffset(0),@HinhThucHoc varchar(32),
 @HocPhi decimal(18,2),@DonViHocPhi varchar(16),@KhungGioJson nvarchar(max),
 @DiaDiem nvarchar(256)=NULL,@NhuCauId uniqueidentifier=NULL,@YeuCauId uniqueidentifier=NULL,@RowVersionCu binary(8)=NULL
AS
BEGIN
 SET NOCOUNT ON;SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRAN;
 DECLARE @BenHocId uniqueidentifier,@Now datetimeoffset(0)=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
 SELECT @BenHocId=BenHocId FROM dbo.YeuCauLienHe WITH(UPDLOCK,HOLDLOCK) WHERE Id=@LienHeId AND GiaSuId=@GiaSuId AND TrangThai='ChapNhan';
 SET @Now=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
 IF @BenHocId IS NULL THROW 51133,N'Chỉ gia sư của liên hệ đã chấp nhận được đề xuất lớp.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.HoSoGiaSu h JOIN dbo.HoSoGiaSuMonDay m ON m.HoSoGiaSuId=h.Id WHERE h.GiaSuId=@GiaSuId AND m.MonHocId=@MonHocId) THROW 51134,N'Môn học chưa đăng ký trong hồ sơ gia sư.',1;
 IF @NhuCauId IS NOT NULL AND NOT EXISTS(SELECT 1 FROM dbo.NhuCauHoc n WITH(UPDLOCK,HOLDLOCK) WHERE n.Id=@NhuCauId AND n.ChuSoHuuId=@BenHocId AND n.TrangThai='DangMo' AND (n.MonHocId=@MonHocId OR EXISTS(SELECT 1 FROM dbo.NhuCauMonHoc m WHERE m.NhuCauId=n.Id AND m.MonHocId=@MonHocId))) THROW 51131,N'Môn đề xuất không thuộc nhu cầu học đang mở.',1;
 IF ISJSON(@KhungGioJson)<>1 THROW 51135,N'Lịch đề xuất phải là danh sách khung giờ hợp lệ.',1;
 DECLARE @Slots TABLE(Thu tinyint NOT NULL,BatDau time(0) NOT NULL,KetThuc time(0) NOT NULL);
 INSERT @Slots SELECT ThuTrongTuan,GioBatDau,GioKetThuc FROM OPENJSON(@KhungGioJson) WITH(ThuTrongTuan tinyint,GioBatDau time(0),GioKetThuc time(0));
 IF NOT EXISTS(SELECT 1 FROM @Slots) OR EXISTS(SELECT 1 FROM @Slots WHERE Thu>6 OR BatDau>=KetThuc OR DATEDIFF(second,BatDau,KetThuc)<>@ThoiLuongPhut*60) OR (SELECT COUNT(*) FROM @Slots)<>@SoBuoiTuan THROW 51136,N'Số khung giờ, thời lượng hoặc thứ chưa hợp lệ.',1;
 IF @HocPhi IS NULL OR @HocPhi<0 OR @DonViHocPhi IS NULL OR @DonViHocPhi NOT IN ('VND/Gio','VND/Buoi') OR @SoBuoiTuan NOT BETWEEN 1 AND 7 OR @ThoiLuongPhut NOT BETWEEN 1 AND 480 OR @TenLop IS NULL OR LEN(LTRIM(RTRIM(@TenLop)))=0 THROW 51137,N'Điều kiện lớp hoặc học phí chưa hợp lệ.',1;
 IF @YeuCauId IS NULL
 BEGIN
  IF EXISTS(SELECT 1 FROM dbo.YeuCauKetNoiLopHoc WHERE LienHeId=@LienHeId AND TrangThai IN ('ChoGiaSu','ChoBenHoc') AND HetHanLuc>@Now) THROW 51138,N'Đang có yêu cầu chờ; phản hồi trên yêu cầu đó.',1;
  SET @YeuCauId=NEWID();
  INSERT dbo.YeuCauKetNoiLopHoc(Id,GiaSuId,BenHocId,NguoiGuiId,NhuCauId,TrangThai,GuiLuc,HetHanLuc,TenLopDuKien,MonHocId,MucTieu,SoBuoiTuan,ThoiLuongPhut,BatDauHocLuc,HinhThucHoc,DiaDiem,HocPhi,DonViHocPhi,LienHeId,NguoiDeXuatId,DeXuatLuc)
  VALUES(@YeuCauId,@GiaSuId,@BenHocId,@GiaSuId,@NhuCauId,'ChoBenHoc',@Now,DATEADD(hour,72,@Now),@TenLop,@MonHocId,@MucTieu,@SoBuoiTuan,@ThoiLuongPhut,@BatDauHocLuc,@HinhThucHoc,@DiaDiem,@HocPhi,@DonViHocPhi,@LienHeId,@GiaSuId,@Now);
 END
 ELSE
 BEGIN
  DECLARE @LockedId uniqueidentifier;
  SELECT @LockedId=Id FROM dbo.YeuCauKetNoiLopHoc WITH(UPDLOCK,HOLDLOCK) WHERE Id=@YeuCauId;
  SET @Now=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
  UPDATE dbo.YeuCauKetNoiLopHoc SET TrangThai='ChoBenHoc',TenLopDuKien=@TenLop,MonHocId=@MonHocId,MucTieu=@MucTieu,SoBuoiTuan=@SoBuoiTuan,ThoiLuongPhut=@ThoiLuongPhut,BatDauHocLuc=@BatDauHocLuc,HinhThucHoc=@HinhThucHoc,DiaDiem=@DiaDiem,HocPhi=@HocPhi,DonViHocPhi=@DonViHocPhi,NguoiDeXuatId=@GiaSuId,DeXuatLuc=@Now,HetHanLuc=DATEADD(hour,72,@Now)
  WHERE Id=@YeuCauId AND LienHeId=@LienHeId AND GiaSuId=@GiaSuId AND TrangThai IN ('ChoGiaSu','ChoBenHoc') AND HetHanLuc>@Now AND RowVersion=@RowVersionCu;
  IF @@ROWCOUNT<>1 THROW 51139,N'Yêu cầu đã đổi phiên bản, hết hạn hoặc không thuộc gia sư.',1;
 END;
 DELETE dbo.KhungGioDeXuat WHERE YeuCauKetNoiId=@YeuCauId;
 INSERT dbo.KhungGioDeXuat(YeuCauKetNoiId,ThuTrongTuan,GioBatDau,GioKetThuc) SELECT @YeuCauId,Thu,BatDau,KetThuc FROM @Slots;
 COMMIT;SELECT * FROM dbo.YeuCauKetNoiLopHoc WHERE Id=@YeuCauId;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK;THROW;END CATCH;
END;
GO
COMMIT;
GO

/* Liên kết tài khoản, hạn mức đăng và quản lý buổi học.  */

SET XACT_ABORT ON;
BEGIN TRANSACTION;
IF EXISTS(SELECT 1 FROM sys.check_constraints WHERE name='CK_ThongBao_Profile')
    ALTER TABLE dbo.ThongBao DROP CONSTRAINT CK_ThongBao_Profile;
IF EXISTS(SELECT 1 FROM sys.check_constraints WHERE name='CK_ThongBao_FullVersion')
    ALTER TABLE dbo.ThongBao DROP CONSTRAINT CK_ThongBao_FullVersion;
ALTER TABLE dbo.ThongBao WITH CHECK ADD CONSTRAINT CK_ThongBao_FullVersion CHECK(LoaiThongBao IN('KetNoi','LichHoc','BaiTap','ThanhVien','NhacViec','QuanTri','HoSo','LoiMoiLop','LienKetTaiKhoan','NhuCau'));

IF OBJECT_ID('dbo.LuotDangNhuCau','U') IS NULL
BEGIN
    CREATE TABLE dbo.LuotDangNhuCau (
        Id uniqueidentifier NOT NULL PRIMARY KEY,
        NhuCauId uniqueidentifier NOT NULL REFERENCES dbo.NhuCauHoc(Id),
        TaiKhoanId uniqueidentifier NOT NULL REFERENCES dbo.AspNetUsers(Id),
        MaThaoTac uniqueidentifier NOT NULL,
        HanhDong varchar(16) NOT NULL CHECK(HanhDong IN('Dang','MoLai')),
        DangLuc datetimeoffset NOT NULL,
        NgayDang date NOT NULL,
        CONSTRAINT UQ_LuotDang_ThaoTac UNIQUE(TaiKhoanId,MaThaoTac)
    );
    CREATE INDEX IX_LuotDang_Ngay ON dbo.LuotDangNhuCau(TaiKhoanId,NgayDang);
END;
IF COL_LENGTH('dbo.NhuCauHoc','XacNhanConNhuCauLuc') IS NULL
    ALTER TABLE dbo.NhuCauHoc ADD XacNhanConNhuCauLuc datetimeoffset NULL, NhacXacNhanLuc datetimeoffset NULL, LyDoDong nvarchar(256) NULL;

IF OBJECT_ID('dbo.LienKetPhuHuynhHocSinh','U') IS NULL
BEGIN
    CREATE TABLE dbo.LienKetPhuHuynhHocSinh (
        Id uniqueidentifier NOT NULL PRIMARY KEY,
        PhuHuynhId uniqueidentifier NOT NULL REFERENCES dbo.PhuHuynh(TaiKhoanId),
        HocSinhId uniqueidentifier NOT NULL REFERENCES dbo.HocSinh(TaiKhoanId),
        NguoiGuiId uniqueidentifier NOT NULL REFERENCES dbo.AspNetUsers(Id),
        TrangThai varchar(32) NOT NULL,
        GuiLuc datetimeoffset NOT NULL,
        XacNhanLuc datetimeoffset NULL,
        KetThucLuc datetimeoffset NULL,
        NguoiKetThucId uniqueidentifier NULL REFERENCES dbo.AspNetUsers(Id),
        RowVersion rowversion NOT NULL,
        CONSTRAINT CK_LienKet_Cap CHECK (PhuHuynhId<>HocSinhId AND NguoiGuiId IN(PhuHuynhId,HocSinhId)),
        CONSTRAINT CK_LienKet_TrangThai CHECK (TrangThai IN('ChoXacNhan','DaLienKet','TuChoi','DaHuy')),
        CONSTRAINT CK_LienKet_ThoiGian CHECK ((XacNhanLuc IS NULL OR XacNhanLuc>=GuiLuc) AND (KetThucLuc IS NULL OR KetThucLuc>=GuiLuc)),
        CONSTRAINT CK_LienKet_HieuLuc CHECK (
            (TrangThai='ChoXacNhan' AND XacNhanLuc IS NULL AND KetThucLuc IS NULL AND NguoiKetThucId IS NULL)
            OR (TrangThai='DaLienKet' AND XacNhanLuc IS NOT NULL AND KetThucLuc IS NULL AND NguoiKetThucId IS NULL)
            OR (TrangThai IN('TuChoi','DaHuy') AND KetThucLuc IS NOT NULL AND NguoiKetThucId IN(PhuHuynhId,HocSinhId)))
    );
    CREATE UNIQUE INDEX UQ_LienKet_DangHoatDong ON dbo.LienKetPhuHuynhHocSinh(PhuHuynhId,HocSinhId) WHERE KetThucLuc IS NULL;
END;
IF COL_LENGTH('dbo.ThanhVienLopHoc','LienKetId') IS NULL
    ALTER TABLE dbo.ThanhVienLopHoc ADD LienKetId uniqueidentifier NULL REFERENCES dbo.LienKetPhuHuynhHocSinh(Id);
IF COL_LENGTH('dbo.ThanhVienLopHoc','ChoPhepNopBai') IS NULL
    ALTER TABLE dbo.ThanhVienLopHoc ADD ChoPhepNopBai bit NOT NULL CONSTRAINT DF_ThanhVien_ChoPhepNopBai DEFAULT(0);

IF EXISTS(SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID('dbo.TinNhan') AND name='GuiLuc' AND scale=0)
BEGIN
    DROP INDEX IX_LichSu_TinNhan ON dbo.TinNhan;
    ALTER TABLE dbo.TinNhan ALTER COLUMN GuiLuc datetimeoffset(7) NOT NULL;
    CREATE INDEX IX_LichSu_TinNhan ON dbo.TinNhan(CuocHoiThoaiId,GuiLuc,Id);
END;
IF EXISTS(SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID('dbo.ThanhVienLopHoc') AND name='DuyetLuc' AND scale=0)
BEGIN
    DROP INDEX UQ_ChuaRoi_ThanhVienLopHoc ON dbo.ThanhVienLopHoc;
    ALTER TABLE dbo.ThanhVienLopHoc DROP CONSTRAINT CK_ThanhVienLopHoc_3,CK_ThanhVienLopHoc_4,CK_ThanhVienLopHoc_5;
    ALTER TABLE dbo.ThanhVienLopHoc ALTER COLUMN DeNghiLuc datetimeoffset(7) NOT NULL;
    ALTER TABLE dbo.ThanhVienLopHoc ALTER COLUMN DongYThamGiaLuc datetimeoffset(7) NULL;
    ALTER TABLE dbo.ThanhVienLopHoc ALTER COLUMN DuyetLuc datetimeoffset(7) NULL;
    ALTER TABLE dbo.ThanhVienLopHoc ALTER COLUMN RoiLopLuc datetimeoffset(7) NULL;
    ALTER TABLE dbo.ThanhVienLopHoc WITH CHECK ADD
        CONSTRAINT CK_ThanhVienLopHoc_3 CHECK(TrangThaiDuyet<>'DaDuyet' OR (MucQuyen IS NOT NULL AND DuyetLuc IS NOT NULL)),
        CONSTRAINT CK_ThanhVienLopHoc_4 CHECK(DuyetLuc IS NULL OR DuyetLuc>=DeNghiLuc),
        CONSTRAINT CK_ThanhVienLopHoc_5 CHECK(RoiLopLuc IS NULL OR RoiLopLuc>=DeNghiLuc);
    CREATE UNIQUE INDEX UQ_ChuaRoi_ThanhVienLopHoc ON dbo.ThanhVienLopHoc(LopHocId,TaiKhoanId)
        WHERE RoiLopLuc IS NULL AND TrangThaiDuyet<>'TuChoi';
END;

COMMIT;
IF COL_LENGTH('dbo.LopHoc','HocSinhLienKetId') IS NULL
    ALTER TABLE dbo.LopHoc ADD HocSinhLienKetId uniqueidentifier NULL REFERENCES dbo.HocSinh(TaiKhoanId);

GO
SET XACT_ABORT ON;
BEGIN TRANSACTION;
DROP TRIGGER IF EXISTS dbo.tr_BuoiHoc_SauGioKetThuc;
DROP TRIGGER IF EXISTS dbo.tr_BuoiHoc_LuuPhienBan;
DROP TRIGGER IF EXISTS dbo.tr_LichHoc_GiuLichSu;
DECLARE @sql nvarchar(max)=N'';
SELECT @sql=@sql+N'ALTER TABLE dbo.BuoiHoc DROP CONSTRAINT '+QUOTENAME(name)+N';'
FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID('dbo.BuoiHoc')
    AND name IN('CK_BuoiHoc_1','CK_BuoiHoc_2','CK_BuoiHoc_3','CK_BuoiHoc_4','CK_BuoiHoc_6','CK_BuoiHoc_7','CK_BuoiHoc_8','CK_Buoi_Workflow','CK_Buoi_ThamDu');
EXEC sys.sp_executesql @sql;
ALTER TABLE dbo.BuoiHoc ALTER COLUMN NhanXet nvarchar(2000) NULL;
ALTER TABLE dbo.BuoiHoc ALTER COLUMN TrangThaiThamDu varchar(32) NULL;
ALTER TABLE dbo.BuoiHoc ALTER COLUMN TrangThaiThamDuGiaSu varchar(32) NULL;
ALTER TABLE dbo.BuoiHoc ALTER COLUMN TrangThaiThamDuBenHoc varchar(32) NULL;
ALTER TABLE dbo.BuoiHoc ALTER COLUMN GhiNhanLuc datetimeoffset(0) NULL;
ALTER TABLE dbo.BuoiHoc ALTER COLUMN NguoiGhiNhanId uniqueidentifier NULL;
ALTER TABLE dbo.BuoiHoc ALTER COLUMN KetQuaBuoiHoc varchar(32) NULL;
IF COL_LENGTH('dbo.BuoiHoc','TrangThai') IS NULL
 ALTER TABLE dbo.BuoiHoc ADD TrangThai varchar(32) NOT NULL DEFAULT('DuKien'), CanHocBu bit NOT NULL DEFAULT(0), LyDoNghi nvarchar(2000) NULL, NguoiThongBaoNghiId uniqueidentifier NULL REFERENCES dbo.AspNetUsers(Id), ThongBaoNghiLuc datetimeoffset NULL;
IF COL_LENGTH('dbo.BaiTapGiao','TrangThai') IS NULL
 ALTER TABLE dbo.BaiTapGiao ADD TrangThai varchar(16) NOT NULL DEFAULT('DaGiao');
IF OBJECT_ID('dbo.LichSuDieuChinhLich','U') IS NULL
 CREATE TABLE dbo.LichSuDieuChinhLich(Id uniqueidentifier NOT NULL PRIMARY KEY,LichHocId uniqueidentifier NOT NULL REFERENCES dbo.LichHoc(Id),BatDauCu datetimeoffset NOT NULL,KetThucCu datetimeoffset NOT NULL,BatDauMoi datetimeoffset NOT NULL,KetThucMoi datetimeoffset NOT NULL,LyDo nvarchar(2000) NOT NULL,NguoiSuaId uniqueidentifier NOT NULL REFERENCES dbo.AspNetUsers(Id),ThayDoiLuc datetimeoffset NOT NULL,CHECK(BatDauCu<KetThucCu AND BatDauMoi<KetThucMoi));
GO
UPDATE dbo.BuoiHoc SET TrangThai=CASE WHEN KetQuaBuoiHoc='DaDienRa' THEN 'DaHoc' ELSE 'DaNghi' END,
 LyDoNghi=CASE WHEN KetQuaBuoiHoc='KhongDienRa' THEN NhanXet ELSE NULL END,
 NguoiThongBaoNghiId=CASE WHEN KetQuaBuoiHoc='KhongDienRa' THEN NguoiGhiNhanId ELSE NULL END,
 ThongBaoNghiLuc=CASE WHEN KetQuaBuoiHoc='KhongDienRa' THEN GhiNhanLuc ELSE NULL END
WHERE TrangThai='DuKien' AND KetQuaBuoiHoc IS NOT NULL;
INSERT dbo.BuoiHoc(Id,LichHocId,TieuDe,NhanXet,TrangThaiThamDu,GhiNhanLuc,NguoiGhiNhanId,TrangThaiThamDuGiaSu,TrangThaiThamDuBenHoc,KetQuaBuoiHoc,TrangThai,CapNhatLuc)
SELECT NEWID(),l.Id,l.TieuDe,NULL,NULL,NULL,NULL,NULL,NULL,NULL,CASE WHEN l.TrangThai='DaHuy' THEN 'DaHuy' ELSE 'DuKien' END,SYSDATETIMEOFFSET()
FROM dbo.LichHoc l WHERE NOT EXISTS(SELECT 1 FROM dbo.BuoiHoc b WHERE b.LichHocId=l.Id);
ALTER TABLE dbo.BuoiHoc ADD CONSTRAINT CK_Buoi_Workflow CHECK(TrangThai IN('DuKien','DangDienRa','DaHoc','DaNghi','DaHuy') AND (TrangThai<>'DaHoc' OR (KetQuaBuoiHoc='DaDienRa' AND NguoiGhiNhanId IS NOT NULL AND GhiNhanLuc IS NOT NULL AND LEN(LTRIM(RTRIM(NoiDungGiangDay)))>0)) AND (TrangThai<>'DaNghi' OR (LEN(LTRIM(RTRIM(LyDoNghi)))>0 AND NguoiThongBaoNghiId IS NOT NULL AND ThongBaoNghiLuc IS NOT NULL)) AND (CanHocBu=0 OR TrangThai='DaNghi'));
ALTER TABLE dbo.BuoiHoc ADD CONSTRAINT CK_Buoi_ThamDu CHECK(
    (TrangThaiThamDu IS NULL OR TrangThaiThamDu IN('CoMat','VangCoBaoTruoc','VangKhongBaoTruoc'))
    AND (TrangThaiThamDuGiaSu IS NULL OR TrangThaiThamDuGiaSu IN('CoMat','VangCoBaoTruoc','VangKhongBaoTruoc'))
    AND (TrangThaiThamDuBenHoc IS NULL OR TrangThaiThamDuBenHoc IN('CoMat','VangCoBaoTruoc','VangKhongBaoTruoc'))
    AND (KetQuaBuoiHoc IS NULL OR KetQuaBuoiHoc IN('DaDienRa','KhongDienRa'))
    AND (KetQuaBuoiHoc<>'KhongDienRa' OR TrangThaiThamDuGiaSu<>'CoMat' OR TrangThaiThamDuBenHoc<>'CoMat')
    AND (GhiNhanLuc IS NULL OR (NguoiGhiNhanId IS NOT NULL AND KetQuaBuoiHoc IS NOT NULL AND TrangThaiThamDuGiaSu IS NOT NULL AND TrangThaiThamDuBenHoc IS NOT NULL AND LEN(LTRIM(RTRIM(ISNULL(NhanXet,N''))))>0)));
COMMIT;
GO
CREATE OR ALTER TRIGGER dbo.tr_LichHoc_TaoBuoi ON dbo.LichHoc AFTER INSERT AS
BEGIN
 SET NOCOUNT ON;
 INSERT dbo.BuoiHoc(Id,LichHocId,TieuDe,NhanXet,TrangThaiThamDu,GhiNhanLuc,NguoiGhiNhanId,TrangThaiThamDuGiaSu,TrangThaiThamDuBenHoc,KetQuaBuoiHoc,TrangThai,CapNhatLuc)
 SELECT NEWID(),Id,TieuDe,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'DuKien',SYSDATETIMEOFFSET() FROM inserted;
END;
GO
CREATE OR ALTER TRIGGER dbo.tr_BuoiHoc_SauGioKetThuc ON dbo.BuoiHoc AFTER INSERT,UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i JOIN dbo.LichHoc l ON l.Id=i.LichHocId JOIN dbo.LopHoc c ON c.Id=l.LopHocId WHERE i.TrangThai='DaHoc' AND (l.KetThucLuc>SYSDATETIMEOFFSET() OR i.NguoiGhiNhanId<>c.GiaSuId)) THROW 51118,N'Chỉ gia sư ghi hoàn tất sau giờ học.',1;
 IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON d.Id=i.Id WHERE i.LichHocId<>d.LichHocId OR i.PhienBan<>d.PhienBan+1) THROW 51119,N'Buổi học đã thay đổi hoặc sai phiên bản.',1;
END;
GO
CREATE OR ALTER TRIGGER dbo.tr_LichHoc_GiuLichSu ON dbo.LichHoc AFTER UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON d.Id=i.Id JOIN dbo.BuoiHoc b ON b.LichHocId=d.Id WHERE b.TrangThai IN('DangDienRa','DaHoc') AND (i.BatDauLuc<>d.BatDauLuc OR i.KetThucLuc<>d.KetThucLuc)) THROW 51120,N'Không đổi giờ buổi đã bắt đầu học.',1;
END;
GO
CREATE OR ALTER TRIGGER dbo.tr_BuoiHoc_LuuPhienBan ON dbo.BuoiHoc AFTER UPDATE AS
BEGIN
 SET NOCOUNT ON;
 INSERT dbo.LichSuGhiNhanBuoiHoc(BuoiHocId,PhienBan,TieuDe,KetQuaBuoiHoc,NoiDungGiangDay,NhanXet,TrangThaiThamDuGiaSu,TrangThaiThamDuBenHoc,NguoiGhiNhanId,GhiNhanLuc,NguoiSuaId,ThayDoiLuc)
 SELECT d.Id,d.PhienBan,d.TieuDe,d.KetQuaBuoiHoc,d.NoiDungGiangDay,d.NhanXet,d.TrangThaiThamDuGiaSu,d.TrangThaiThamDuBenHoc,d.NguoiGhiNhanId,d.GhiNhanLuc,COALESCE(i.NguoiGhiNhanId,i.NguoiThongBaoNghiId),i.CapNhatLuc FROM deleted d JOIN inserted i ON i.Id=d.Id WHERE d.KetQuaBuoiHoc IS NOT NULL AND d.GhiNhanLuc IS NOT NULL;
END;
GO
CREATE OR ALTER TRIGGER dbo.tr_BaiTap_Buoi ON dbo.BaiTapGiao AFTER INSERT,UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i LEFT JOIN deleted d ON d.Id=i.Id WHERE i.BuoiHocId IS NULL AND (d.Id IS NULL OR d.BuoiHocId IS NOT NULL)) THROW 51164,N'Bài mới phải gắn buổi học.',1;
 IF EXISTS(SELECT 1 FROM inserted i JOIN dbo.BuoiHoc b ON b.Id=i.BuoiHocId JOIN dbo.LichHoc l ON l.Id=b.LichHocId WHERE l.LopHocId<>i.LopHocId) THROW 51165,N'Buổi học không thuộc lớp.',1;
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_GhiNhanBuoiHoc
 @LichHocId uniqueidentifier,@GiaSuId uniqueidentifier,@KetQuaBuoiHoc varchar(32),@NhanXet nvarchar(max),
 @TrangThaiGiaSu varchar(32),@TrangThaiBenHoc varchar(32),@NoiDung nvarchar(max)=NULL,@RowVersionCu binary(8)=NULL,@CanHocBu bit=0
AS
BEGIN
 SET NOCOUNT ON;SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRAN;
 DECLARE @LopId uniqueidentifier,@Id uniqueidentifier,@Now datetimeoffset(0)=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00'),@Title nvarchar(256);
 SELECT @LopId=LopHocId FROM dbo.LichHoc WHERE Id=@LichHocId;
 IF NOT EXISTS(SELECT 1 FROM dbo.LopHoc WITH(UPDLOCK,HOLDLOCK) WHERE Id=@LopId AND GiaSuId=@GiaSuId) THROW 51146,N'Chỉ gia sư phụ trách được ghi nhận.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.LopHoc WHERE Id=@LopId AND TrangThai='DangHoatDong') THROW 51162,N'Lớp không còn hoạt động.',1;
 SET @Now=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
 SELECT @Title=TieuDe FROM dbo.LichHoc WITH(UPDLOCK,HOLDLOCK) WHERE Id=@LichHocId AND TrangThai='DaLenLich' AND KetThucLuc<=@Now;
 IF @Title IS NULL THROW 51147,N'Buổi đã hủy hoặc chưa qua giờ kết thúc.',1;
 IF @NhanXet IS NULL OR LEN(LTRIM(RTRIM(@NhanXet)))=0 OR LEN(@NhanXet)>2000 OR LEN(ISNULL(@NoiDung,N''))>10000 THROW 51148,N'Cần nhận xét hoặc lý do không diễn ra.',1;
 IF @KetQuaBuoiHoc NOT IN('DaDienRa','KhongDienRa') OR @TrangThaiGiaSu NOT IN('CoMat','VangCoBaoTruoc','VangKhongBaoTruoc') OR @TrangThaiBenHoc NOT IN('CoMat','VangCoBaoTruoc','VangKhongBaoTruoc')
 OR (@KetQuaBuoiHoc='DaDienRa' AND LEN(LTRIM(RTRIM(ISNULL(@NoiDung,N''))))=0)
 OR (@KetQuaBuoiHoc='KhongDienRa' AND @TrangThaiGiaSu='CoMat' AND @TrangThaiBenHoc='CoMat') THROW 51164,N'Kết quả, nội dung hoặc trạng thái tham dự không hợp lệ.',1;
 SELECT @Id=Id FROM dbo.BuoiHoc WITH(UPDLOCK,HOLDLOCK) WHERE LichHocId=@LichHocId;
 IF @Id IS NULL THROW 51149,N'Không có buổi học; hãy tải lại.',1;
 IF @KetQuaBuoiHoc='KhongDienRa' AND EXISTS(SELECT 1 FROM dbo.BaiTapGiao WITH(HOLDLOCK) WHERE BuoiHocId=@Id AND TrangThai='DaGiao')
    THROW 51164,N'Buổi đã có bài tập công bố. Hãy kiểm tra lại trước khi ghi nhận nghỉ.',1;
 BEGIN
  UPDATE dbo.BuoiHoc SET NguoiGhiNhanId=@GiaSuId,TieuDe=@Title,CanHocBu=CASE WHEN @KetQuaBuoiHoc='KhongDienRa' THEN @CanHocBu ELSE 0 END, TrangThai=CASE WHEN @KetQuaBuoiHoc='DaDienRa' THEN 'DaHoc' ELSE 'DaNghi' END,GhiNhanLuc=@Now,LyDoNghi=CASE WHEN @KetQuaBuoiHoc='KhongDienRa' THEN @NhanXet ELSE NULL END,NguoiThongBaoNghiId=CASE WHEN @KetQuaBuoiHoc='KhongDienRa' THEN @GiaSuId ELSE NULL END,ThongBaoNghiLuc=CASE WHEN @KetQuaBuoiHoc='KhongDienRa' THEN @Now ELSE NULL END, NoiDungGiangDay=@NoiDung,NhanXet=@NhanXet,TrangThaiThamDu=@TrangThaiBenHoc,TrangThaiThamDuGiaSu=@TrangThaiGiaSu,TrangThaiThamDuBenHoc=@TrangThaiBenHoc,KetQuaBuoiHoc=@KetQuaBuoiHoc,CapNhatLuc=@Now,PhienBan=PhienBan+1 WHERE Id=@Id AND RowVersion=@RowVersionCu;
  IF @@ROWCOUNT<>1 THROW 51150,N'Ghi nhận đã thay đổi, hãy tải lại trước khi sửa.',1;
 END;
 COMMIT;SELECT * FROM dbo.BuoiHoc WHERE Id=@Id;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK;THROW;END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_NopBaiTap
 @BaiTapGiaoId uniqueidentifier,@NguoiNopId uniqueidentifier,@MaThaoTac uniqueidentifier,@NoiDung nvarchar(max)=NULL
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 BEGIN TRY
  BEGIN TRANSACTION;
  DECLARE @LopId uniqueidentifier,@Lan int,@Id uniqueidentifier;
  SELECT @LopId=LopHocId FROM dbo.BaiTapGiao WITH(UPDLOCK,HOLDLOCK) WHERE Id=@BaiTapGiaoId;
  IF @LopId IS NULL THROW 51032,N'Bài giao không tồn tại.',1;
  IF NOT EXISTS(SELECT 1 FROM dbo.LopHoc c WITH(UPDLOCK,HOLDLOCK)
   WHERE c.Id=@LopId AND c.GiaSuId<>@NguoiNopId AND (c.BenHocId=@NguoiNopId OR EXISTS(
    SELECT 1 FROM dbo.ThanhVienLopHoc m WHERE m.LopHocId=c.Id AND m.TaiKhoanId=@NguoiNopId
    AND m.TrangThaiDuyet='DaDuyet' AND m.RoiLopLuc IS NULL AND m.MucQuyen='ChinhSua' AND m.ChoPhepNopBai=1 AND EXISTS(SELECT 1 FROM dbo.LienKetPhuHuynhHocSinh lk WITH(HOLDLOCK) WHERE lk.Id=m.LienKetId AND lk.TrangThai='DaLienKet' AND lk.KetThucLuc IS NULL))))
   THROW 51160,N'Không có quyền nộp bài trong lớp.',1;
  IF NOT EXISTS(SELECT 1 FROM dbo.LopHoc WHERE Id=@LopId AND TrangThai='DangHoatDong') THROW 51162,N'Lớp không còn hoạt động.',1;
  IF NOT EXISTS(SELECT 1 FROM dbo.BaiTapGiao WHERE Id=@BaiTapGiaoId AND TrangThai='DaGiao') THROW 51164,N'Bài tập chưa được giao.',1;
  IF @MaThaoTac IS NULL OR @MaThaoTac='00000000-0000-0000-0000-000000000000' OR LEN(ISNULL(@NoiDung,N''))>10000 THROW 51164,N'Mã thao tác hoặc nội dung bài làm không hợp lệ.',1;
  SELECT @Id=Id FROM dbo.BaiTapNop WHERE NguoiNopId=@NguoiNopId AND MaThaoTac=@MaThaoTac;
  IF @Id IS NOT NULL
  BEGIN
   IF NOT EXISTS(SELECT 1 FROM dbo.BaiTapNop WHERE Id=@Id AND BaiTapGiaoId=@BaiTapGiaoId AND ISNULL(NoiDung,N'')=ISNULL(@NoiDung,N'')) THROW 51033,N'Mã thao tác đã dùng với dữ liệu khác.',1;
   COMMIT; SELECT * FROM dbo.BaiTapNop WHERE Id=@Id; RETURN;
  END;
  IF EXISTS(SELECT 1 FROM dbo.BaiTapNop n JOIN dbo.KetQuaChamBai k ON k.BaiTapNopId=n.Id WHERE n.BaiTapGiaoId=@BaiTapGiaoId)
    THROW 51034,N'Bài đã chấm; không nhận lần nộp mới.',1;
  SELECT @Lan=ISNULL(MAX(LanNop),0)+1 FROM dbo.BaiTapNop WHERE BaiTapGiaoId=@BaiTapGiaoId;
  SET @Id=NEWID();
  INSERT dbo.BaiTapNop(Id,BaiTapGiaoId,NguoiNopId,NoiDung,MaThaoTac,LanNop) VALUES(@Id,@BaiTapGiaoId,@NguoiNopId,@NoiDung,@MaThaoTac,@Lan);
  COMMIT; SELECT * FROM dbo.BaiTapNop WHERE Id=@Id;
 END TRY
 BEGIN CATCH
  IF XACT_STATE()<>0 ROLLBACK; THROW;
 END CATCH;
END;
GO
IF DATABASE_PRINCIPAL_ID('KLTN_App') IS NOT NULL
BEGIN
 GRANT SELECT,INSERT,UPDATE ON dbo.LienKetPhuHuynhHocSinh TO KLTN_App;
 GRANT SELECT,INSERT ON dbo.LuotDangNhuCau TO KLTN_App;
 GRANT SELECT,INSERT ON dbo.LichSuDieuChinhLich TO KLTN_App;
END;
GO


GO

GO

/* Đánh giá, báo cáo và quản trị.  */

SET XACT_ABORT ON;
BEGIN TRANSACTION;
IF COL_LENGTH(N'dbo.NhatKyQuanTri',N'ChiTiet') IS NULL
    ALTER TABLE dbo.NhatKyQuanTri ADD ChiTiet nvarchar(4000) NULL;
IF EXISTS(SELECT 1 FROM sys.check_constraints WHERE name='CK_ThongBao_FullVersion')
 ALTER TABLE dbo.ThongBao DROP CONSTRAINT CK_ThongBao_FullVersion;
ALTER TABLE dbo.ThongBao WITH CHECK ADD CONSTRAINT CK_ThongBao_FullVersion CHECK(LoaiThongBao IN('KetNoi','LichHoc','BaiTap','ThanhVien','NhacViec','QuanTri','HoSo','LoiMoiLop','LienKetTaiKhoan','NhuCau','PhanHoi','DanhGiaDoiTac','BaoCao','KiemDuyet','TaiKhoan'));
IF COL_LENGTH('dbo.MonHoc','RowVersion') IS NULL
 ALTER TABLE dbo.MonHoc ADD RowVersion rowversion NOT NULL;

IF OBJECT_ID('dbo.DotPhanHoi','U') IS NULL
CREATE TABLE dbo.DotPhanHoi (
 Id uniqueidentifier NOT NULL PRIMARY KEY,
 LopHocId uniqueidentifier NOT NULL REFERENCES dbo.LopHoc(Id),
 Ten nvarchar(100) NOT NULL,
 TuNgay datetimeoffset NOT NULL,
 DenNgay datetimeoffset NOT NULL,
 HanGui datetimeoffset NOT NULL,
 NguoiTaoId uniqueidentifier NOT NULL REFERENCES dbo.AspNetUsers(Id),
 TrangThai nvarchar(32) NOT NULL,
 RowVersion rowversion NOT NULL,
 CONSTRAINT CK_DotPhanHoi_ThoiGian CHECK(TuNgay<DenNgay AND HanGui>=DenNgay),
 CONSTRAINT CK_DotPhanHoi_TrangThai CHECK(TrangThai IN ('DangMo','DaDong')),
 CONSTRAINT UQ_DotPhanHoi_Khoang UNIQUE(LopHocId,TuNgay,DenNgay)
);
IF COL_LENGTH('dbo.PhieuDanhGia','DotPhanHoiId') IS NULL
 ALTER TABLE dbo.PhieuDanhGia ADD DotPhanHoiId uniqueidentifier NULL REFERENCES dbo.DotPhanHoi(Id);
GO
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID('dbo.PhieuDanhGia') AND name='UX_Phieu_Dot_Nguoi')
 CREATE UNIQUE INDEX UX_Phieu_Dot_Nguoi ON dbo.PhieuDanhGia(DotPhanHoiId,NguoiGuiId) WHERE DotPhanHoiId IS NOT NULL;

IF OBJECT_ID('dbo.LichSuPhanHoi','U') IS NULL
CREATE TABLE dbo.LichSuPhanHoi (
 Id uniqueidentifier NOT NULL PRIMARY KEY,
 PhieuDanhGiaId uniqueidentifier NOT NULL REFERENCES dbo.PhieuDanhGia(Id),
 NoiDung nvarchar(max) NOT NULL, MucDoHaiLong int NULL,
 NguoiSuaId uniqueidentifier NOT NULL REFERENCES dbo.AspNetUsers(Id),
 ThayDoiLuc datetimeoffset NOT NULL,
 CONSTRAINT CK_LichSuPhanHoi_HaiLong CHECK(MucDoHaiLong BETWEEN 1 AND 5)
);
IF OBJECT_ID('dbo.QuyetDinhSauPhanHoi','U') IS NULL
CREATE TABLE dbo.QuyetDinhSauPhanHoi (
 Id uniqueidentifier NOT NULL PRIMARY KEY,
 DotPhanHoiId uniqueidentifier NOT NULL REFERENCES dbo.DotPhanHoi(Id),
 NguoiQuyetDinhId uniqueidentifier NOT NULL REFERENCES dbo.AspNetUsers(Id),
 QuyetDinh nvarchar(16) NOT NULL,
 GhiChu nvarchar(2000) NULL, TaoLuc datetimeoffset NOT NULL, RowVersion rowversion NOT NULL,
 CONSTRAINT UQ_QuyetDinh_Dot_Nguoi UNIQUE(DotPhanHoiId,NguoiQuyetDinhId),
 CONSTRAINT CK_QuyetDinh_GiaTri CHECK(QuyetDinh IN ('TiepTuc','DieuChinh','Dung'))
);
IF OBJECT_ID('dbo.DanhGiaDoiTac','U') IS NULL
CREATE TABLE dbo.DanhGiaDoiTac (
 Id uniqueidentifier NOT NULL PRIMARY KEY,
 LopHocId uniqueidentifier NOT NULL REFERENCES dbo.LopHoc(Id),
 NguoiGuiId uniqueidentifier NOT NULL REFERENCES dbo.AspNetUsers(Id),
 NguoiNhanId uniqueidentifier NOT NULL REFERENCES dbo.AspNetUsers(Id),
 SoSao int NOT NULL, NhanXet nvarchar(2000) NOT NULL, GuiLuc datetimeoffset NOT NULL,
 PhanHoi nvarchar(2000) NULL, PhanHoiLuc datetimeoffset NULL, RowVersion rowversion NOT NULL,
 CONSTRAINT UQ_DanhGia_Lop_Nguoi UNIQUE(LopHocId,NguoiGuiId,NguoiNhanId),
 CONSTRAINT CK_DanhGia_Sao CHECK(SoSao BETWEEN 1 AND 5),
 CONSTRAINT CK_DanhGia_DoiTac CHECK(NguoiGuiId<>NguoiNhanId AND LEN(LTRIM(RTRIM(NhanXet))) BETWEEN 10 AND 2000)
);
IF OBJECT_ID('dbo.LichSuDanhGiaDoiTac','U') IS NULL
CREATE TABLE dbo.LichSuDanhGiaDoiTac (
 Id uniqueidentifier NOT NULL PRIMARY KEY,
 DanhGiaId uniqueidentifier NOT NULL REFERENCES dbo.DanhGiaDoiTac(Id),
 SoSao int NOT NULL, NhanXet nvarchar(2000) NOT NULL, PhanHoi nvarchar(2000) NULL,
 NguoiSuaId uniqueidentifier NOT NULL REFERENCES dbo.AspNetUsers(Id), ThayDoiLuc datetimeoffset NOT NULL
);

IF COL_LENGTH('dbo.BaoCaoViPham','GuiLuc') IS NULL
 ALTER TABLE dbo.BaoCaoViPham ADD GuiLuc datetimeoffset NOT NULL CONSTRAINT DF_BaoCao_GuiLuc DEFAULT(SYSDATETIMEOFFSET());
IF COL_LENGTH('dbo.BaoCaoViPham','NguoiBiBaoCaoId') IS NULL
 ALTER TABLE dbo.BaoCaoViPham ADD NguoiBiBaoCaoId uniqueidentifier NULL REFERENCES dbo.AspNetUsers(Id);
IF COL_LENGTH('dbo.BaoCaoViPham','KetQua') IS NULL
 ALTER TABLE dbo.BaoCaoViPham ADD KetQua varchar(16) NULL;
IF COL_LENGTH('dbo.BaoCaoViPham','MaThaoTac') IS NULL
 ALTER TABLE dbo.BaoCaoViPham ADD MaThaoTac uniqueidentifier NOT NULL CONSTRAINT DF_BaoCao_MaThaoTac DEFAULT(NEWID());
IF COL_LENGTH('dbo.BaoCaoViPham','BanChup') IS NULL
 ALTER TABLE dbo.BaoCaoViPham ADD BanChup nvarchar(max) NOT NULL CONSTRAINT DF_BaoCao_BanChup DEFAULT(N'');
GO
IF EXISTS(SELECT 1 FROM sys.check_constraints WHERE name='CK_BaoCaoViPham_1')
 ALTER TABLE dbo.BaoCaoViPham DROP CONSTRAINT CK_BaoCaoViPham_1;
ALTER TABLE dbo.BaoCaoViPham ADD CONSTRAINT CK_BaoCaoViPham_1 CHECK(LoaiDoiTuong IN ('TaiKhoan','HoSoGiaSu','NhuCauHoc','LopHoc','TinNhan','DanhGiaDoiTac'));
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID('dbo.BaoCaoViPham') AND name='UX_BaoCao_MaThaoTac')
 CREATE UNIQUE INDEX UX_BaoCao_MaThaoTac ON dbo.BaoCaoViPham(NguoiBaoCaoId,MaThaoTac);
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID('dbo.BaoCaoViPham') AND name='UX_BaoCao_DangXuLy')
 CREATE UNIQUE INDEX UX_BaoCao_DangXuLy ON dbo.BaoCaoViPham(NguoiBaoCaoId,LoaiDoiTuong,DoiTuongId) WHERE TrangThai<>'DaXuLy';
IF NOT EXISTS(SELECT 1 FROM sys.check_constraints WHERE name='CK_BaoCao_KetQua')
 ALTER TABLE dbo.BaoCaoViPham ADD CONSTRAINT CK_BaoCao_KetQua CHECK(KetQua IS NULL OR KetQua IN ('XuLy','BacBo'));

IF OBJECT_ID('dbo.LichSuXuLyBaoCao','U') IS NULL
CREATE TABLE dbo.LichSuXuLyBaoCao (
 Id uniqueidentifier NOT NULL PRIMARY KEY,
 BaoCaoId uniqueidentifier NOT NULL REFERENCES dbo.BaoCaoViPham(Id),
 NguoiThucHienId uniqueidentifier NOT NULL REFERENCES dbo.AspNetUsers(Id),
 HanhDong nvarchar(32) NOT NULL, NoiDung nvarchar(2000) NOT NULL, TaoLuc datetimeoffset NOT NULL
);
IF OBJECT_ID('dbo.BienPhapQuanTri','U') IS NULL
CREATE TABLE dbo.BienPhapQuanTri (
 Id uniqueidentifier NOT NULL PRIMARY KEY,
 NguonBienPhapId uniqueidentifier NULL REFERENCES dbo.BienPhapQuanTri(Id),
 LoaiDoiTuong nvarchar(32) NOT NULL, DoiTuongId uniqueidentifier NOT NULL,
 Loai nvarchar(32) NOT NULL, LyDo nvarchar(2000) NOT NULL,
 BaoCaoId uniqueidentifier NULL REFERENCES dbo.BaoCaoViPham(Id),
 NguoiApDungId uniqueidentifier NOT NULL REFERENCES dbo.AspNetUsers(Id), ApDungLuc datetimeoffset NOT NULL,
 NguoiGoId uniqueidentifier NULL REFERENCES dbo.AspNetUsers(Id), GoLuc datetimeoffset NULL,
 LyDoGo nvarchar(2000) NULL, RowVersion rowversion NOT NULL,
 CONSTRAINT CK_BienPhap_Loai CHECK(Loai IN ('KhoaTaiKhoan','AnNoiDung','TamDungLop')),
 CONSTRAINT CK_BienPhap_Go CHECK((GoLuc IS NULL AND NguoiGoId IS NULL AND LyDoGo IS NULL) OR (GoLuc IS NOT NULL AND NguoiGoId IS NOT NULL AND LEN(LTRIM(RTRIM(LyDoGo)))>0))
);
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID('dbo.BienPhapQuanTri') AND name='IX_BienPhap_HieuLuc')
 CREATE INDEX IX_BienPhap_HieuLuc ON dbo.BienPhapQuanTri(LoaiDoiTuong,DoiTuongId,GoLuc);

IF EXISTS(SELECT 1 FROM sys.check_constraints WHERE name='CK_LopHoc_5')
 ALTER TABLE dbo.LopHoc DROP CONSTRAINT CK_LopHoc_5;
ALTER TABLE dbo.LopHoc ADD CONSTRAINT CK_LopHoc_5 CHECK(TrangThai IN ('DangHoatDong','DaHuy','DaKetThuc','TamDung'));

INSERT dbo.AspNetUserClaims(UserId,ClaimType,ClaimValue)
SELECT ur.UserId,'EduConnect.AdminPermission',p.Quyen
FROM dbo.AspNetUserRoles ur JOIN dbo.AspNetRoles r ON r.Id=ur.RoleId
CROSS JOIN (VALUES('DuyetHoSo'),('XuLyBaoCao'),('QuanLyTaiKhoan'),('QuanLyQuyen'),('XemNhatKy'),('QuanLyDanhMuc')) p(Quyen)
WHERE r.Name='QuanTri' AND NOT EXISTS(SELECT 1 FROM dbo.AspNetUserClaims c WHERE c.UserId=ur.UserId AND c.ClaimType='EduConnect.AdminConfigured');
INSERT dbo.AspNetUserClaims(UserId,ClaimType,ClaimValue)
SELECT ur.UserId,'EduConnect.AdminConfigured','true'
FROM dbo.AspNetUserRoles ur JOIN dbo.AspNetRoles r ON r.Id=ur.RoleId
WHERE r.Name='QuanTri' AND NOT EXISTS(SELECT 1 FROM dbo.AspNetUserClaims c WHERE c.UserId=ur.UserId AND c.ClaimType='EduConnect.AdminConfigured');

IF DATABASE_PRINCIPAL_ID('KLTN_App') IS NOT NULL
BEGIN
 GRANT SELECT,INSERT,UPDATE ON dbo.DotPhanHoi TO KLTN_App;
 GRANT SELECT,INSERT,UPDATE ON dbo.PhieuDanhGia TO KLTN_App;
 GRANT SELECT,INSERT ON dbo.LichSuPhanHoi TO KLTN_App;
 GRANT SELECT,INSERT,UPDATE ON dbo.QuyetDinhSauPhanHoi TO KLTN_App;
 GRANT SELECT,INSERT,UPDATE ON dbo.DanhGiaDoiTac TO KLTN_App;
 GRANT SELECT,INSERT ON dbo.LichSuDanhGiaDoiTac TO KLTN_App;
 GRANT SELECT,INSERT,UPDATE ON dbo.BaoCaoViPham TO KLTN_App;
 GRANT SELECT,INSERT ON dbo.LichSuXuLyBaoCao TO KLTN_App;
 GRANT SELECT,INSERT,UPDATE ON dbo.BienPhapQuanTri TO KLTN_App;
 GRANT SELECT,INSERT ON dbo.NhatKyQuanTri TO KLTN_App;
 DENY UPDATE,DELETE ON dbo.NhatKyQuanTri TO KLTN_App;
 DENY UPDATE,DELETE ON dbo.LichSuPhanHoi TO KLTN_App;
 DENY UPDATE,DELETE ON dbo.LichSuDanhGiaDoiTac TO KLTN_App;
 DENY UPDATE,DELETE ON dbo.LichSuXuLyBaoCao TO KLTN_App;
END;
COMMIT;
GO
CREATE OR ALTER TRIGGER dbo.tr_KetNoi_TaiKhoanHoatDong ON dbo.YeuCauKetNoiLopHoc AFTER INSERT,UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i WHERE i.TrangThai IN ('ChoGiaSu','ChoBenHoc','DaChapNhan')
   AND EXISTS(SELECT 1 FROM dbo.AspNetUsers u WHERE u.Id IN(i.GiaSuId,i.BenHocId) AND u.TrangThai<>'HoatDong'))
   THROW 51150,N'Tài khoản đối tác đã bị khóa. Yêu cầu không thể tiếp tục.',1;
END;
GO

-- 15. Nhật ký an toàn AAA
SET XACT_ABORT ON;
GO
BEGIN TRANSACTION;
IF OBJECT_ID(N'dbo.NhatKyAnToan', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.NhatKyAnToan
    (
        Id uniqueidentifier NOT NULL CONSTRAINT PK_NhatKyAnToan PRIMARY KEY,
        ThoiDiem datetimeoffset NOT NULL,
        Nhom varchar(32) NOT NULL,
        SuKien nvarchar(160) NOT NULL,
        KetQua varchar(16) NOT NULL,
        TaiKhoanId uniqueidentifier NULL,
        TaiKhoanDichId uniqueidentifier NULL,
        DinhDanhBam varchar(64) NULL,
        DiaChiIp varchar(45) NOT NULL,
        DuongDan nvarchar(512) NOT NULL,
        PhuongThuc varchar(16) NOT NULL,
        MaYeuCau nvarchar(128) NOT NULL,
        LyDo nvarchar(100) NOT NULL,
        DoiTuongId varchar(64) NULL,
        CONSTRAINT FK_NhatKyAnToan_NguoiThucHien FOREIGN KEY(TaiKhoanId) REFERENCES dbo.AspNetUsers(Id),
        CONSTRAINT FK_NhatKyAnToan_TaiKhoanDich FOREIGN KEY(TaiKhoanDichId) REFERENCES dbo.AspNetUsers(Id),
        CONSTRAINT CK_NhatKyAnToan_Nhom CHECK(Nhom IN ('Authentication','Authorization','Accounting')),
        CONSTRAINT CK_NhatKyAnToan_KetQua CHECK(KetQua IN ('ThanhCong','ThatBai','TuChoi'))
    );
    CREATE INDEX IX_NhatKyAnToan_ThoiDiem_Id ON dbo.NhatKyAnToan(ThoiDiem,Id);
    CREATE INDEX IX_NhatKyAnToan_TaiKhoanId_ThoiDiem ON dbo.NhatKyAnToan(TaiKhoanId,ThoiDiem);
    CREATE INDEX IX_NhatKyAnToan_Nhom_ThoiDiem ON dbo.NhatKyAnToan(Nhom,ThoiDiem);
END;
IF DATABASE_PRINCIPAL_ID('KLTN_App') IS NOT NULL
BEGIN
    GRANT SELECT, INSERT ON dbo.NhatKyAnToan TO KLTN_App;
    DENY UPDATE, DELETE ON dbo.NhatKyAnToan TO KLTN_App;
END;
COMMIT;
GO

SET XACT_ABORT ON;
BEGIN TRANSACTION;
IF COL_LENGTH('dbo.HoSoGiaSu','MinhChungTrinhDoId') IS NULL
    ALTER TABLE dbo.HoSoGiaSu ADD MinhChungTrinhDoId uniqueidentifier NULL, MinhChungKinhNghiemId uniqueidentifier NULL;
IF COL_LENGTH('dbo.HoSoGiaSuMonDay','MinhChungId') IS NULL
    ALTER TABLE dbo.HoSoGiaSuMonDay ADD MinhChungId uniqueidentifier NULL;
GO
IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name='FK_HoSo_MinhChungTrinhDo')
    ALTER TABLE dbo.HoSoGiaSu WITH CHECK ADD CONSTRAINT FK_HoSo_MinhChungTrinhDo FOREIGN KEY(MinhChungTrinhDoId) REFERENCES dbo.TepDinhKem(Id);
IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name='FK_HoSo_MinhChungKinhNghiem')
    ALTER TABLE dbo.HoSoGiaSu WITH CHECK ADD CONSTRAINT FK_HoSo_MinhChungKinhNghiem FOREIGN KEY(MinhChungKinhNghiemId) REFERENCES dbo.TepDinhKem(Id);
IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name='FK_MonDay_MinhChung')
    ALTER TABLE dbo.HoSoGiaSuMonDay WITH CHECK ADD CONSTRAINT FK_MonDay_MinhChung FOREIGN KEY(MinhChungId) REFERENCES dbo.TepDinhKem(Id);
COMMIT;
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
SET XACT_ABORT ON;
BEGIN TRAN;
ALTER TABLE dbo.YeuCauKetNoiLopHoc ALTER COLUMN LoiNhan nvarchar(2000) NULL;
ALTER TABLE dbo.YeuCauKetNoiLopHoc DROP CONSTRAINT [CK_YeuCauKetNoiLopHoc_13];
ALTER TABLE dbo.YeuCauKetNoiLopHoc WITH CHECK ADD CONSTRAINT [CK_YeuCauKetNoiLopHoc_13] CHECK ([NguoiDeXuatId] IS NULL OR [NguoiDeXuatId] IN ([GiaSuId],[BenHocId]));
ALTER TABLE dbo.YeuCauKetNoiLopHoc DROP CONSTRAINT [CK_YeuCauKetNoiLopHoc_15];
ALTER TABLE dbo.YeuCauKetNoiLopHoc WITH CHECK ADD CONSTRAINT [CK_YeuCauKetNoiLopHoc_15] CHECK ([TrangThai] NOT IN ('ChoBenHoc','DaChapNhan') OR ([NguoiDeXuatId] IN ([GiaSuId],[BenHocId]) AND [NguoiDeXuatId] IS NOT NULL AND [TenLopDuKien] IS NOT NULL AND LEN(LTRIM(RTRIM([TenLopDuKien])))>0 AND [MonHocId] IS NOT NULL AND [MucTieu] IS NOT NULL AND [SoBuoiTuan] IS NOT NULL AND [ThoiLuongPhut] IS NOT NULL AND [BatDauHocLuc] IS NOT NULL AND [HinhThucHoc] IS NOT NULL AND [HocPhi] IS NOT NULL AND [DonViHocPhi] IS NOT NULL));
ALTER TABLE dbo.YeuCauKetNoiLopHoc DROP CONSTRAINT [CK_YeuCauKetNoiLopHoc_16];
ALTER TABLE dbo.YeuCauKetNoiLopHoc WITH CHECK ADD CONSTRAINT [CK_YeuCauKetNoiLopHoc_16] CHECK ([NguoiGuiId]<>[BenHocId] OR [NguoiDeXuatId]=[BenHocId] OR ([LoiNhan] IS NOT NULL AND LEN(LTRIM(RTRIM([LoiNhan])))>0));
COMMIT;
GO
CREATE OR ALTER TRIGGER dbo.tr_KetNoi_LienHeChapNhan ON dbo.YeuCauKetNoiLopHoc AFTER INSERT,UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i JOIN dbo.YeuCauLienHe h ON h.Id=i.LienHeId WHERE h.TrangThai<>'ChapNhan' OR h.GiaSuId<>i.GiaSuId OR h.BenHocId<>i.BenHocId)
 THROW 51113,N'Kết nối phải có liên hệ đã chấp nhận của đúng hai bên.',1;
 IF EXISTS(SELECT 1 FROM inserted i JOIN dbo.NhuCauHoc n ON n.Id=i.NhuCauId WHERE n.ChuSoHuuId<>i.BenHocId OR n.LoaiNhuCau<>'TimGiaSu')
 THROW 51114,N'Nhu cầu gắn yêu cầu kết nối phải thuộc bên học.',1;
 IF EXISTS(SELECT 1 FROM inserted i WHERE i.TrangThai='ChoGiaSu' AND (i.NguoiGuiId<>i.BenHocId OR (i.NguoiDeXuatId IS NOT NULL AND i.NguoiDeXuatId<>i.BenHocId)))
 THROW 51115,N'Chờ gia sư là yêu cầu ban đầu của bên học, chưa có đề xuất.',1;
 IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON d.Id=i.Id WHERE d.TrangThai IN ('DaChapNhan','TuChoi','DaRut','HetHan','NhuCauDaKetNoi'))
 THROW 51116,N'Yêu cầu đã đóng không được sửa hoặc chuyển trạng thái lại.',1;
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_GuiDeXuatLop
 @LienHeId uniqueidentifier,@GiaSuId uniqueidentifier,@TenLop nvarchar(256),@MonHocId int,@MucTieu nvarchar(256),
 @SoBuoiTuan int,@ThoiLuongPhut int,@BatDauHocLuc datetimeoffset(0),@HinhThucHoc varchar(32),
 @HocPhi decimal(18,2),@DonViHocPhi varchar(16),@KhungGioJson nvarchar(max),
 @DiaDiem nvarchar(256)=NULL,@NhuCauId uniqueidentifier=NULL,@YeuCauId uniqueidentifier=NULL,@RowVersionCu binary(8)=NULL,@NguoiThucHienId uniqueidentifier=NULL,@LoiNhan nvarchar(2000)=NULL
AS
BEGIN
 SET NOCOUNT ON;SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRAN;
 DECLARE @BenHocId uniqueidentifier,@Now datetimeoffset(0)=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
 SELECT @BenHocId=BenHocId FROM dbo.YeuCauLienHe WITH(UPDLOCK,HOLDLOCK) WHERE Id=@LienHeId AND GiaSuId=@GiaSuId AND TrangThai='ChapNhan';
 SET @Now=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
 IF @BenHocId IS NULL THROW 51133,N'Liên hệ chưa được chấp nhận.',1;
 SET @NguoiThucHienId=COALESCE(@NguoiThucHienId,@GiaSuId);
 IF @NguoiThucHienId NOT IN(@GiaSuId,@BenHocId) THROW 51140,N'Không có quyền gửi đề xuất.',1;
 DECLARE @Cho varchar(32)=CASE WHEN @NguoiThucHienId=@GiaSuId THEN 'ChoBenHoc' ELSE 'ChoGiaSu' END;
 IF EXISTS(SELECT 1 FROM dbo.AspNetUsers WITH(UPDLOCK,HOLDLOCK) WHERE Id IN(@GiaSuId,@BenHocId) AND TrangThai<>'HoatDong') THROW 51140,N'Tài khoản hiện không hoạt động.',1;
 IF EXISTS(SELECT 1 FROM dbo.LopHoc WITH(UPDLOCK,HOLDLOCK) WHERE GiaSuId=@GiaSuId AND BenHocId=@BenHocId AND TrangThai='DangHoatDong') THROW 51138,N'Hai bên đã có lớp đang hoạt động.',1;
 IF @BatDauHocLuc<=@Now THROW 51137,N'Ngày bắt đầu phải ở tương lai.',1;
 IF @HocPhi<>ROUND(@HocPhi,0) THROW 51137,N'Học phí phải là số VND nguyên không âm.',1;
 IF @HinhThucHoc NOT IN('TrucTuyen','TrucTiep') OR (@HinhThucHoc='TrucTiep' AND NULLIF(LTRIM(RTRIM(@DiaDiem)),N'') IS NULL) THROW 51137,N'Chọn hình thức và địa điểm học hợp lệ.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.HoSoGiaSu h JOIN dbo.HoSoGiaSuMonDay m ON m.HoSoGiaSuId=h.Id WHERE h.GiaSuId=@GiaSuId AND m.MonHocId=@MonHocId) THROW 51134,N'Môn học chưa đăng ký trong hồ sơ gia sư.',1;
 IF @NhuCauId IS NOT NULL AND NOT EXISTS(SELECT 1 FROM dbo.NhuCauHoc n WITH(UPDLOCK,HOLDLOCK) WHERE n.Id=@NhuCauId AND n.ChuSoHuuId=@BenHocId AND n.TrangThai='DangMo' AND (n.MonHocId=@MonHocId OR EXISTS(SELECT 1 FROM dbo.NhuCauMonHoc m WHERE m.NhuCauId=n.Id AND m.MonHocId=@MonHocId))) THROW 51131,N'Môn đề xuất không thuộc nhu cầu học đang mở.',1;
 IF ISJSON(@KhungGioJson)<>1 THROW 51135,N'Lịch đề xuất phải là danh sách khung giờ hợp lệ.',1;
 DECLARE @Slots TABLE(Thu tinyint NOT NULL,BatDau time(0) NOT NULL,KetThuc time(0) NOT NULL);
 INSERT @Slots SELECT ThuTrongTuan,GioBatDau,GioKetThuc FROM OPENJSON(@KhungGioJson) WITH(ThuTrongTuan tinyint,GioBatDau time(0),GioKetThuc time(0));
 IF NOT EXISTS(SELECT 1 FROM @Slots) OR EXISTS(SELECT 1 FROM @Slots WHERE Thu>6 OR BatDau>=KetThuc OR DATEDIFF(second,BatDau,KetThuc)<>@ThoiLuongPhut*60) OR (SELECT COUNT(*) FROM @Slots)<>@SoBuoiTuan THROW 51136,N'Số khung giờ, thời lượng hoặc thứ chưa hợp lệ.',1;
 IF @HocPhi IS NULL OR @HocPhi<0 OR @DonViHocPhi IS NULL OR @DonViHocPhi NOT IN ('VND/Gio','VND/Buoi') OR @SoBuoiTuan NOT BETWEEN 1 AND 7 OR @ThoiLuongPhut NOT BETWEEN 1 AND 480 OR @TenLop IS NULL OR LEN(LTRIM(RTRIM(@TenLop)))=0 THROW 51137,N'Điều kiện lớp hoặc học phí chưa hợp lệ.',1;
 IF @YeuCauId IS NULL
 BEGIN
  IF EXISTS(SELECT 1 FROM dbo.YeuCauKetNoiLopHoc WHERE LienHeId=@LienHeId AND TrangThai IN ('ChoGiaSu','ChoBenHoc') AND HetHanLuc>@Now) THROW 51138,N'Đang có yêu cầu chờ; phản hồi trên yêu cầu đó.',1;
  SET @YeuCauId=NEWID();
  INSERT dbo.YeuCauKetNoiLopHoc(Id,GiaSuId,BenHocId,NguoiGuiId,NhuCauId,TrangThai,GuiLuc,HetHanLuc,TenLopDuKien,MonHocId,MucTieu,SoBuoiTuan,ThoiLuongPhut,BatDauHocLuc,HinhThucHoc,DiaDiem,HocPhi,DonViHocPhi,LienHeId,NguoiDeXuatId,DeXuatLuc)
  VALUES(@YeuCauId,@GiaSuId,@BenHocId,@NguoiThucHienId,@NhuCauId,@Cho,@Now,DATEADD(hour,72,@Now),@TenLop,@MonHocId,@MucTieu,@SoBuoiTuan,@ThoiLuongPhut,@BatDauHocLuc,@HinhThucHoc,@DiaDiem,@HocPhi,@DonViHocPhi,@LienHeId,@NguoiThucHienId,@Now);
 END
 ELSE
 BEGIN
  DECLARE @LockedId uniqueidentifier;
  SELECT @LockedId=Id FROM dbo.YeuCauKetNoiLopHoc WITH(UPDLOCK,HOLDLOCK) WHERE Id=@YeuCauId;
  SET @Now=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
  UPDATE dbo.YeuCauKetNoiLopHoc SET TrangThai=@Cho,NhuCauId=@NhuCauId,TenLopDuKien=@TenLop,MonHocId=@MonHocId,MucTieu=@MucTieu,SoBuoiTuan=@SoBuoiTuan,ThoiLuongPhut=@ThoiLuongPhut,BatDauHocLuc=@BatDauHocLuc,HinhThucHoc=@HinhThucHoc,DiaDiem=@DiaDiem,HocPhi=@HocPhi,DonViHocPhi=@DonViHocPhi,NguoiDeXuatId=@NguoiThucHienId,DeXuatLuc=@Now,HetHanLuc=DATEADD(hour,72,@Now)
  WHERE Id=@YeuCauId AND LienHeId=@LienHeId AND GiaSuId=@GiaSuId AND (NguoiDeXuatId=@NguoiThucHienId OR NguoiDeXuatId IS NULL) AND TrangThai IN ('ChoGiaSu','ChoBenHoc') AND HetHanLuc>@Now AND RowVersion=@RowVersionCu;
  IF @@ROWCOUNT<>1 THROW 51139,N'Yêu cầu đã đổi phiên bản, hết hạn hoặc không thuộc gia sư.',1;
 END;
 UPDATE dbo.YeuCauKetNoiLopHoc SET LoiNhan=@LoiNhan WHERE Id=@YeuCauId;
 DELETE dbo.KhungGioDeXuat WHERE YeuCauKetNoiId=@YeuCauId;
 INSERT dbo.KhungGioDeXuat(YeuCauKetNoiId,ThuTrongTuan,GioBatDau,GioKetThuc) SELECT @YeuCauId,Thu,BatDau,KetThuc FROM @Slots;
 COMMIT;SELECT * FROM dbo.YeuCauKetNoiLopHoc WHERE Id=@YeuCauId;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK;THROW;END CATCH;
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_ChapNhanDeXuatTaoLop
 @YeuCauId uniqueidentifier,@BenHocId uniqueidentifier,@RowVersionCu binary(8),@NguoiThucHienId uniqueidentifier=NULL
AS
BEGIN
 SET NOCOUNT ON;SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRAN;
 DECLARE @GiaSuId uniqueidentifier,@LienHeId uniqueidentifier,@Lock uniqueidentifier,@TrangThai varchar(32),@NhuCauId uniqueidentifier,@LopId uniqueidentifier,@Now datetimeoffset(0)=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
 SELECT @GiaSuId=GiaSuId,@LienHeId=LienHeId FROM dbo.YeuCauKetNoiLopHoc WHERE Id=@YeuCauId AND BenHocId=@BenHocId;
 IF @GiaSuId IS NULL THROW 51151,N'Yêu cầu không thuộc bên học.',1;
 SET @NguoiThucHienId=COALESCE(@NguoiThucHienId,@BenHocId);
 IF @NguoiThucHienId NOT IN(@GiaSuId,@BenHocId) THROW 51140,N'Không có quyền xác nhận đề xuất.',1;
 DECLARE @First uniqueidentifier=CASE WHEN @GiaSuId<@BenHocId THEN @GiaSuId ELSE @BenHocId END,@Second uniqueidentifier=CASE WHEN @GiaSuId<@BenHocId THEN @BenHocId ELSE @GiaSuId END;
 SELECT @Lock=Id FROM dbo.NguoiThamGia WITH(UPDLOCK,HOLDLOCK) WHERE Id=@First;
 SELECT @Lock=Id FROM dbo.NguoiThamGia WITH(UPDLOCK,HOLDLOCK) WHERE Id=@Second;
 SELECT @Lock=Id FROM dbo.YeuCauLienHe WITH(UPDLOCK,HOLDLOCK) WHERE Id=@LienHeId AND TrangThai='ChapNhan';
 SELECT @TrangThai=TrangThai,@NhuCauId=NhuCauId FROM dbo.YeuCauKetNoiLopHoc WITH(UPDLOCK,HOLDLOCK) WHERE Id=@YeuCauId;
 SET @Now=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
 IF EXISTS(SELECT 1 FROM dbo.AspNetUsers WHERE Id IN(@GiaSuId,@BenHocId) AND TrangThai<>'HoatDong') THROW 51140,N'Tài khoản hiện không hoạt động.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.YeuCauLienHe WHERE Id=@LienHeId AND TrangThai='ChapNhan') THROW 51140,N'Liên hệ không còn hiệu lực.',1;
 IF @NhuCauId IS NOT NULL AND NOT EXISTS(SELECT 1 FROM dbo.NhuCauHoc WITH(UPDLOCK,HOLDLOCK) WHERE Id=@NhuCauId AND ChuSoHuuId=@BenHocId AND TrangThai='DangMo') THROW 51131,N'Nhu cầu không còn mở.',1;
 IF @TrangThai='DaChapNhan'
 BEGIN
  SELECT @LopId=Id FROM dbo.LopHoc WHERE YeuCauKetNoiId=@YeuCauId;
  COMMIT;SELECT * FROM dbo.LopHoc WHERE Id=@LopId;RETURN;
 END;
 IF NOT EXISTS(SELECT 1 FROM dbo.YeuCauKetNoiLopHoc WHERE Id=@YeuCauId AND ((TrangThai='ChoBenHoc' AND @NguoiThucHienId=@BenHocId AND NguoiDeXuatId=@GiaSuId) OR (TrangThai='ChoGiaSu' AND @NguoiThucHienId=@GiaSuId AND NguoiDeXuatId=@BenHocId)) AND RowVersion=@RowVersionCu AND HetHanLuc>@Now) THROW 51152,N'Đề xuất không còn hiệu lực hoặc đã đổi phiên bản.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.KhungGioDeXuat WHERE YeuCauKetNoiId=@YeuCauId) THROW 51153,N'Đề xuất chưa có lịch dự kiến.',1;
 DECLARE @Ten nvarchar(256),@Tuoi int,@TenTaiKhoan nvarchar(256);
 SELECT @TenTaiKhoan=HoTen FROM dbo.NguoiThamGia WHERE Id=@BenHocId;
 SELECT @Ten=TenNguoiHoc,@Tuoi=TuoiNguoiHoc FROM dbo.NhuCauHoc WITH(UPDLOCK,HOLDLOCK) WHERE Id=@NhuCauId AND ChuSoHuuId=@BenHocId;
 IF EXISTS(SELECT 1 FROM dbo.NguoiThamGia WHERE Id=@BenHocId AND LoaiNguoi='PhuHuynh')
 BEGIN
  IF @Ten IS NULL OR LEN(LTRIM(RTRIM(@Ten)))=0 OR @Tuoi IS NULL THROW 51154,N'Phụ huynh cần nhu cầu có tên và tuổi người học trước khi tạo lớp.',1;
 END
 ELSE SET @Ten=@TenTaiKhoan;
 SET @LopId=NEWID();
 INSERT dbo.LopHoc(Id,YeuCauKetNoiId,GiaSuId,BenHocId,TenLop,MonHocId,MucTieu,SoBuoiTuan,ThoiLuongPhut,HinhThucHoc,DiaDiem,HocPhi,TrangThai,DonViHocPhi,TenNguoiHoc,TuoiNguoiHoc)
 SELECT @LopId,Id,GiaSuId,BenHocId,TenLopDuKien,MonHocId,MucTieu,SoBuoiTuan,ThoiLuongPhut,HinhThucHoc,DiaDiem,HocPhi,'DangHoatDong',DonViHocPhi,@Ten,@Tuoi FROM dbo.YeuCauKetNoiLopHoc WHERE Id=@YeuCauId;
 INSERT dbo.ThanhVienLopHoc(LopHocId,TaiKhoanId,NguoiDeNghiId,TrangThaiDuyet,MucQuyen,DeNghiLuc,DuyetLuc) VALUES(@LopId,@GiaSuId,@GiaSuId,'DaDuyet','ChinhSua',@Now,@Now),(@LopId,@BenHocId,@GiaSuId,'DaDuyet','ChinhSua',@Now,@Now);
 INSERT dbo.CuocHoiThoai(LoaiHoiThoai,GiaSuId,BenHocId,LopHocId,LienHeId) VALUES('TheoLop',@GiaSuId,@BenHocId,@LopId,@LienHeId);
 DECLARE @Start datetimeoffset(0),@StartDate date,@Offset int,@Json nvarchar(max);
 SELECT @Start=BatDauHocLuc FROM dbo.YeuCauKetNoiLopHoc WHERE Id=@YeuCauId;
 SET @StartDate=CONVERT(date,@Start);SET @Offset=DATEPART(TZOFFSET,@Start);
 SELECT @Json=(SELECT c.TenLop AS TieuDe,
 TODATETIMEOFFSET(DATEADD(second,DATEDIFF(second,CONVERT(time(0),'00:00'),s.GioBatDau),DATEADD(day,(s.ThuTrongTuan-((DATEDIFF(day,'19000107',@StartDate)%7+7)%7)+7)%7,CONVERT(datetime2(0),@StartDate))),@Offset) AS BatDauLuc,
 TODATETIMEOFFSET(DATEADD(second,DATEDIFF(second,CONVERT(time(0),'00:00'),s.GioKetThuc),DATEADD(day,(s.ThuTrongTuan-((DATEDIFF(day,'19000107',@StartDate)%7+7)%7)+7)%7,CONVERT(datetime2(0),@StartDate))),@Offset) AS KetThucLuc
 FROM dbo.KhungGioDeXuat s CROSS JOIN dbo.LopHoc c WHERE s.YeuCauKetNoiId=@YeuCauId AND c.Id=@LopId FOR JSON PATH);
 EXEC dbo.usp_ThemLichHocHangLoat @LopHocId=@LopId,@GiaSuId=@GiaSuId,@DanhSachBuoiJson=@Json;
 UPDATE dbo.YeuCauKetNoiLopHoc SET TrangThai='DaChapNhan' WHERE Id=@YeuCauId;
 COMMIT;SELECT * FROM dbo.LopHoc WHERE Id=@LopId;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK;THROW;END CATCH;
END;
GO

SET XACT_ABORT ON;
BEGIN TRAN;
ALTER TABLE dbo.NhuCauHoc ALTER COLUMN MucTieu nvarchar(2000) NULL;
ALTER TABLE dbo.NhuCauHoc ALTER COLUMN DiaChiChiTiet nvarchar(500) NULL;
ALTER TABLE dbo.YeuCauKetNoiLopHoc ALTER COLUMN MucTieu nvarchar(2000) NULL;
ALTER TABLE dbo.YeuCauKetNoiLopHoc ALTER COLUMN DiaDiem nvarchar(500) NULL;
ALTER TABLE dbo.LopHoc ALTER COLUMN MucTieu nvarchar(2000) NOT NULL;
ALTER TABLE dbo.LopHoc ALTER COLUMN DiaDiem nvarchar(500) NULL;
COMMIT;
GO
CREATE OR ALTER PROCEDURE dbo.usp_GuiDeXuatLop
 @LienHeId uniqueidentifier,@GiaSuId uniqueidentifier,@TenLop nvarchar(256),@MonHocId int,@MucTieu nvarchar(2000),
 @SoBuoiTuan int,@ThoiLuongPhut int,@BatDauHocLuc datetimeoffset(0),@HinhThucHoc varchar(32),
 @HocPhi decimal(18,2),@DonViHocPhi varchar(16),@KhungGioJson nvarchar(max),
 @DiaDiem nvarchar(500)=NULL,@NhuCauId uniqueidentifier=NULL,@YeuCauId uniqueidentifier=NULL,@RowVersionCu binary(8)=NULL,@NguoiThucHienId uniqueidentifier=NULL,@LoiNhan nvarchar(2000)=NULL
AS
BEGIN
 SET NOCOUNT ON;SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRAN;
 DECLARE @BenHocId uniqueidentifier,@Now datetimeoffset(0)=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
 SELECT @BenHocId=BenHocId FROM dbo.YeuCauLienHe WITH(UPDLOCK,HOLDLOCK) WHERE Id=@LienHeId AND GiaSuId=@GiaSuId AND TrangThai='ChapNhan';
 SET @Now=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
 IF @BenHocId IS NULL THROW 51133,N'Liên hệ chưa được chấp nhận.',1;
 SET @NguoiThucHienId=COALESCE(@NguoiThucHienId,@GiaSuId);
 IF @NguoiThucHienId NOT IN(@GiaSuId,@BenHocId) THROW 51140,N'Không có quyền gửi đề xuất.',1;
 DECLARE @Cho varchar(32)=CASE WHEN @NguoiThucHienId=@GiaSuId THEN 'ChoBenHoc' ELSE 'ChoGiaSu' END;
 IF EXISTS(SELECT 1 FROM dbo.AspNetUsers WITH(UPDLOCK,HOLDLOCK) WHERE Id IN(@GiaSuId,@BenHocId) AND TrangThai<>'HoatDong') THROW 51140,N'Tài khoản hiện không hoạt động.',1;
 IF EXISTS(SELECT 1 FROM dbo.LopHoc WITH(UPDLOCK,HOLDLOCK) WHERE GiaSuId=@GiaSuId AND BenHocId=@BenHocId AND TrangThai='DangHoatDong') THROW 51138,N'Hai bên đã có lớp đang hoạt động.',1;
 IF @BatDauHocLuc<=@Now THROW 51137,N'Ngày bắt đầu phải ở tương lai.',1;
 IF @HocPhi<>ROUND(@HocPhi,0) THROW 51137,N'Học phí phải là số VND nguyên không âm.',1;
 IF @HinhThucHoc NOT IN('TrucTuyen','TrucTiep') OR (@HinhThucHoc='TrucTiep' AND NULLIF(LTRIM(RTRIM(@DiaDiem)),N'') IS NULL) THROW 51137,N'Chọn hình thức và địa điểm học hợp lệ.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.HoSoGiaSu h JOIN dbo.HoSoGiaSuMonDay m ON m.HoSoGiaSuId=h.Id WHERE h.GiaSuId=@GiaSuId AND m.MonHocId=@MonHocId) THROW 51134,N'Môn học chưa đăng ký trong hồ sơ gia sư.',1;
 IF @NhuCauId IS NOT NULL AND NOT EXISTS(SELECT 1 FROM dbo.NhuCauHoc n WITH(UPDLOCK,HOLDLOCK) WHERE n.Id=@NhuCauId AND n.ChuSoHuuId=@BenHocId AND n.TrangThai='DangMo' AND (n.MonHocId=@MonHocId OR EXISTS(SELECT 1 FROM dbo.NhuCauMonHoc m WHERE m.NhuCauId=n.Id AND m.MonHocId=@MonHocId))) THROW 51131,N'Môn đề xuất không thuộc nhu cầu học đang mở.',1;
 IF ISJSON(@KhungGioJson)<>1 THROW 51135,N'Lịch đề xuất phải là danh sách khung giờ hợp lệ.',1;
 DECLARE @Slots TABLE(Thu tinyint NOT NULL,BatDau time(0) NOT NULL,KetThuc time(0) NOT NULL);
 INSERT @Slots SELECT ThuTrongTuan,GioBatDau,GioKetThuc FROM OPENJSON(@KhungGioJson) WITH(ThuTrongTuan tinyint,GioBatDau time(0),GioKetThuc time(0));
 IF NOT EXISTS(SELECT 1 FROM @Slots) OR EXISTS(SELECT 1 FROM @Slots WHERE Thu>6 OR BatDau>=KetThuc OR DATEDIFF(second,BatDau,KetThuc)<>@ThoiLuongPhut*60) OR (SELECT COUNT(*) FROM @Slots)<>@SoBuoiTuan THROW 51136,N'Số khung giờ, thời lượng hoặc thứ chưa hợp lệ.',1;
 IF @HocPhi IS NULL OR @HocPhi<0 OR @DonViHocPhi IS NULL OR @DonViHocPhi NOT IN ('VND/Gio','VND/Buoi') OR @SoBuoiTuan NOT BETWEEN 1 AND 7 OR @ThoiLuongPhut NOT BETWEEN 1 AND 480 OR @TenLop IS NULL OR LEN(LTRIM(RTRIM(@TenLop)))=0 THROW 51137,N'Điều kiện lớp hoặc học phí chưa hợp lệ.',1;
 IF @YeuCauId IS NULL
 BEGIN
  IF EXISTS(SELECT 1 FROM dbo.YeuCauKetNoiLopHoc WHERE LienHeId=@LienHeId AND TrangThai IN ('ChoGiaSu','ChoBenHoc') AND HetHanLuc>@Now) THROW 51138,N'Đang có yêu cầu chờ; phản hồi trên yêu cầu đó.',1;
  SET @YeuCauId=NEWID();
  INSERT dbo.YeuCauKetNoiLopHoc(Id,GiaSuId,BenHocId,NguoiGuiId,NhuCauId,TrangThai,GuiLuc,HetHanLuc,TenLopDuKien,MonHocId,MucTieu,SoBuoiTuan,ThoiLuongPhut,BatDauHocLuc,HinhThucHoc,DiaDiem,HocPhi,DonViHocPhi,LienHeId,NguoiDeXuatId,DeXuatLuc)
  VALUES(@YeuCauId,@GiaSuId,@BenHocId,@NguoiThucHienId,@NhuCauId,@Cho,@Now,DATEADD(hour,72,@Now),@TenLop,@MonHocId,@MucTieu,@SoBuoiTuan,@ThoiLuongPhut,@BatDauHocLuc,@HinhThucHoc,@DiaDiem,@HocPhi,@DonViHocPhi,@LienHeId,@NguoiThucHienId,@Now);
 END
 ELSE
 BEGIN
  DECLARE @LockedId uniqueidentifier;
  SELECT @LockedId=Id FROM dbo.YeuCauKetNoiLopHoc WITH(UPDLOCK,HOLDLOCK) WHERE Id=@YeuCauId;
  SET @Now=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
  UPDATE dbo.YeuCauKetNoiLopHoc SET TrangThai=@Cho,NhuCauId=@NhuCauId,TenLopDuKien=@TenLop,MonHocId=@MonHocId,MucTieu=@MucTieu,SoBuoiTuan=@SoBuoiTuan,ThoiLuongPhut=@ThoiLuongPhut,BatDauHocLuc=@BatDauHocLuc,HinhThucHoc=@HinhThucHoc,DiaDiem=@DiaDiem,HocPhi=@HocPhi,DonViHocPhi=@DonViHocPhi,NguoiDeXuatId=@NguoiThucHienId,DeXuatLuc=@Now,HetHanLuc=DATEADD(hour,72,@Now)
  WHERE Id=@YeuCauId AND LienHeId=@LienHeId AND GiaSuId=@GiaSuId AND (NguoiDeXuatId=@NguoiThucHienId OR NguoiDeXuatId IS NULL) AND TrangThai IN ('ChoGiaSu','ChoBenHoc') AND HetHanLuc>@Now AND RowVersion=@RowVersionCu;
  IF @@ROWCOUNT<>1 THROW 51139,N'Yêu cầu đã đổi phiên bản, hết hạn hoặc không thuộc gia sư.',1;
 END;
 UPDATE dbo.YeuCauKetNoiLopHoc SET LoiNhan=@LoiNhan WHERE Id=@YeuCauId;
 DELETE dbo.KhungGioDeXuat WHERE YeuCauKetNoiId=@YeuCauId;
 INSERT dbo.KhungGioDeXuat(YeuCauKetNoiId,ThuTrongTuan,GioBatDau,GioKetThuc) SELECT @YeuCauId,Thu,BatDau,KetThuc FROM @Slots;
 COMMIT;SELECT * FROM dbo.YeuCauKetNoiLopHoc WHERE Id=@YeuCauId;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK;THROW;END CATCH;
END;
GO


SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER PROCEDURE dbo.usp_GuiDeXuatLop
 @LienHeId uniqueidentifier,@GiaSuId uniqueidentifier,@TenLop nvarchar(256),@MonHocId int,@MucTieu nvarchar(2000),
 @SoBuoiTuan int,@ThoiLuongPhut int,@BatDauHocLuc datetimeoffset(0),@HinhThucHoc varchar(32),
 @HocPhi decimal(18,2),@DonViHocPhi varchar(16),@KhungGioJson nvarchar(max),
 @DiaDiem nvarchar(500)=NULL,@NhuCauId uniqueidentifier=NULL,@YeuCauId uniqueidentifier=NULL,@RowVersionCu binary(8)=NULL,@NguoiThucHienId uniqueidentifier=NULL,@LoiNhan nvarchar(2000)=NULL
AS
BEGIN
 SET NOCOUNT ON;SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRAN;
 DECLARE @BenHocId uniqueidentifier,@Now datetimeoffset(0)=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
 SELECT @BenHocId=BenHocId FROM dbo.YeuCauLienHe WITH(UPDLOCK,HOLDLOCK) WHERE Id=@LienHeId AND GiaSuId=@GiaSuId AND TrangThai='ChapNhan';
 SET @Now=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
 IF @BenHocId IS NULL THROW 51133,N'Liên hệ chưa được chấp nhận.',1;
 SET @NguoiThucHienId=COALESCE(@NguoiThucHienId,@GiaSuId);
 IF @NguoiThucHienId NOT IN(@GiaSuId,@BenHocId) THROW 51140,N'Không có quyền gửi đề xuất.',1;
 DECLARE @Cho varchar(32)=CASE WHEN @NguoiThucHienId=@GiaSuId THEN 'ChoBenHoc' ELSE 'ChoGiaSu' END;
 IF EXISTS(SELECT 1 FROM dbo.AspNetUsers WITH(UPDLOCK,HOLDLOCK) WHERE Id IN(@GiaSuId,@BenHocId) AND TrangThai<>'HoatDong') THROW 51140,N'Tài khoản hiện không hoạt động.',1;
 IF EXISTS(SELECT 1 FROM dbo.LopHoc WITH(UPDLOCK,HOLDLOCK) WHERE GiaSuId=@GiaSuId AND BenHocId=@BenHocId AND TrangThai='DangHoatDong') THROW 51138,N'Hai bên đã có lớp đang hoạt động.',1;
 IF @BatDauHocLuc<=@Now THROW 51137,N'Ngày bắt đầu phải ở tương lai.',1;
 IF @HocPhi<>ROUND(@HocPhi,0) THROW 51137,N'Học phí phải là số VND nguyên không âm.',1;
 IF @HinhThucHoc NOT IN('TrucTuyen','TrucTiep') OR (@HinhThucHoc='TrucTiep' AND NULLIF(LTRIM(RTRIM(@DiaDiem)),N'') IS NULL) THROW 51137,N'Chọn hình thức và địa điểm học hợp lệ.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.HoSoGiaSu h JOIN dbo.HoSoGiaSuMonDay m ON m.HoSoGiaSuId=h.Id WHERE h.GiaSuId=@GiaSuId AND m.MonHocId=@MonHocId) THROW 51134,N'Môn học chưa đăng ký trong hồ sơ gia sư.',1;
 IF @NhuCauId IS NOT NULL AND NOT EXISTS(SELECT 1 FROM dbo.NhuCauHoc n WITH(UPDLOCK,HOLDLOCK) WHERE n.Id=@NhuCauId AND n.ChuSoHuuId=@BenHocId AND n.TrangThai='DangMo' AND (n.MonHocId=@MonHocId OR EXISTS(SELECT 1 FROM dbo.NhuCauMonHoc m WHERE m.NhuCauId=n.Id AND m.MonHocId=@MonHocId))) THROW 51131,N'Môn đề xuất không thuộc nhu cầu học đang mở.',1;
 IF @NhuCauId IS NOT NULL AND EXISTS(SELECT 1 FROM dbo.BienPhapQuanTri WITH(UPDLOCK,HOLDLOCK) WHERE LoaiDoiTuong='NhuCauHoc' AND DoiTuongId=@NhuCauId AND Loai='AnNoiDung' AND GoLuc IS NULL) THROW 51138,N'Nhu cầu đang bị ẩn để quản trị xem xét.',1;
 IF ISJSON(@KhungGioJson)<>1 THROW 51135,N'Lịch đề xuất phải là danh sách khung giờ hợp lệ.',1;
 DECLARE @Slots TABLE(Thu tinyint NOT NULL,BatDau time(0) NOT NULL,KetThuc time(0) NOT NULL);
 INSERT @Slots SELECT ThuTrongTuan,GioBatDau,GioKetThuc FROM OPENJSON(@KhungGioJson) WITH(ThuTrongTuan tinyint,GioBatDau time(0),GioKetThuc time(0));
 IF NOT EXISTS(SELECT 1 FROM @Slots) OR EXISTS(SELECT 1 FROM @Slots WHERE Thu>6 OR BatDau>=KetThuc OR DATEDIFF(second,BatDau,KetThuc)<>@ThoiLuongPhut*60) OR (SELECT COUNT(*) FROM @Slots)<>@SoBuoiTuan THROW 51136,N'Số khung giờ, thời lượng hoặc thứ chưa hợp lệ.',1;
 IF @HocPhi IS NULL OR @HocPhi<0 OR @DonViHocPhi IS NULL OR @DonViHocPhi NOT IN ('VND/Gio','VND/Buoi') OR @SoBuoiTuan NOT BETWEEN 1 AND 7 OR @ThoiLuongPhut NOT BETWEEN 1 AND 480 OR @TenLop IS NULL OR LEN(LTRIM(RTRIM(@TenLop)))=0 THROW 51137,N'Điều kiện lớp hoặc học phí chưa hợp lệ.',1;
 IF @YeuCauId IS NULL
 BEGIN
  IF EXISTS(SELECT 1 FROM dbo.YeuCauKetNoiLopHoc WHERE LienHeId=@LienHeId AND TrangThai IN ('ChoGiaSu','ChoBenHoc') AND HetHanLuc>@Now) THROW 51138,N'Đang có yêu cầu chờ; phản hồi trên yêu cầu đó.',1;
  SET @YeuCauId=NEWID();
  INSERT dbo.YeuCauKetNoiLopHoc(Id,GiaSuId,BenHocId,NguoiGuiId,NhuCauId,TrangThai,GuiLuc,HetHanLuc,TenLopDuKien,MonHocId,MucTieu,SoBuoiTuan,ThoiLuongPhut,BatDauHocLuc,HinhThucHoc,DiaDiem,HocPhi,DonViHocPhi,LienHeId,NguoiDeXuatId,DeXuatLuc)
  VALUES(@YeuCauId,@GiaSuId,@BenHocId,@NguoiThucHienId,@NhuCauId,@Cho,@Now,DATEADD(hour,72,@Now),@TenLop,@MonHocId,@MucTieu,@SoBuoiTuan,@ThoiLuongPhut,@BatDauHocLuc,@HinhThucHoc,@DiaDiem,@HocPhi,@DonViHocPhi,@LienHeId,@NguoiThucHienId,@Now);
 END
 ELSE
 BEGIN
  DECLARE @LockedId uniqueidentifier;
  SELECT @LockedId=Id FROM dbo.YeuCauKetNoiLopHoc WITH(UPDLOCK,HOLDLOCK) WHERE Id=@YeuCauId;
  SET @Now=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
  UPDATE dbo.YeuCauKetNoiLopHoc SET TrangThai=@Cho,NhuCauId=@NhuCauId,TenLopDuKien=@TenLop,MonHocId=@MonHocId,MucTieu=@MucTieu,SoBuoiTuan=@SoBuoiTuan,ThoiLuongPhut=@ThoiLuongPhut,BatDauHocLuc=@BatDauHocLuc,HinhThucHoc=@HinhThucHoc,DiaDiem=@DiaDiem,HocPhi=@HocPhi,DonViHocPhi=@DonViHocPhi,NguoiDeXuatId=@NguoiThucHienId,DeXuatLuc=@Now,HetHanLuc=DATEADD(hour,72,@Now)
  WHERE Id=@YeuCauId AND LienHeId=@LienHeId AND GiaSuId=@GiaSuId AND (NguoiDeXuatId=@NguoiThucHienId OR NguoiDeXuatId IS NULL) AND TrangThai IN ('ChoGiaSu','ChoBenHoc') AND HetHanLuc>@Now AND RowVersion=@RowVersionCu;
  IF @@ROWCOUNT<>1 THROW 51139,N'Yêu cầu đã đổi phiên bản, hết hạn hoặc không thuộc gia sư.',1;
 END;
 UPDATE dbo.YeuCauKetNoiLopHoc SET LoiNhan=@LoiNhan WHERE Id=@YeuCauId;
 DELETE dbo.KhungGioDeXuat WHERE YeuCauKetNoiId=@YeuCauId;
 INSERT dbo.KhungGioDeXuat(YeuCauKetNoiId,ThuTrongTuan,GioBatDau,GioKetThuc) SELECT @YeuCauId,Thu,BatDau,KetThuc FROM @Slots;
 COMMIT;SELECT * FROM dbo.YeuCauKetNoiLopHoc WHERE Id=@YeuCauId;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK;THROW;END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ChapNhanDeXuatTaoLop
 @YeuCauId uniqueidentifier,@BenHocId uniqueidentifier,@RowVersionCu binary(8),@NguoiThucHienId uniqueidentifier=NULL
AS
BEGIN
 SET NOCOUNT ON;SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRAN;
 DECLARE @GiaSuId uniqueidentifier,@LienHeId uniqueidentifier,@Lock uniqueidentifier,@TrangThai varchar(32),@NhuCauId uniqueidentifier,@LopId uniqueidentifier,@Now datetimeoffset(0)=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
 SELECT @GiaSuId=GiaSuId,@LienHeId=LienHeId FROM dbo.YeuCauKetNoiLopHoc WHERE Id=@YeuCauId AND BenHocId=@BenHocId;
 IF @GiaSuId IS NULL THROW 51151,N'Yêu cầu không thuộc bên học.',1;
 SET @NguoiThucHienId=COALESCE(@NguoiThucHienId,@BenHocId);
 IF @NguoiThucHienId NOT IN(@GiaSuId,@BenHocId) THROW 51140,N'Không có quyền xác nhận đề xuất.',1;
 DECLARE @First uniqueidentifier=CASE WHEN @GiaSuId<@BenHocId THEN @GiaSuId ELSE @BenHocId END,@Second uniqueidentifier=CASE WHEN @GiaSuId<@BenHocId THEN @BenHocId ELSE @GiaSuId END;
 SELECT @Lock=Id FROM dbo.NguoiThamGia WITH(UPDLOCK,HOLDLOCK) WHERE Id=@First;
 SELECT @Lock=Id FROM dbo.NguoiThamGia WITH(UPDLOCK,HOLDLOCK) WHERE Id=@Second;
 SELECT @Lock=Id FROM dbo.YeuCauLienHe WITH(UPDLOCK,HOLDLOCK) WHERE Id=@LienHeId AND TrangThai='ChapNhan';
 SELECT @TrangThai=TrangThai,@NhuCauId=NhuCauId FROM dbo.YeuCauKetNoiLopHoc WITH(UPDLOCK,HOLDLOCK) WHERE Id=@YeuCauId;
 SET @Now=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
 IF EXISTS(SELECT 1 FROM dbo.AspNetUsers WHERE Id IN(@GiaSuId,@BenHocId) AND TrangThai<>'HoatDong') THROW 51140,N'Tài khoản hiện không hoạt động.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.YeuCauLienHe WHERE Id=@LienHeId AND TrangThai='ChapNhan') THROW 51140,N'Liên hệ không còn hiệu lực.',1;
 IF @NhuCauId IS NOT NULL AND NOT EXISTS(SELECT 1 FROM dbo.NhuCauHoc WITH(UPDLOCK,HOLDLOCK) WHERE Id=@NhuCauId AND ChuSoHuuId=@BenHocId AND TrangThai='DangMo') THROW 51131,N'Nhu cầu không còn mở.',1;
 IF @TrangThai='DaChapNhan'
 BEGIN
  SELECT @LopId=Id FROM dbo.LopHoc WHERE YeuCauKetNoiId=@YeuCauId;
  COMMIT;SELECT * FROM dbo.LopHoc WHERE Id=@LopId;RETURN;
 END;
 IF @NhuCauId IS NOT NULL AND EXISTS(SELECT 1 FROM dbo.BienPhapQuanTri WITH(UPDLOCK,HOLDLOCK) WHERE LoaiDoiTuong='NhuCauHoc' AND DoiTuongId=@NhuCauId AND Loai='AnNoiDung' AND GoLuc IS NULL) THROW 51152,N'Nhu cầu đang bị ẩn để quản trị xem xét.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.YeuCauKetNoiLopHoc WHERE Id=@YeuCauId AND ((TrangThai='ChoBenHoc' AND @NguoiThucHienId=@BenHocId AND NguoiDeXuatId=@GiaSuId) OR (TrangThai='ChoGiaSu' AND @NguoiThucHienId=@GiaSuId AND NguoiDeXuatId=@BenHocId)) AND RowVersion=@RowVersionCu AND HetHanLuc>@Now) THROW 51152,N'Đề xuất không còn hiệu lực hoặc đã đổi phiên bản.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.KhungGioDeXuat WHERE YeuCauKetNoiId=@YeuCauId) THROW 51153,N'Đề xuất chưa có lịch dự kiến.',1;
 DECLARE @Ten nvarchar(256),@Tuoi int,@TenTaiKhoan nvarchar(256);
 SELECT @TenTaiKhoan=HoTen FROM dbo.NguoiThamGia WHERE Id=@BenHocId;
 SELECT @Ten=TenNguoiHoc,@Tuoi=TuoiNguoiHoc FROM dbo.NhuCauHoc WITH(UPDLOCK,HOLDLOCK) WHERE Id=@NhuCauId AND ChuSoHuuId=@BenHocId;
 IF EXISTS(SELECT 1 FROM dbo.NguoiThamGia WHERE Id=@BenHocId AND LoaiNguoi='PhuHuynh')
 BEGIN
  IF @Ten IS NULL OR LEN(LTRIM(RTRIM(@Ten)))=0 OR @Tuoi IS NULL THROW 51154,N'Phụ huynh cần nhu cầu có tên và tuổi người học trước khi tạo lớp.',1;
 END
 ELSE SET @Ten=@TenTaiKhoan;
 SET @LopId=NEWID();
 INSERT dbo.LopHoc(Id,YeuCauKetNoiId,GiaSuId,BenHocId,TenLop,MonHocId,MucTieu,SoBuoiTuan,ThoiLuongPhut,HinhThucHoc,DiaDiem,HocPhi,TrangThai,DonViHocPhi,TenNguoiHoc,TuoiNguoiHoc)
 SELECT @LopId,Id,GiaSuId,BenHocId,TenLopDuKien,MonHocId,MucTieu,SoBuoiTuan,ThoiLuongPhut,HinhThucHoc,DiaDiem,HocPhi,'DangHoatDong',DonViHocPhi,@Ten,@Tuoi FROM dbo.YeuCauKetNoiLopHoc WHERE Id=@YeuCauId;
 INSERT dbo.ThanhVienLopHoc(LopHocId,TaiKhoanId,NguoiDeNghiId,TrangThaiDuyet,MucQuyen,DeNghiLuc,DuyetLuc) VALUES(@LopId,@GiaSuId,@GiaSuId,'DaDuyet','ChinhSua',@Now,@Now),(@LopId,@BenHocId,@GiaSuId,'DaDuyet','ChinhSua',@Now,@Now);
 INSERT dbo.CuocHoiThoai(LoaiHoiThoai,GiaSuId,BenHocId,LopHocId,LienHeId) VALUES('TheoLop',@GiaSuId,@BenHocId,@LopId,@LienHeId);
 DECLARE @Start datetimeoffset(0),@StartDate date,@Offset int,@Json nvarchar(max);
 SELECT @Start=BatDauHocLuc FROM dbo.YeuCauKetNoiLopHoc WHERE Id=@YeuCauId;
 SET @StartDate=CONVERT(date,@Start);SET @Offset=DATEPART(TZOFFSET,@Start);
 SELECT @Json=(SELECT c.TenLop AS TieuDe,
 TODATETIMEOFFSET(DATEADD(second,DATEDIFF(second,CONVERT(time(0),'00:00'),s.GioBatDau),DATEADD(day,(s.ThuTrongTuan-((DATEDIFF(day,'19000107',@StartDate)%7+7)%7)+7)%7,CONVERT(datetime2(0),@StartDate))),@Offset) AS BatDauLuc,
 TODATETIMEOFFSET(DATEADD(second,DATEDIFF(second,CONVERT(time(0),'00:00'),s.GioKetThuc),DATEADD(day,(s.ThuTrongTuan-((DATEDIFF(day,'19000107',@StartDate)%7+7)%7)+7)%7,CONVERT(datetime2(0),@StartDate))),@Offset) AS KetThucLuc
 FROM dbo.KhungGioDeXuat s CROSS JOIN dbo.LopHoc c WHERE s.YeuCauKetNoiId=@YeuCauId AND c.Id=@LopId FOR JSON PATH);
 EXEC dbo.usp_ThemLichHocHangLoat @LopHocId=@LopId,@GiaSuId=@GiaSuId,@DanhSachBuoiJson=@Json;
 UPDATE dbo.YeuCauKetNoiLopHoc SET TrangThai='DaChapNhan' WHERE Id=@YeuCauId;
 COMMIT;SELECT * FROM dbo.LopHoc WHERE Id=@LopId;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK;THROW;END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_GuiYeuCauKetNoi
 @LienHeId uniqueidentifier,@BenHocId uniqueidentifier,@LoiNhan nvarchar(256),@NhuCauId uniqueidentifier=NULL
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRAN;
 DECLARE @GiaSuId uniqueidentifier,@Id uniqueidentifier=NEWID(),@Now datetimeoffset(0)=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
 SELECT @GiaSuId=GiaSuId FROM dbo.YeuCauLienHe WITH(UPDLOCK,HOLDLOCK) WHERE Id=@LienHeId AND BenHocId=@BenHocId AND TrangThai='ChapNhan';
 SET @Now=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
 IF @GiaSuId IS NULL OR @LoiNhan IS NULL OR LEN(LTRIM(RTRIM(@LoiNhan)))=0 THROW 51130,N'Liên hệ chưa được chấp nhận hoặc lời nhắn trống.',1;
 IF @NhuCauId IS NOT NULL AND NOT EXISTS(SELECT 1 FROM dbo.NhuCauHoc WHERE Id=@NhuCauId AND ChuSoHuuId=@BenHocId AND LoaiNhuCau='TimGiaSu' AND TrangThai='DangMo') THROW 51131,N'Nhu cầu học không hợp lệ.',1;
 IF @NhuCauId IS NOT NULL AND EXISTS(SELECT 1 FROM dbo.BienPhapQuanTri WITH(UPDLOCK,HOLDLOCK) WHERE LoaiDoiTuong='NhuCauHoc' AND DoiTuongId=@NhuCauId AND Loai='AnNoiDung' AND GoLuc IS NULL) THROW 51138,N'Nhu cầu đang bị ẩn để quản trị xem xét.',1;
 IF EXISTS(SELECT 1 FROM dbo.YeuCauKetNoiLopHoc WHERE LienHeId=@LienHeId AND TrangThai IN ('ChoGiaSu','ChoBenHoc') AND HetHanLuc>@Now) THROW 51132,N'Đang có yêu cầu kết nối chờ phản hồi.',1;
 INSERT dbo.YeuCauKetNoiLopHoc(Id,GiaSuId,BenHocId,NguoiGuiId,NhuCauId,LoiNhan,TrangThai,GuiLuc,HetHanLuc,LienHeId)
 VALUES(@Id,@GiaSuId,@BenHocId,@BenHocId,@NhuCauId,@LoiNhan,'ChoGiaSu',@Now,DATEADD(hour,72,@Now),@LienHeId);
 COMMIT;SELECT * FROM dbo.YeuCauKetNoiLopHoc WHERE Id=@Id;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK;THROW;END CATCH;
END;
GO

SET XACT_ABORT ON;
BEGIN TRAN;
IF COL_LENGTH('dbo.HoSoGiaSu', 'PhuongXa') IS NULL
    ALTER TABLE dbo.HoSoGiaSu ADD PhuongXa nvarchar(256) NULL;
IF COL_LENGTH('dbo.HoSoGiaSu', 'DiaChiChiTiet') IS NULL
    ALTER TABLE dbo.HoSoGiaSu ADD DiaChiChiTiet nvarchar(500) NULL;
IF COL_LENGTH('dbo.NhuCauHoc', 'PhuongXa') IS NULL
    ALTER TABLE dbo.NhuCauHoc ADD PhuongXa nvarchar(256) NULL;
COMMIT;
GO

-- 21. Một môn mỗi nhu cầu và xác nhận đề xuất lớp.
SET XACT_ABORT ON;
BEGIN TRANSACTION;
IF COL_LENGTH('dbo.YeuCauKetNoiLopHoc','TenNguoiHoc') IS NULL
    ALTER TABLE dbo.YeuCauKetNoiLopHoc ADD TenNguoiHoc nvarchar(256) NULL;
DELETE link FROM dbo.NhuCauMonHoc link JOIN dbo.NhuCauHoc need ON need.Id=link.NhuCauId WHERE link.MonHocId<>need.MonHocId;
INSERT dbo.NhuCauMonHoc(NhuCauId,MonHocId)
SELECT n.Id,n.MonHocId FROM dbo.NhuCauHoc n WHERE NOT EXISTS(SELECT 1 FROM dbo.NhuCauMonHoc m WHERE m.NhuCauId=n.Id);
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID('dbo.NhuCauMonHoc') AND name='UQ_NhuCauMonHoc_MotMon')
    CREATE UNIQUE INDEX UQ_NhuCauMonHoc_MotMon ON dbo.NhuCauMonHoc(NhuCauId);
COMMIT;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER PROCEDURE dbo.usp_GuiDeXuatLop
 @LienHeId uniqueidentifier,@GiaSuId uniqueidentifier,@TenLop nvarchar(256),@MonHocId int,@MucTieu nvarchar(2000),
 @SoBuoiTuan int,@ThoiLuongPhut int,@BatDauHocLuc datetimeoffset(0),@HinhThucHoc varchar(32),
 @HocPhi decimal(18,2),@DonViHocPhi varchar(16),@KhungGioJson nvarchar(max),
 @DiaDiem nvarchar(500)=NULL,@NhuCauId uniqueidentifier=NULL,@YeuCauId uniqueidentifier=NULL,@RowVersionCu binary(8)=NULL,@NguoiThucHienId uniqueidentifier=NULL,@TenNguoiHoc nvarchar(256)=NULL
AS
BEGIN
 SET NOCOUNT ON;SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRAN;
 DECLARE @BenHocId uniqueidentifier,@Now datetimeoffset(0)=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
 SELECT @BenHocId=BenHocId FROM dbo.YeuCauLienHe WITH(UPDLOCK,HOLDLOCK) WHERE Id=@LienHeId AND GiaSuId=@GiaSuId AND TrangThai='ChapNhan';
 SET @Now=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
 IF @BenHocId IS NULL THROW 51133,N'Liên hệ chưa được chấp nhận.',1;
 SET @NguoiThucHienId=COALESCE(@NguoiThucHienId,@GiaSuId);
 IF @NguoiThucHienId<>@GiaSuId THROW 51140,N'Chỉ gia sư được gửi đề xuất lớp.',1;
 IF NULLIF(LTRIM(RTRIM(@TenNguoiHoc)),N'') IS NULL THROW 51137,N'Nhập tên người học.',1;
 DECLARE @Cho varchar(32)=CASE WHEN @NguoiThucHienId=@GiaSuId THEN 'ChoBenHoc' ELSE 'ChoGiaSu' END;
 IF EXISTS(SELECT 1 FROM dbo.AspNetUsers WITH(UPDLOCK,HOLDLOCK) WHERE Id IN(@GiaSuId,@BenHocId) AND TrangThai<>'HoatDong') THROW 51140,N'Tài khoản hiện không hoạt động.',1;
 IF EXISTS(SELECT 1 FROM dbo.LopHoc WITH(UPDLOCK,HOLDLOCK) WHERE GiaSuId=@GiaSuId AND BenHocId=@BenHocId AND TrangThai='DangHoatDong') THROW 51138,N'Hai bên đã có lớp đang hoạt động.',1;
 IF @BatDauHocLuc<=@Now THROW 51137,N'Ngày bắt đầu phải ở tương lai.',1;
 IF @HocPhi<>ROUND(@HocPhi,0) THROW 51137,N'Học phí phải là số VND nguyên không âm.',1;
 IF @HinhThucHoc NOT IN('TrucTuyen','TrucTiep') OR (@HinhThucHoc='TrucTiep' AND NULLIF(LTRIM(RTRIM(@DiaDiem)),N'') IS NULL) THROW 51137,N'Chọn hình thức và địa điểm học hợp lệ.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.HoSoGiaSu h JOIN dbo.HoSoGiaSuMonDay m ON m.HoSoGiaSuId=h.Id WHERE h.GiaSuId=@GiaSuId AND m.MonHocId=@MonHocId) THROW 51134,N'Môn học chưa đăng ký trong hồ sơ gia sư.',1;
 IF @NhuCauId IS NOT NULL AND NOT EXISTS(SELECT 1 FROM dbo.NhuCauHoc n WITH(UPDLOCK,HOLDLOCK) WHERE n.Id=@NhuCauId AND n.ChuSoHuuId=@BenHocId AND n.TrangThai='DangMo' AND (n.MonHocId=@MonHocId OR EXISTS(SELECT 1 FROM dbo.NhuCauMonHoc m WHERE m.NhuCauId=n.Id AND m.MonHocId=@MonHocId))) THROW 51131,N'Môn đề xuất không thuộc nhu cầu học đang mở.',1;
 IF @NhuCauId IS NOT NULL AND EXISTS(SELECT 1 FROM dbo.BienPhapQuanTri WITH(UPDLOCK,HOLDLOCK) WHERE LoaiDoiTuong='NhuCauHoc' AND DoiTuongId=@NhuCauId AND Loai='AnNoiDung' AND GoLuc IS NULL) THROW 51138,N'Nhu cầu đang bị ẩn để quản trị xem xét.',1;
 IF ISJSON(@KhungGioJson)<>1 THROW 51135,N'Lịch đề xuất phải là danh sách khung giờ hợp lệ.',1;
 DECLARE @Slots TABLE(Thu tinyint NOT NULL,BatDau time(0) NOT NULL,KetThuc time(0) NOT NULL);
 INSERT @Slots SELECT ThuTrongTuan,GioBatDau,GioKetThuc FROM OPENJSON(@KhungGioJson) WITH(ThuTrongTuan tinyint,GioBatDau time(0),GioKetThuc time(0));
 IF NOT EXISTS(SELECT 1 FROM @Slots) OR EXISTS(SELECT 1 FROM @Slots WHERE Thu>6 OR BatDau>=KetThuc OR DATEDIFF(second,BatDau,KetThuc)<>@ThoiLuongPhut*60) OR (SELECT COUNT(*) FROM @Slots)<>@SoBuoiTuan THROW 51136,N'Số khung giờ, thời lượng hoặc thứ chưa hợp lệ.',1;
 IF @HocPhi IS NULL OR @HocPhi<0 OR @DonViHocPhi IS NULL OR @DonViHocPhi NOT IN ('VND/Gio','VND/Buoi') OR @SoBuoiTuan NOT BETWEEN 1 AND 7 OR @ThoiLuongPhut NOT BETWEEN 1 AND 480 OR @TenLop IS NULL OR LEN(LTRIM(RTRIM(@TenLop)))=0 THROW 51137,N'Điều kiện lớp hoặc học phí chưa hợp lệ.',1;
 IF @YeuCauId IS NULL
 BEGIN
  IF EXISTS(SELECT 1 FROM dbo.YeuCauKetNoiLopHoc WHERE LienHeId=@LienHeId AND TrangThai IN ('ChoGiaSu','ChoBenHoc') AND HetHanLuc>@Now) THROW 51138,N'Đang có yêu cầu chờ; phản hồi trên yêu cầu đó.',1;
  SET @YeuCauId=NEWID();
  INSERT dbo.YeuCauKetNoiLopHoc(Id,GiaSuId,BenHocId,NguoiGuiId,NhuCauId,TrangThai,GuiLuc,HetHanLuc,TenLopDuKien,MonHocId,MucTieu,SoBuoiTuan,ThoiLuongPhut,BatDauHocLuc,HinhThucHoc,DiaDiem,HocPhi,DonViHocPhi,LienHeId,NguoiDeXuatId,DeXuatLuc)
  VALUES(@YeuCauId,@GiaSuId,@BenHocId,@NguoiThucHienId,@NhuCauId,@Cho,@Now,DATEADD(hour,72,@Now),@TenLop,@MonHocId,@MucTieu,@SoBuoiTuan,@ThoiLuongPhut,@BatDauHocLuc,@HinhThucHoc,@DiaDiem,@HocPhi,@DonViHocPhi,@LienHeId,@NguoiThucHienId,@Now);
 END
 ELSE
 BEGIN
  DECLARE @LockedId uniqueidentifier;
  SELECT @LockedId=Id FROM dbo.YeuCauKetNoiLopHoc WITH(UPDLOCK,HOLDLOCK) WHERE Id=@YeuCauId;
  SET @Now=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
  IF EXISTS(SELECT 1 FROM dbo.YeuCauKetNoiLopHoc WHERE Id=@YeuCauId AND NguoiGuiId=@BenHocId AND NhuCauId IS NOT NULL AND (NhuCauId<>@NhuCauId OR @NhuCauId IS NULL)) THROW 51139,N'Giữ nhu cầu đã được bên học gửi.',1;
  UPDATE dbo.YeuCauKetNoiLopHoc SET TrangThai=@Cho,NhuCauId=@NhuCauId,TenLopDuKien=@TenLop,MonHocId=@MonHocId,MucTieu=@MucTieu,SoBuoiTuan=@SoBuoiTuan,ThoiLuongPhut=@ThoiLuongPhut,BatDauHocLuc=@BatDauHocLuc,HinhThucHoc=@HinhThucHoc,DiaDiem=@DiaDiem,HocPhi=@HocPhi,DonViHocPhi=@DonViHocPhi,NguoiDeXuatId=@NguoiThucHienId,DeXuatLuc=@Now,HetHanLuc=DATEADD(hour,72,@Now)
  WHERE Id=@YeuCauId AND LienHeId=@LienHeId AND GiaSuId=@GiaSuId AND (NguoiDeXuatId=@NguoiThucHienId OR TrangThai='ChoGiaSu') AND TrangThai IN ('ChoGiaSu','ChoBenHoc') AND HetHanLuc>@Now AND RowVersion=@RowVersionCu;
  IF @@ROWCOUNT<>1 THROW 51139,N'Yêu cầu đã đổi phiên bản, hết hạn hoặc không thuộc gia sư.',1;
 END;
 UPDATE dbo.YeuCauKetNoiLopHoc SET TenNguoiHoc=LTRIM(RTRIM(@TenNguoiHoc)) WHERE Id=@YeuCauId;
 DELETE dbo.KhungGioDeXuat WHERE YeuCauKetNoiId=@YeuCauId;
 INSERT dbo.KhungGioDeXuat(YeuCauKetNoiId,ThuTrongTuan,GioBatDau,GioKetThuc) SELECT @YeuCauId,Thu,BatDau,KetThuc FROM @Slots;
 COMMIT;SELECT * FROM dbo.YeuCauKetNoiLopHoc WHERE Id=@YeuCauId;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK;THROW;END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ChapNhanDeXuatTaoLop
 @YeuCauId uniqueidentifier,@BenHocId uniqueidentifier,@RowVersionCu binary(8),@NguoiThucHienId uniqueidentifier=NULL
AS
BEGIN
 SET NOCOUNT ON;SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRAN;
 DECLARE @GiaSuId uniqueidentifier,@LienHeId uniqueidentifier,@Lock uniqueidentifier,@TrangThai varchar(32),@NhuCauId uniqueidentifier,@LopId uniqueidentifier,@Now datetimeoffset(0)=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
 SELECT @GiaSuId=GiaSuId,@LienHeId=LienHeId FROM dbo.YeuCauKetNoiLopHoc WHERE Id=@YeuCauId AND BenHocId=@BenHocId;
 IF @GiaSuId IS NULL THROW 51151,N'Yêu cầu không thuộc bên học.',1;
 SET @NguoiThucHienId=COALESCE(@NguoiThucHienId,@BenHocId);
 IF @NguoiThucHienId<>@BenHocId THROW 51140,N'Chỉ bên học được xác nhận tạo lớp.',1;
 DECLARE @First uniqueidentifier=CASE WHEN @GiaSuId<@BenHocId THEN @GiaSuId ELSE @BenHocId END,@Second uniqueidentifier=CASE WHEN @GiaSuId<@BenHocId THEN @BenHocId ELSE @GiaSuId END;
 SELECT @Lock=Id FROM dbo.NguoiThamGia WITH(UPDLOCK,HOLDLOCK) WHERE Id=@First;
 SELECT @Lock=Id FROM dbo.NguoiThamGia WITH(UPDLOCK,HOLDLOCK) WHERE Id=@Second;
 SELECT @Lock=Id FROM dbo.YeuCauLienHe WITH(UPDLOCK,HOLDLOCK) WHERE Id=@LienHeId AND TrangThai='ChapNhan';
 SELECT @TrangThai=TrangThai,@NhuCauId=NhuCauId FROM dbo.YeuCauKetNoiLopHoc WITH(UPDLOCK,HOLDLOCK) WHERE Id=@YeuCauId;
 SET @Now=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
 IF EXISTS(SELECT 1 FROM dbo.AspNetUsers WHERE Id IN(@GiaSuId,@BenHocId) AND TrangThai<>'HoatDong') THROW 51140,N'Tài khoản hiện không hoạt động.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.YeuCauLienHe WHERE Id=@LienHeId AND TrangThai='ChapNhan') THROW 51140,N'Liên hệ không còn hiệu lực.',1;
 IF @TrangThai='DaChapNhan'
 BEGIN
  SELECT @LopId=Id FROM dbo.LopHoc WHERE YeuCauKetNoiId=@YeuCauId;
  COMMIT;SELECT * FROM dbo.LopHoc WHERE Id=@LopId;RETURN;
 END;
 IF @TrangThai='NhuCauDaKetNoi' THROW 51152,N'Nhu cầu đã được kết nối. Đề nghị này đã kết thúc.',1;
 IF @NhuCauId IS NOT NULL AND NOT EXISTS(SELECT 1 FROM dbo.NhuCauHoc WITH(UPDLOCK,HOLDLOCK) WHERE Id=@NhuCauId AND ChuSoHuuId=@BenHocId AND TrangThai='DangMo') THROW 51131,N'Nhu cầu không còn mở.',1;
 IF @NhuCauId IS NOT NULL AND EXISTS(SELECT 1 FROM dbo.BienPhapQuanTri WITH(UPDLOCK,HOLDLOCK) WHERE LoaiDoiTuong='NhuCauHoc' AND DoiTuongId=@NhuCauId AND Loai='AnNoiDung' AND GoLuc IS NULL) THROW 51152,N'Nhu cầu đang bị ẩn để quản trị xem xét.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.YeuCauKetNoiLopHoc WHERE Id=@YeuCauId AND (TrangThai='ChoBenHoc' AND @NguoiThucHienId=@BenHocId AND NguoiDeXuatId=@GiaSuId) AND RowVersion=@RowVersionCu AND HetHanLuc>@Now) THROW 51152,N'Đề xuất không còn hiệu lực hoặc đã đổi phiên bản.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.KhungGioDeXuat WHERE YeuCauKetNoiId=@YeuCauId) THROW 51153,N'Đề xuất chưa có lịch dự kiến.',1;
 DECLARE @Ten nvarchar(256),@Tuoi int,@TenTaiKhoan nvarchar(256);
 SELECT @TenTaiKhoan=HoTen FROM dbo.NguoiThamGia WHERE Id=@BenHocId;
 SELECT @Ten=TenNguoiHoc,@Tuoi=TuoiNguoiHoc FROM dbo.NhuCauHoc WITH(UPDLOCK,HOLDLOCK) WHERE Id=@NhuCauId AND ChuSoHuuId=@BenHocId;
 SELECT @Ten=COALESCE(NULLIF(LTRIM(RTRIM(TenNguoiHoc)),N''),@Ten,@TenTaiKhoan) FROM dbo.YeuCauKetNoiLopHoc WHERE Id=@YeuCauId;
 IF NULLIF(LTRIM(RTRIM(@Ten)),N'') IS NULL THROW 51154,N'Đề xuất chưa có tên người học.',1;
 SET @LopId=NEWID();
 INSERT dbo.LopHoc(Id,YeuCauKetNoiId,GiaSuId,BenHocId,TenLop,MonHocId,MucTieu,SoBuoiTuan,ThoiLuongPhut,HinhThucHoc,DiaDiem,HocPhi,TrangThai,DonViHocPhi,TenNguoiHoc,TuoiNguoiHoc)
 SELECT @LopId,Id,GiaSuId,BenHocId,TenLopDuKien,MonHocId,MucTieu,SoBuoiTuan,ThoiLuongPhut,HinhThucHoc,DiaDiem,HocPhi,'DangHoatDong',DonViHocPhi,@Ten,@Tuoi FROM dbo.YeuCauKetNoiLopHoc WHERE Id=@YeuCauId;
 INSERT dbo.ThanhVienLopHoc(LopHocId,TaiKhoanId,NguoiDeNghiId,TrangThaiDuyet,MucQuyen,DeNghiLuc,DuyetLuc) VALUES(@LopId,@GiaSuId,@GiaSuId,'DaDuyet','ChinhSua',@Now,@Now),(@LopId,@BenHocId,@GiaSuId,'DaDuyet','ChinhSua',@Now,@Now);
 INSERT dbo.CuocHoiThoai(LoaiHoiThoai,GiaSuId,BenHocId,LopHocId,LienHeId) VALUES('TheoLop',@GiaSuId,@BenHocId,@LopId,@LienHeId);
 DECLARE @Start datetimeoffset(0),@StartDate date,@Offset int,@Json nvarchar(max);
 SELECT @Start=BatDauHocLuc FROM dbo.YeuCauKetNoiLopHoc WHERE Id=@YeuCauId;
 SET @StartDate=CONVERT(date,@Start);SET @Offset=DATEPART(TZOFFSET,@Start);
 SELECT @Json=(SELECT c.TenLop AS TieuDe,
 TODATETIMEOFFSET(DATEADD(second,DATEDIFF(second,CONVERT(time(0),'00:00'),s.GioBatDau),DATEADD(day,(s.ThuTrongTuan-((DATEDIFF(day,'19000107',@StartDate)%7+7)%7)+7)%7,CONVERT(datetime2(0),@StartDate))),@Offset) AS BatDauLuc,
 TODATETIMEOFFSET(DATEADD(second,DATEDIFF(second,CONVERT(time(0),'00:00'),s.GioKetThuc),DATEADD(day,(s.ThuTrongTuan-((DATEDIFF(day,'19000107',@StartDate)%7+7)%7)+7)%7,CONVERT(datetime2(0),@StartDate))),@Offset) AS KetThucLuc
 FROM dbo.KhungGioDeXuat s CROSS JOIN dbo.LopHoc c WHERE s.YeuCauKetNoiId=@YeuCauId AND c.Id=@LopId FOR JSON PATH);
 EXEC dbo.usp_ThemLichHocHangLoat @LopHocId=@LopId,@GiaSuId=@GiaSuId,@DanhSachBuoiJson=@Json;
 UPDATE dbo.YeuCauKetNoiLopHoc SET TrangThai='DaChapNhan' WHERE Id=@YeuCauId;
 UPDATE dbo.NhuCauHoc SET TrangThai='DaDong',LyDoDong=N'DaKetNoi',NhacXacNhanLuc=NULL
 WHERE Id=@NhuCauId AND ChuSoHuuId=@BenHocId AND TrangThai='DangMo';
 DECLARE @KetThuc TABLE(Id uniqueidentifier,GiaSuId uniqueidentifier,BenHocId uniqueidentifier);
 UPDATE r SET TrangThai='NhuCauDaKetNoi'
 OUTPUT inserted.Id,inserted.GiaSuId,inserted.BenHocId INTO @KetThuc
 FROM dbo.YeuCauKetNoiLopHoc r
 WHERE r.TrangThai IN('ChoGiaSu','ChoBenHoc') AND r.HetHanLuc>@Now AND r.NhuCauId=@NhuCauId AND r.Id<>@YeuCauId;
 DECLARE @ThongBaoKetThuc TABLE(MaSuKien uniqueidentifier,NguoiNhanId uniqueidentifier,YeuCauId uniqueidentifier);
 INSERT @ThongBaoKetThuc
 SELECT NEWID(),p.NguoiNhanId,k.Id FROM @KetThuc k
 CROSS APPLY(VALUES(k.GiaSuId),(k.BenHocId)) p(NguoiNhanId);
 INSERT dbo.SuKienChoXuLy(Id,LoaiSuKien,DuLieuToiThieu,TaoLuc,TrangThai)
 SELECT b.MaSuKien,N'KetNoi',(SELECT b.NguoiNhanId AS recipient,b.YeuCauId AS target FOR JSON PATH,WITHOUT_ARRAY_WRAPPER),@Now,'ChoXuLy'
 FROM @ThongBaoKetThuc b;
 INSERT dbo.ThongBao(Id,NguoiNhanId,LoaiThongBao,DoiTuongId,NoiDungTomTat,TaoLuc,MaSuKien)
 SELECT NEWID(),NguoiNhanId,'KetNoi',YeuCauId,N'Nhu cầu đã được kết nối. Đề nghị này đã kết thúc.',@Now,MaSuKien
 FROM @ThongBaoKetThuc;
 COMMIT;SELECT * FROM dbo.LopHoc WHERE Id=@LopId;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK;THROW;END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_GuiYeuCauKetNoi
 @LienHeId uniqueidentifier,@BenHocId uniqueidentifier,@LoiNhan nvarchar(256),@NhuCauId uniqueidentifier=NULL
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRAN;
 DECLARE @GiaSuId uniqueidentifier,@Id uniqueidentifier=NEWID(),@Now datetimeoffset(0)=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
 SELECT @GiaSuId=GiaSuId FROM dbo.YeuCauLienHe WITH(UPDLOCK,HOLDLOCK) WHERE Id=@LienHeId AND BenHocId=@BenHocId AND TrangThai='ChapNhan';
 SET @Now=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
 IF @GiaSuId IS NULL OR @LoiNhan IS NULL OR LEN(LTRIM(RTRIM(@LoiNhan)))=0 THROW 51130,N'Liên hệ chưa được chấp nhận hoặc lời nhắn trống.',1;
 IF @NhuCauId IS NOT NULL AND NOT EXISTS(SELECT 1 FROM dbo.NhuCauHoc WHERE Id=@NhuCauId AND ChuSoHuuId=@BenHocId AND LoaiNhuCau='TimGiaSu' AND TrangThai='DangMo') THROW 51131,N'Nhu cầu học không hợp lệ.',1;
 IF @NhuCauId IS NOT NULL AND EXISTS(SELECT 1 FROM dbo.BienPhapQuanTri WITH(UPDLOCK,HOLDLOCK) WHERE LoaiDoiTuong='NhuCauHoc' AND DoiTuongId=@NhuCauId AND Loai='AnNoiDung' AND GoLuc IS NULL) THROW 51138,N'Nhu cầu đang bị ẩn để quản trị xem xét.',1;
 IF EXISTS(SELECT 1 FROM dbo.YeuCauKetNoiLopHoc WHERE LienHeId=@LienHeId AND TrangThai IN ('ChoGiaSu','ChoBenHoc') AND HetHanLuc>@Now) THROW 51132,N'Đang có yêu cầu kết nối chờ phản hồi.',1;
 INSERT dbo.YeuCauKetNoiLopHoc(Id,GiaSuId,BenHocId,NguoiGuiId,NhuCauId,LoiNhan,TrangThai,GuiLuc,HetHanLuc,LienHeId)
 VALUES(@Id,@GiaSuId,@BenHocId,@BenHocId,@NhuCauId,@LoiNhan,'ChoGiaSu',@Now,DATEADD(hour,72,@Now),@LienHeId);
 COMMIT;SELECT * FROM dbo.YeuCauKetNoiLopHoc WHERE Id=@Id;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK;THROW;END CATCH;
END;
GO

SET XACT_ABORT ON;
BEGIN TRANSACTION;
ALTER TABLE dbo.BuoiHoc DROP CONSTRAINT CK_Buoi_ThamDu;
ALTER TABLE dbo.BuoiHoc ADD CONSTRAINT CK_Buoi_ThamDu CHECK(
    (TrangThaiThamDu IS NULL OR TrangThaiThamDu IN('CoMat','VangCoBaoTruoc','VangKhongBaoTruoc'))
    AND (TrangThaiThamDuGiaSu IS NULL OR TrangThaiThamDuGiaSu IN('CoMat','VangCoBaoTruoc','VangKhongBaoTruoc'))
    AND (TrangThaiThamDuBenHoc IS NULL OR TrangThaiThamDuBenHoc IN('CoMat','VangCoBaoTruoc','VangKhongBaoTruoc'))
    AND (KetQuaBuoiHoc IS NULL OR KetQuaBuoiHoc IN('DaDienRa','KhongDienRa'))
    AND (KetQuaBuoiHoc<>'KhongDienRa' OR TrangThaiThamDuGiaSu<>'CoMat' OR TrangThaiThamDuBenHoc<>'CoMat')
    AND (GhiNhanLuc IS NULL OR (NguoiGhiNhanId IS NOT NULL AND KetQuaBuoiHoc IS NOT NULL AND TrangThaiThamDuGiaSu IS NOT NULL AND TrangThaiThamDuBenHoc IS NOT NULL AND (KetQuaBuoiHoc='DaDienRa' OR LEN(LTRIM(RTRIM(ISNULL(NhanXet,N''))))>0))));
COMMIT;
GO
CREATE OR ALTER PROCEDURE dbo.usp_GhiNhanBuoiHoc
 @LichHocId uniqueidentifier,@GiaSuId uniqueidentifier,@KetQuaBuoiHoc varchar(32),@NhanXet nvarchar(max),
 @TrangThaiGiaSu varchar(32),@TrangThaiBenHoc varchar(32),@NoiDung nvarchar(max)=NULL,@RowVersionCu binary(8)=NULL,@CanHocBu bit=0
AS
BEGIN
 SET NOCOUNT ON;SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRAN;
 DECLARE @LopId uniqueidentifier,@Id uniqueidentifier,@Now datetimeoffset(0)=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00'),@Title nvarchar(256);
 SELECT @LopId=LopHocId FROM dbo.LichHoc WHERE Id=@LichHocId;
 IF NOT EXISTS(SELECT 1 FROM dbo.LopHoc WITH(UPDLOCK,HOLDLOCK) WHERE Id=@LopId AND GiaSuId=@GiaSuId) THROW 51146,N'Chỉ gia sư phụ trách được ghi nhận.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.LopHoc WHERE Id=@LopId AND TrangThai='DangHoatDong') THROW 51162,N'Lớp không còn hoạt động.',1;
 SET @Now=TODATETIMEOFFSET(SYSUTCDATETIME(),'+00:00');
 SELECT @Title=TieuDe FROM dbo.LichHoc WITH(UPDLOCK,HOLDLOCK) WHERE Id=@LichHocId AND TrangThai='DaLenLich' AND KetThucLuc<=@Now;
 IF @Title IS NULL THROW 51147,N'Buổi đã hủy hoặc chưa qua giờ kết thúc.',1;
 IF (@KetQuaBuoiHoc='KhongDienRa' AND LEN(LTRIM(RTRIM(ISNULL(@NhanXet,N''))))=0) OR LEN(ISNULL(@NhanXet,N''))>2000 OR LEN(ISNULL(@NoiDung,N''))>10000 THROW 51148,N'Cần nhận xét hoặc lý do không diễn ra.',1;
 IF @KetQuaBuoiHoc NOT IN('DaDienRa','KhongDienRa') OR @TrangThaiGiaSu NOT IN('CoMat','VangCoBaoTruoc','VangKhongBaoTruoc') OR @TrangThaiBenHoc NOT IN('CoMat','VangCoBaoTruoc','VangKhongBaoTruoc')
 OR (@KetQuaBuoiHoc='DaDienRa' AND LEN(LTRIM(RTRIM(ISNULL(@NoiDung,N''))))=0)
 OR (@KetQuaBuoiHoc='KhongDienRa' AND @TrangThaiGiaSu='CoMat' AND @TrangThaiBenHoc='CoMat') THROW 51164,N'Kết quả, nội dung hoặc trạng thái tham dự không hợp lệ.',1;
 SELECT @Id=Id FROM dbo.BuoiHoc WITH(UPDLOCK,HOLDLOCK) WHERE LichHocId=@LichHocId;
 IF @Id IS NULL THROW 51149,N'Không có buổi học; hãy tải lại.',1;
 IF @KetQuaBuoiHoc='KhongDienRa' AND EXISTS(SELECT 1 FROM dbo.BaiTapGiao WITH(HOLDLOCK) WHERE BuoiHocId=@Id AND TrangThai='DaGiao')
    THROW 51164,N'Buổi đã có bài tập công bố. Hãy kiểm tra lại trước khi ghi nhận nghỉ.',1;
 BEGIN
  UPDATE dbo.BuoiHoc SET NguoiGhiNhanId=@GiaSuId,TieuDe=@Title,CanHocBu=CASE WHEN @KetQuaBuoiHoc='KhongDienRa' THEN @CanHocBu ELSE 0 END, TrangThai=CASE WHEN @KetQuaBuoiHoc='DaDienRa' THEN 'DaHoc' ELSE 'DaNghi' END,GhiNhanLuc=@Now,LyDoNghi=CASE WHEN @KetQuaBuoiHoc='KhongDienRa' THEN @NhanXet ELSE NULL END,NguoiThongBaoNghiId=CASE WHEN @KetQuaBuoiHoc='KhongDienRa' THEN @GiaSuId ELSE NULL END,ThongBaoNghiLuc=CASE WHEN @KetQuaBuoiHoc='KhongDienRa' THEN @Now ELSE NULL END, NoiDungGiangDay=@NoiDung,NhanXet=@NhanXet,TrangThaiThamDu=@TrangThaiBenHoc,TrangThaiThamDuGiaSu=@TrangThaiGiaSu,TrangThaiThamDuBenHoc=@TrangThaiBenHoc,KetQuaBuoiHoc=@KetQuaBuoiHoc,CapNhatLuc=@Now,PhienBan=PhienBan+1 WHERE Id=@Id AND RowVersion=@RowVersionCu;
  IF @@ROWCOUNT<>1 THROW 51150,N'Ghi nhận đã thay đổi, hãy tải lại trước khi sửa.',1;
 END;
 COMMIT;SELECT * FROM dbo.BuoiHoc WHERE Id=@Id;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK;THROW;END CATCH;
END;
GO

SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET XACT_ABORT ON;
BEGIN TRANSACTION;
IF OBJECT_ID(N'dbo.LichSuQuyenThanhVien',N'U') IS NULL
BEGIN
 CREATE TABLE dbo.LichSuQuyenThanhVien(
  Id uniqueidentifier NOT NULL CONSTRAINT PK_LichSuQuyenThanhVien PRIMARY KEY,
  ThanhVienId uniqueidentifier NOT NULL,
  NguoiThucHienId uniqueidentifier NOT NULL,
  MucQuyenCu varchar(32) NULL,
  MucQuyenMoi varchar(32) NOT NULL,
  ChoPhepNopBaiCu bit NOT NULL,
  ChoPhepNopBaiMoi bit NOT NULL,
  ThayDoiLuc datetimeoffset NOT NULL,
  CONSTRAINT FK_LichSuQuyen_ThanhVien FOREIGN KEY(ThanhVienId) REFERENCES dbo.ThanhVienLopHoc(Id),
  CONSTRAINT FK_LichSuQuyen_NguoiThucHien FOREIGN KEY(NguoiThucHienId) REFERENCES dbo.AspNetUsers(Id),
  CONSTRAINT CK_LichSuQuyen_Muc CHECK((MucQuyenCu IS NULL OR MucQuyenCu IN('Xem','ChinhSua')) AND MucQuyenMoi IN('Xem','ChinhSua')),
  CONSTRAINT CK_LichSuQuyen_NopBai CHECK(MucQuyenMoi='ChinhSua' OR ChoPhepNopBaiMoi=0)
 );
 CREATE INDEX IX_LichSuQuyen_ThanhVien_ThoiDiem ON dbo.LichSuQuyenThanhVien(ThanhVienId,ThayDoiLuc DESC);
END;
IF DATABASE_PRINCIPAL_ID(N'KLTN_App') IS NOT NULL
BEGIN
 GRANT SELECT,INSERT ON dbo.LichSuQuyenThanhVien TO KLTN_App;
 DENY UPDATE,DELETE ON dbo.LichSuQuyenThanhVien TO KLTN_App;
END;
COMMIT;
GO

SET XACT_ABORT ON;
BEGIN TRANSACTION;
IF COL_LENGTH('dbo.HoSoGiaSuMonDay','MatNaKhoi') IS NULL
    ALTER TABLE dbo.HoSoGiaSuMonDay ADD MatNaKhoi bigint NULL;
IF COL_LENGTH('dbo.HoSoGiaSuMonDay','PhanKhoaHoc') IS NULL
    ALTER TABLE dbo.HoSoGiaSuMonDay ADD PhanKhoaHoc bigint NOT NULL CONSTRAINT DF_MonDay_PhanKhoaHoc DEFAULT (0);
IF COL_LENGTH('dbo.NhuCauHoc','PhanKhoaHoc') IS NULL
    ALTER TABLE dbo.NhuCauHoc ADD PhanKhoaHoc tinyint NOT NULL CONSTRAINT DF_NhuCau_PhanKhoaHoc DEFAULT (0),
        CONSTRAINT CK_NhuCau_PhanKhoaHoc CHECK (PhanKhoaHoc BETWEEN 0 AND 7);
IF COL_LENGTH('dbo.AspNetUsers','PhienBanChinhSach') IS NULL
    ALTER TABLE dbo.AspNetUsers ADD PhienBanChinhSach nvarchar(20) NULL, DongYChinhSachLuc datetimeoffset(7) NULL;
IF NOT EXISTS (SELECT 1 FROM dbo.MonHoc WHERE TenMon = N'Khoa học tự nhiên')
    INSERT dbo.MonHoc (TenMon, DangSuDung) VALUES (N'Khoa học tự nhiên', 1);
IF NOT EXISTS (SELECT 1 FROM dbo.MonHoc WHERE TenMon = N'Tiếng Việt')
    INSERT dbo.MonHoc (TenMon, DangSuDung) VALUES (N'Tiếng Việt', 1);
IF NOT EXISTS (SELECT 1 FROM dbo.MonHoc WHERE TenMon = N'Lịch sử và Địa lí')
    INSERT dbo.MonHoc (TenMon, DangSuDung) VALUES (N'Lịch sử và Địa lí', 1);
EXEC sp_executesql N'
    UPDATE day SET MatNaKhoi = scope.Mask
    FROM dbo.HoSoGiaSuMonDay AS day
    CROSS APPLY (
        SELECT SUM(DISTINCT CONVERT(bigint, POWER(2, grade.Lop - 1))) AS Mask
        FROM (VALUES (1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),(12)) AS grade(Lop)
        WHERE EXISTS (
            SELECT 1 FROM STRING_SPLIT(REPLACE(REPLACE(REPLACE(REPLACE(LOWER(day.PhamViDay), N''lớp'', N''''), N'' '', N''''), N''–'', N''-''), N''—'', N''-''), '','') AS part
            CROSS APPLY (VALUES(CHARINDEX(''-'', part.value))) AS dash(Pos)
            WHERE TRY_CONVERT(int, part.value) = grade.Lop
               OR dash.Pos > 0 AND grade.Lop BETWEEN TRY_CONVERT(int, LEFT(part.value, NULLIF(dash.Pos, 0) - 1))
                   AND TRY_CONVERT(int, SUBSTRING(part.value, dash.Pos + 1, 20))
        )
    ) AS scope
    WHERE day.MatNaKhoi IS NULL AND scope.Mask IS NOT NULL;';
COMMIT;
GO

SET XACT_ABORT ON;
BEGIN TRANSACTION;
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'dbo.LichSuGhiNhanBuoiHoc') AND name=N'CK_LichSuGhiNhanBuoiHoc_3')
    ALTER TABLE dbo.LichSuGhiNhanBuoiHoc DROP CONSTRAINT CK_LichSuGhiNhanBuoiHoc_3;
ALTER TABLE dbo.LichSuGhiNhanBuoiHoc WITH CHECK ADD CONSTRAINT CK_LichSuGhiNhanBuoiHoc_3
    CHECK (KetQuaBuoiHoc='DaDienRa' OR LEN(LTRIM(RTRIM(NhanXet)))>0);
EXEC(N'
CREATE OR ALTER TRIGGER dbo.tr_BuoiHoc_LuuPhienBan ON dbo.BuoiHoc AFTER UPDATE AS
BEGIN
    SET NOCOUNT ON;
    INSERT dbo.LichSuGhiNhanBuoiHoc
        (BuoiHocId,PhienBan,TieuDe,KetQuaBuoiHoc,NoiDungGiangDay,NhanXet,TrangThaiThamDuGiaSu,TrangThaiThamDuBenHoc,NguoiGhiNhanId,GhiNhanLuc,NguoiSuaId,ThayDoiLuc)
    SELECT d.Id,d.PhienBan,d.TieuDe,d.KetQuaBuoiHoc,d.NoiDungGiangDay,COALESCE(d.NhanXet,N''''),
        d.TrangThaiThamDuGiaSu,d.TrangThaiThamDuBenHoc,d.NguoiGhiNhanId,d.GhiNhanLuc,
        COALESCE(i.NguoiGhiNhanId,i.NguoiThongBaoNghiId),i.CapNhatLuc
    FROM deleted d JOIN inserted i ON i.Id=d.Id
    WHERE d.KetQuaBuoiHoc IS NOT NULL AND d.GhiNhanLuc IS NOT NULL;
END;');
COMMIT;
GO

-- BEGIN CHUAN_HOA_DU_LIEU
SET XACT_ABORT ON;
BEGIN TRY
BEGIN TRANSACTION;
IF OBJECT_ID(N'dbo.HoSoGiaSuPhamVi',N'U') IS NOT NULL
    THROW 51230,N'Cấu trúc phạm vi dạy đã được chuyển đổi.',1;
IF EXISTS(SELECT 1 FROM dbo.BaiTapGiao WHERE BuoiHocId IS NULL)
    THROW 51231,N'Cần gắn các bài tập cũ vào buổi học trước khi chuyển đổi.',1;
IF EXISTS(SELECT 1 FROM dbo.BaiTapGiao g JOIN dbo.BuoiHoc b ON b.Id=g.BuoiHocId JOIN dbo.LichHoc l ON l.Id=b.LichHocId WHERE g.LopHocId<>l.LopHocId)
    THROW 51232,N'Lớp của bài tập không khớp buổi học.',1;
IF EXISTS(SELECT 1 FROM dbo.HoSoGiaSuMonDay WHERE MatNaKhoi IS NULL OR MatNaKhoi NOT BETWEEN 1 AND 4095)
    THROW 51233,N'Cần kiểm tra phạm vi dạy trước khi chuyển đổi.',1;
IF EXISTS(SELECT 1 FROM dbo.NhuCauMonHoc m JOIN dbo.NhuCauHoc n ON n.Id=m.NhuCauId WHERE m.MonHocId<>n.MonHocId)
    THROW 51234,N'Môn của nhu cầu không khớp dữ liệu liên kết.',1;
ALTER TABLE dbo.NhatKyQuanTri ALTER COLUMN ThoiDiem datetimeoffset(7) NOT NULL;

CREATE TABLE dbo.HoSoGiaSuPhamVi(
    HoSoGiaSuId uniqueidentifier NOT NULL,
    MonHocId int NOT NULL,
    KhoiLop tinyint NOT NULL,
    PhanKienThuc tinyint NOT NULL,
    CONSTRAINT PK_HoSoGiaSuPhamVi PRIMARY KEY(HoSoGiaSuId,MonHocId,KhoiLop,PhanKienThuc),
    CONSTRAINT FK_HoSoGiaSuPhamVi_MonDay FOREIGN KEY(HoSoGiaSuId,MonHocId)
        REFERENCES dbo.HoSoGiaSuMonDay(HoSoGiaSuId,MonHocId) ON DELETE CASCADE,
    CONSTRAINT CK_HoSoGiaSuPhamVi_Khoi CHECK(KhoiLop BETWEEN 1 AND 12),
    CONSTRAINT CK_HoSoGiaSuPhamVi_Phan CHECK(PhanKienThuc BETWEEN 0 AND 3)
);
CREATE INDEX IX_HoSoGiaSuPhamVi_TimKiem ON dbo.HoSoGiaSuPhamVi(MonHocId,KhoiLop,PhanKienThuc,HoSoGiaSuId);
INSERT dbo.HoSoGiaSuPhamVi(HoSoGiaSuId,MonHocId,KhoiLop,PhanKienThuc)
SELECT d.HoSoGiaSuId,d.MonHocId,g.Khoi,p.Phan
FROM dbo.HoSoGiaSuMonDay d
CROSS JOIN (VALUES(1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),(12))g(Khoi)
CROSS JOIN (VALUES(0),(1),(2),(3))p(Phan)
WHERE (d.MatNaKhoi & CONVERT(bigint,POWER(2,g.Khoi-1)))<>0
  AND ((p.Phan=0 AND (d.PhanKhoaHoc & CONVERT(bigint,7)*CONVERT(bigint,POWER(CONVERT(bigint,2),(g.Khoi-1)*3)))=0)
       OR (p.Phan>0 AND (d.PhanKhoaHoc & CONVERT(bigint,POWER(CONVERT(bigint,2),(g.Khoi-1)*3+p.Phan-1)))<>0));
IF EXISTS(SELECT 1 FROM dbo.HoSoGiaSuMonDay d WHERE NOT EXISTS(SELECT 1 FROM dbo.HoSoGiaSuPhamVi p WHERE p.HoSoGiaSuId=d.HoSoGiaSuId AND p.MonHocId=d.MonHocId))
    THROW 51235,N'Chưa chuyển đủ phạm vi dạy.',1;

DROP TRIGGER IF EXISTS dbo.tr_BaiTapGiao_CungLop;
DROP TRIGGER IF EXISTS dbo.tr_BaiTap_Buoi;
DECLARE @drop nvarchar(max)=N'';
SELECT @drop+=N'ALTER TABLE dbo.'+QUOTENAME(OBJECT_NAME(d.parent_object_id))+N' DROP CONSTRAINT '+QUOTENAME(d.name)+N';'
FROM sys.default_constraints d JOIN sys.columns c ON c.object_id=d.parent_object_id AND c.column_id=d.parent_column_id
WHERE d.parent_object_id=OBJECT_ID(N'dbo.HoSoGiaSuMonDay') AND c.name IN('PhamViDay','MatNaKhoi','PhanKhoaHoc');
SELECT @drop+=N'DROP INDEX '+QUOTENAME(i.name)+N' ON dbo.HoSoGiaSuMonDay;'
FROM sys.indexes i WHERE i.object_id=OBJECT_ID(N'dbo.HoSoGiaSuMonDay') AND i.is_primary_key=0 AND EXISTS(
 SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id
 WHERE ic.object_id=i.object_id AND ic.index_id=i.index_id AND c.name IN('PhamViDay','MatNaKhoi','PhanKhoaHoc'));
EXEC sys.sp_executesql @drop;
ALTER TABLE dbo.HoSoGiaSuMonDay DROP COLUMN PhamViDay,MatNaKhoi,PhanKhoaHoc;
CREATE INDEX IX_MonDay_Search ON dbo.HoSoGiaSuMonDay(MonHocId,DonViHocPhi,HocPhiDeXuat) INCLUDE(HoSoGiaSuId);
ALTER TABLE dbo.BaiTapGiao DROP CONSTRAINT FK_BaiTapGiao_LopHocId;
ALTER TABLE dbo.BaiTapGiao DROP COLUMN LopHocId;
ALTER TABLE dbo.BaiTapGiao ALTER COLUMN BuoiHocId uniqueidentifier NOT NULL;
DROP TABLE dbo.NhuCauMonHoc;

EXEC sys.sp_executesql N'CREATE OR ALTER VIEW dbo.vw_HoSoGiaSuMonDay AS
SELECT d.HoSoGiaSuId,d.MonHocId,d.HocPhiDeXuat,d.DonViHocPhi,d.MinhChungId,
       COALESCE(k.PhamViDay,N'''') PhamViDay,COALESCE(k.MatNaKhoi,CONVERT(bigint,0)) MatNaKhoi,
       COALESCE(p.PhanKhoaHoc,CONVERT(bigint,0)) PhanKhoaHoc
FROM dbo.HoSoGiaSuMonDay d
OUTER APPLY(SELECT STRING_AGG(CONVERT(nvarchar(max),N''Lớp ''+CONVERT(nvarchar(2),g.KhoiLop)),N'', '') WITHIN GROUP(ORDER BY g.KhoiLop) PhamViDay,
                  SUM(CONVERT(bigint,POWER(CONVERT(bigint,2),g.KhoiLop-1))) MatNaKhoi
            FROM(SELECT DISTINCT KhoiLop FROM dbo.HoSoGiaSuPhamVi x WHERE x.HoSoGiaSuId=d.HoSoGiaSuId AND x.MonHocId=d.MonHocId)g)k
OUTER APPLY(SELECT SUM(CONVERT(bigint,POWER(CONVERT(bigint,2),(x.KhoiLop-1)*3+x.PhanKienThuc-1))) PhanKhoaHoc
            FROM dbo.HoSoGiaSuPhamVi x WHERE x.HoSoGiaSuId=d.HoSoGiaSuId AND x.MonHocId=d.MonHocId AND x.PhanKienThuc>0)p;';

EXEC sys.sp_executesql N'CREATE OR ALTER VIEW dbo.vw_BaiTapGiao AS
SELECT g.Id,l.LopHocId,g.BuoiHocId,g.NguoiGiaoId,g.TieuDe,g.NoiDung,g.HanNopLuc,g.TieuChiCham,g.RowVersion,g.TrangThai
FROM dbo.BaiTapGiao g JOIN dbo.BuoiHoc b ON b.Id=g.BuoiHocId JOIN dbo.LichHoc l ON l.Id=b.LichHocId;';

EXEC sys.sp_executesql N'CREATE OR ALTER TRIGGER dbo.tr_BaiTap_Buoi ON dbo.BaiTapGiao AFTER INSERT,UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON d.Id=i.Id WHERE i.BuoiHocId<>d.BuoiHocId)
    THROW 51165,N''Bài tập đã gắn buổi học không được chuyển sang buổi khác.'',1;
 IF EXISTS(SELECT 1 FROM inserted i JOIN dbo.BuoiHoc b ON b.Id=i.BuoiHocId JOIN dbo.LichHoc l ON l.Id=b.LichHocId JOIN dbo.LopHoc c ON c.Id=l.LopHocId WHERE i.NguoiGiaoId<>c.GiaSuId)
    THROW 51165,N''Chỉ gia sư của lớp được giao bài.'',1;
END;';

EXEC sys.sp_executesql N'CREATE OR ALTER TRIGGER dbo.tr_HoSoGiaSuPhamVi_HopLe ON dbo.HoSoGiaSuPhamVi AFTER INSERT,UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i JOIN dbo.MonHoc m ON m.Id=i.MonHocId WHERE
    (m.TenMon=N''Khoa học tự nhiên'' AND (i.KhoiLop NOT BETWEEN 6 AND 9 OR i.PhanKienThuc=0)) OR
    (m.TenMon<>N''Khoa học tự nhiên'' AND i.PhanKienThuc<>0))
    THROW 51236,N''Phần kiến thức không phù hợp môn và khối lớp.'',1;
END;';

EXEC sys.sp_executesql N'CREATE OR ALTER VIEW dbo.vw_TienDoBaiTap AS
SELECT g.Id AS BaiTapGiaoId, g.LopHocId, g.TieuDe, g.HanNopLuc,
       n.Id AS BaiTapNopMoiNhatId, n.LanNop, n.NopLuc, k.Diem, k.NhanXet, k.ChamLuc
FROM dbo.vw_BaiTapGiao g
OUTER APPLY (SELECT TOP(1) * FROM dbo.BaiTapNop x WHERE x.BaiTapGiaoId=g.Id ORDER BY x.LanNop DESC) n
LEFT JOIN dbo.KetQuaChamBai k ON k.BaiTapNopId=n.Id;
';

EXEC sys.sp_executesql N'/* Giữ chữ ký để phát hiện caller cũ; lịch rảnh gia sư không còn là bộ lọc. MVC dùng LINQ. */
CREATE OR ALTER PROCEDURE dbo.usp_TimKiemGiaSu
 @TuKhoa nvarchar(256)=NULL,@MonHocId int=NULL,@KhuVuc nvarchar(256)=NULL,@HocPhiToiDa decimal(18,2)=NULL,@DonViHocPhi varchar(16)=NULL,
 @KhoiLop nvarchar(256)=NULL,@HinhThucHoc varchar(32)=NULL,@ThuTrongTuan tinyint=NULL,@GioBatDau time(0)=NULL,@GioKetThuc time(0)=NULL,
 @SapXep varchar(16)=''MoiNhat'',@Trang int=1,@KichThuocTrang int=20
AS
BEGIN
 SET NOCOUNT ON;
 IF @Trang<1 OR @KichThuocTrang NOT BETWEEN 1 AND 100 THROW 51100,N''Phân trang không hợp lệ.'',1;
 IF @SapXep NOT IN(''MoiNhat'',''Ten'',''HocPhiTang'',''HocPhiGiam'') THROW 51101,N''Sắp xếp không hợp lệ.'',1;
 IF @ThuTrongTuan IS NOT NULL OR @GioBatDau IS NOT NULL OR @GioKetThuc IS NOT NULL THROW 51202,N''Hồ sơ gia sư không dùng bộ lọc lịch rảnh.'',1;
 IF (@HocPhiToiDa IS NOT NULL OR @SapXep IN(''HocPhiTang'',''HocPhiGiam'')) AND ISNULL(@DonViHocPhi,'''') NOT IN(''VND/Gio'',''VND/Buoi'') THROW 51102,N''Chọn đúng đơn vị học phí.'',1;
 ;WITH Results AS(
 SELECT h.Id,h.GiaSuId,u.HoTen,h.TrinhDo,h.ChuyenMon,h.KinhNghiem,h.MoTa,h.KhuVuc,h.DayTrucTuyen,h.DayTrucTiep,h.DuyetLuc,p.Fee
 FROM dbo.HoSoGiaSu h JOIN dbo.NguoiThamGia u ON u.Id=h.GiaSuId AND u.LoaiNguoi=''GiaSu''
 CROSS APPLY(SELECT MIN(d.HocPhiDeXuat) Fee,COUNT(*) Matches FROM dbo.vw_HoSoGiaSuMonDay d JOIN dbo.MonHoc m ON m.Id=d.MonHocId AND m.DangSuDung=1
 WHERE d.HoSoGiaSuId=h.Id AND(@MonHocId IS NULL OR d.MonHocId=@MonHocId) AND(@KhoiLop IS NULL OR d.PhamViDay COLLATE Vietnamese_100_CI_AS LIKE N''%''+@KhoiLop+N''%'')
 AND(@HocPhiToiDa IS NULL OR(d.HocPhiDeXuat<=@HocPhiToiDa AND d.DonViHocPhi=@DonViHocPhi))
 AND(@SapXep NOT IN(''HocPhiTang'',''HocPhiGiam'') OR d.DonViHocPhi=@DonViHocPhi))p
 WHERE h.DangHienThi=1 AND h.TrangThaiDuyet=''DaDuyet'' AND(h.DayTrucTuyen=1 OR h.DayTrucTiep=1) AND p.Matches>0
 AND NOT EXISTS(SELECT 1 FROM dbo.vw_HoSoGiaSuMonDay bad LEFT JOIN dbo.MonHoc m ON m.Id=bad.MonHocId WHERE bad.HoSoGiaSuId=h.Id AND(bad.HocPhiDeXuat IS NULL OR bad.DonViHocPhi IS NULL OR m.DangSuDung<>1))
 AND EXISTS(SELECT 1 FROM dbo.GiaSu g WHERE g.TaiKhoanId=h.GiaSuId)
 AND(@KhuVuc IS NULL OR h.KhuVuc COLLATE Vietnamese_100_CI_AS LIKE N''%''+LTRIM(RTRIM(@KhuVuc))+N''%'')
 AND(@HinhThucHoc IS NULL OR(@HinhThucHoc=''TrucTuyen'' AND h.DayTrucTuyen=1) OR(@HinhThucHoc=''TrucTiep'' AND h.DayTrucTiep=1))
 AND(@TuKhoa IS NULL OR u.HoTen COLLATE Vietnamese_100_CI_AS LIKE N''%''+@TuKhoa+N''%'' OR h.ChuyenMon COLLATE Vietnamese_100_CI_AS LIKE N''%''+@TuKhoa+N''%''
 OR EXISTS(SELECT 1 FROM dbo.vw_HoSoGiaSuMonDay d JOIN dbo.MonHoc m ON m.Id=d.MonHocId WHERE d.HoSoGiaSuId=h.Id AND m.TenMon COLLATE Vietnamese_100_CI_AS LIKE N''%''+@TuKhoa+N''%'')))
 SELECT *,COUNT_BIG(*) OVER() TongKetQua FROM Results ORDER BY CASE WHEN @SapXep=''Ten'' THEN HoTen END,CASE WHEN @SapXep=''HocPhiTang'' THEN Fee END,CASE WHEN @SapXep=''HocPhiGiam'' THEN Fee END DESC,DuyetLuc DESC,Id
 OFFSET (CONVERT(bigint,@Trang)-1)*@KichThuocTrang ROWS FETCH NEXT @KichThuocTrang ROWS ONLY;
END;
';

EXEC sys.sp_executesql N'
CREATE OR ALTER PROCEDURE dbo.usp_NopBaiTap
 @BaiTapGiaoId uniqueidentifier,@NguoiNopId uniqueidentifier,@MaThaoTac uniqueidentifier,@NoiDung nvarchar(max)=NULL
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 BEGIN TRY
  BEGIN TRANSACTION;
  DECLARE @LopId uniqueidentifier,@Lan int,@Id uniqueidentifier;
  SELECT @LopId=l.LopHocId FROM dbo.BaiTapGiao g WITH(UPDLOCK,HOLDLOCK) JOIN dbo.BuoiHoc b ON b.Id=g.BuoiHocId JOIN dbo.LichHoc l ON l.Id=b.LichHocId WHERE g.Id=@BaiTapGiaoId;
  IF @LopId IS NULL THROW 51032,N''Bài giao không tồn tại.'',1;
  IF NOT EXISTS(SELECT 1 FROM dbo.LopHoc c WITH(UPDLOCK,HOLDLOCK)
   WHERE c.Id=@LopId AND c.GiaSuId<>@NguoiNopId AND (c.BenHocId=@NguoiNopId OR EXISTS(
    SELECT 1 FROM dbo.ThanhVienLopHoc m WHERE m.LopHocId=c.Id AND m.TaiKhoanId=@NguoiNopId
    AND m.TrangThaiDuyet=''DaDuyet'' AND m.RoiLopLuc IS NULL AND m.MucQuyen=''ChinhSua'' AND m.ChoPhepNopBai=1 AND EXISTS(SELECT 1 FROM dbo.LienKetPhuHuynhHocSinh lk WITH(HOLDLOCK) WHERE lk.Id=m.LienKetId AND lk.TrangThai=''DaLienKet'' AND lk.KetThucLuc IS NULL))))
   THROW 51160,N''Không có quyền nộp bài trong lớp.'',1;
  IF NOT EXISTS(SELECT 1 FROM dbo.LopHoc WHERE Id=@LopId AND TrangThai=''DangHoatDong'') THROW 51162,N''Lớp không còn hoạt động.'',1;
  IF NOT EXISTS(SELECT 1 FROM dbo.BaiTapGiao WHERE Id=@BaiTapGiaoId AND TrangThai=''DaGiao'') THROW 51164,N''Bài tập chưa được giao.'',1;
  IF @MaThaoTac IS NULL OR @MaThaoTac=''00000000-0000-0000-0000-000000000000'' OR LEN(ISNULL(@NoiDung,N''''))>10000 THROW 51164,N''Mã thao tác hoặc nội dung bài làm không hợp lệ.'',1;
  SELECT @Id=Id FROM dbo.BaiTapNop WHERE NguoiNopId=@NguoiNopId AND MaThaoTac=@MaThaoTac;
  IF @Id IS NOT NULL
  BEGIN
   IF NOT EXISTS(SELECT 1 FROM dbo.BaiTapNop WHERE Id=@Id AND BaiTapGiaoId=@BaiTapGiaoId AND ISNULL(NoiDung,N'''')=ISNULL(@NoiDung,N'''')) THROW 51033,N''Mã thao tác đã dùng với dữ liệu khác.'',1;
   COMMIT; SELECT * FROM dbo.BaiTapNop WHERE Id=@Id; RETURN;
  END;
  IF EXISTS(SELECT 1 FROM dbo.BaiTapNop n JOIN dbo.KetQuaChamBai k ON k.BaiTapNopId=n.Id WHERE n.BaiTapGiaoId=@BaiTapGiaoId)
    THROW 51034,N''Bài đã chấm; không nhận lần nộp mới.'',1;
  SELECT @Lan=ISNULL(MAX(LanNop),0)+1 FROM dbo.BaiTapNop WHERE BaiTapGiaoId=@BaiTapGiaoId;
  SET @Id=NEWID();
  INSERT dbo.BaiTapNop(Id,BaiTapGiaoId,NguoiNopId,NoiDung,MaThaoTac,LanNop) VALUES(@Id,@BaiTapGiaoId,@NguoiNopId,@NoiDung,@MaThaoTac,@Lan);
  COMMIT; SELECT * FROM dbo.BaiTapNop WHERE Id=@Id;
 END TRY
 BEGIN CATCH
  IF XACT_STATE()<>0 ROLLBACK; THROW;
 END CATCH;
END;
';

EXEC sys.sp_executesql N'CREATE OR ALTER PROCEDURE dbo.usp_ChamBaiTap
 @BaiTapNopId uniqueidentifier,@NguoiChamId uniqueidentifier,@Diem decimal(18,6)=NULL,
 @NhanXet nvarchar(max)=N'''',@RowVersionCu binary(8)=NULL
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 BEGIN TRY
  BEGIN TRANSACTION;
  DECLARE @Giao uniqueidentifier,@LopId uniqueidentifier,@Id uniqueidentifier;
  SELECT @Giao=BaiTapGiaoId FROM dbo.BaiTapNop WHERE Id=@BaiTapNopId;
  SELECT @LopId=l.LopHocId FROM dbo.BaiTapGiao g WITH(UPDLOCK,HOLDLOCK) JOIN dbo.BuoiHoc b ON b.Id=g.BuoiHocId JOIN dbo.LichHoc l ON l.Id=b.LichHocId WHERE g.Id=@Giao;
  IF @LopId IS NULL THROW 51035,N''Bài nộp không tồn tại.'',1;
  IF NOT EXISTS(SELECT 1 FROM dbo.LopHoc WITH(UPDLOCK,HOLDLOCK) WHERE Id=@LopId AND GiaSuId=@NguoiChamId) THROW 51161,N''Chỉ gia sư phụ trách được chấm bài.'',1;
  IF NOT EXISTS(SELECT 1 FROM dbo.LopHoc WHERE Id=@LopId AND TrangThai=''DangHoatDong'') THROW 51162,N''Lớp không còn hoạt động.'',1;
  IF @NhanXet IS NULL OR LEN(LTRIM(RTRIM(@NhanXet)))=0 OR LEN(@NhanXet)>2000 THROW 51164,N''Cần nhận xét tối đa 2000 ký tự.'',1;
  IF @Diem IS NOT NULL AND (@Diem NOT BETWEEN 0 AND 10 OR @Diem<>ROUND(@Diem,2)) THROW 51036,N''Điểm bài tập từ 0 đến 10.'',1;
  IF EXISTS(SELECT 1 FROM dbo.BaiTapNop n JOIN dbo.BaiTapNop c ON c.Id=@BaiTapNopId WHERE n.BaiTapGiaoId=@Giao AND n.LanNop>c.LanNop)
    THROW 51037,N''Chỉ chấm lần nộp mới nhất.'',1;
  SELECT @Id=Id FROM dbo.KetQuaChamBai WHERE BaiTapNopId=@BaiTapNopId;
  IF @Id IS NULL
  BEGIN
   IF @RowVersionCu IS NOT NULL THROW 51038,N''Kết quả không còn tồn tại.'',1;
   SET @Id=NEWID(); INSERT dbo.KetQuaChamBai(Id,BaiTapNopId,NguoiChamId,Diem,NhanXet) VALUES(@Id,@BaiTapNopId,@NguoiChamId,@Diem,@NhanXet);
  END
  ELSE
  BEGIN
   UPDATE dbo.KetQuaChamBai SET NguoiChamId=@NguoiChamId,Diem=@Diem,NhanXet=@NhanXet,ChamLuc=TODATETIMEOFFSET(SYSUTCDATETIME(),''+00:00'') WHERE Id=@Id AND RowVersion=@RowVersionCu;
   IF @@ROWCOUNT<>1 THROW 51039,N''Kết quả đã thay đổi; tải lại trước khi sửa.'',1;
  END;
  COMMIT; SELECT * FROM dbo.KetQuaChamBai WHERE Id=@Id;
 END TRY
 BEGIN CATCH
  IF XACT_STATE()<>0 ROLLBACK; THROW;
 END CATCH;
END;
';

EXEC sys.sp_executesql N'CREATE OR ALTER PROCEDURE dbo.usp_GuiDeXuatLop
 @LienHeId uniqueidentifier,@GiaSuId uniqueidentifier,@TenLop nvarchar(256),@MonHocId int,@MucTieu nvarchar(2000),
 @SoBuoiTuan int,@ThoiLuongPhut int,@BatDauHocLuc datetimeoffset(0),@HinhThucHoc varchar(32),
 @HocPhi decimal(18,2),@DonViHocPhi varchar(16),@KhungGioJson nvarchar(max),
 @DiaDiem nvarchar(500)=NULL,@NhuCauId uniqueidentifier=NULL,@YeuCauId uniqueidentifier=NULL,@RowVersionCu binary(8)=NULL,@NguoiThucHienId uniqueidentifier=NULL,@TenNguoiHoc nvarchar(256)=NULL
AS
BEGIN
 SET NOCOUNT ON;SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRAN;
 DECLARE @BenHocId uniqueidentifier,@Now datetimeoffset(0)=TODATETIMEOFFSET(SYSUTCDATETIME(),''+00:00'');
 SELECT @BenHocId=BenHocId FROM dbo.YeuCauLienHe WITH(UPDLOCK,HOLDLOCK) WHERE Id=@LienHeId AND GiaSuId=@GiaSuId AND TrangThai=''ChapNhan'';
 SET @Now=TODATETIMEOFFSET(SYSUTCDATETIME(),''+00:00'');
 IF @BenHocId IS NULL THROW 51133,N''Liên hệ chưa được chấp nhận.'',1;
 SET @NguoiThucHienId=COALESCE(@NguoiThucHienId,@GiaSuId);
 IF @NguoiThucHienId<>@GiaSuId THROW 51140,N''Chỉ gia sư được gửi đề xuất lớp.'',1;
 IF NULLIF(LTRIM(RTRIM(@TenNguoiHoc)),N'''') IS NULL THROW 51137,N''Nhập tên người học.'',1;
 DECLARE @Cho varchar(32)=CASE WHEN @NguoiThucHienId=@GiaSuId THEN ''ChoBenHoc'' ELSE ''ChoGiaSu'' END;
 IF EXISTS(SELECT 1 FROM dbo.AspNetUsers WITH(UPDLOCK,HOLDLOCK) WHERE Id IN(@GiaSuId,@BenHocId) AND TrangThai<>''HoatDong'') THROW 51140,N''Tài khoản hiện không hoạt động.'',1;
 IF EXISTS(SELECT 1 FROM dbo.LopHoc WITH(UPDLOCK,HOLDLOCK) WHERE GiaSuId=@GiaSuId AND BenHocId=@BenHocId AND TrangThai=''DangHoatDong'') THROW 51138,N''Hai bên đã có lớp đang hoạt động.'',1;
 IF @BatDauHocLuc<=@Now THROW 51137,N''Ngày bắt đầu phải ở tương lai.'',1;
 IF @HocPhi<>ROUND(@HocPhi,0) THROW 51137,N''Học phí phải là số VND nguyên không âm.'',1;
 IF @HinhThucHoc NOT IN(''TrucTuyen'',''TrucTiep'') OR (@HinhThucHoc=''TrucTiep'' AND NULLIF(LTRIM(RTRIM(@DiaDiem)),N'''') IS NULL) THROW 51137,N''Chọn hình thức và địa điểm học hợp lệ.'',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.HoSoGiaSu h JOIN dbo.HoSoGiaSuMonDay m ON m.HoSoGiaSuId=h.Id WHERE h.GiaSuId=@GiaSuId AND m.MonHocId=@MonHocId) THROW 51134,N''Môn học chưa đăng ký trong hồ sơ gia sư.'',1;
 IF @NhuCauId IS NOT NULL AND NOT EXISTS(SELECT 1 FROM dbo.NhuCauHoc n WITH(UPDLOCK,HOLDLOCK) WHERE n.Id=@NhuCauId AND n.ChuSoHuuId=@BenHocId AND n.TrangThai=''DangMo'' AND n.MonHocId=@MonHocId) THROW 51131,N''Môn đề xuất không thuộc nhu cầu học đang mở.'',1;
 IF @NhuCauId IS NOT NULL AND EXISTS(SELECT 1 FROM dbo.BienPhapQuanTri WITH(UPDLOCK,HOLDLOCK) WHERE LoaiDoiTuong=''NhuCauHoc'' AND DoiTuongId=@NhuCauId AND Loai=''AnNoiDung'' AND GoLuc IS NULL) THROW 51138,N''Nhu cầu đang bị ẩn để quản trị xem xét.'',1;
 IF ISJSON(@KhungGioJson)<>1 THROW 51135,N''Lịch đề xuất phải là danh sách khung giờ hợp lệ.'',1;
 DECLARE @Slots TABLE(Thu tinyint NOT NULL,BatDau time(0) NOT NULL,KetThuc time(0) NOT NULL);
 INSERT @Slots SELECT ThuTrongTuan,GioBatDau,GioKetThuc FROM OPENJSON(@KhungGioJson) WITH(ThuTrongTuan tinyint,GioBatDau time(0),GioKetThuc time(0));
 IF NOT EXISTS(SELECT 1 FROM @Slots) OR EXISTS(SELECT 1 FROM @Slots WHERE Thu>6 OR BatDau>=KetThuc OR DATEDIFF(second,BatDau,KetThuc)<>@ThoiLuongPhut*60) OR (SELECT COUNT(*) FROM @Slots)<>@SoBuoiTuan THROW 51136,N''Số khung giờ, thời lượng hoặc thứ chưa hợp lệ.'',1;
 IF @HocPhi IS NULL OR @HocPhi<0 OR @DonViHocPhi IS NULL OR @DonViHocPhi NOT IN (''VND/Gio'',''VND/Buoi'') OR @SoBuoiTuan NOT BETWEEN 1 AND 7 OR @ThoiLuongPhut NOT BETWEEN 1 AND 480 OR @TenLop IS NULL OR LEN(LTRIM(RTRIM(@TenLop)))=0 THROW 51137,N''Điều kiện lớp hoặc học phí chưa hợp lệ.'',1;
 IF @YeuCauId IS NULL
 BEGIN
  IF EXISTS(SELECT 1 FROM dbo.YeuCauKetNoiLopHoc WHERE LienHeId=@LienHeId AND TrangThai IN (''ChoGiaSu'',''ChoBenHoc'') AND HetHanLuc>@Now) THROW 51138,N''Đang có yêu cầu chờ; phản hồi trên yêu cầu đó.'',1;
  SET @YeuCauId=NEWID();
  INSERT dbo.YeuCauKetNoiLopHoc(Id,GiaSuId,BenHocId,NguoiGuiId,NhuCauId,TrangThai,GuiLuc,HetHanLuc,TenLopDuKien,MonHocId,MucTieu,SoBuoiTuan,ThoiLuongPhut,BatDauHocLuc,HinhThucHoc,DiaDiem,HocPhi,DonViHocPhi,LienHeId,NguoiDeXuatId,DeXuatLuc)
  VALUES(@YeuCauId,@GiaSuId,@BenHocId,@NguoiThucHienId,@NhuCauId,@Cho,@Now,DATEADD(hour,72,@Now),@TenLop,@MonHocId,@MucTieu,@SoBuoiTuan,@ThoiLuongPhut,@BatDauHocLuc,@HinhThucHoc,@DiaDiem,@HocPhi,@DonViHocPhi,@LienHeId,@NguoiThucHienId,@Now);
 END
 ELSE
 BEGIN
  DECLARE @LockedId uniqueidentifier;
  SELECT @LockedId=Id FROM dbo.YeuCauKetNoiLopHoc WITH(UPDLOCK,HOLDLOCK) WHERE Id=@YeuCauId;
  SET @Now=TODATETIMEOFFSET(SYSUTCDATETIME(),''+00:00'');
  IF EXISTS(SELECT 1 FROM dbo.YeuCauKetNoiLopHoc WHERE Id=@YeuCauId AND NguoiGuiId=@BenHocId AND NhuCauId IS NOT NULL AND (NhuCauId<>@NhuCauId OR @NhuCauId IS NULL)) THROW 51139,N''Giữ nhu cầu đã được bên học gửi.'',1;
  UPDATE dbo.YeuCauKetNoiLopHoc SET TrangThai=@Cho,NhuCauId=@NhuCauId,TenLopDuKien=@TenLop,MonHocId=@MonHocId,MucTieu=@MucTieu,SoBuoiTuan=@SoBuoiTuan,ThoiLuongPhut=@ThoiLuongPhut,BatDauHocLuc=@BatDauHocLuc,HinhThucHoc=@HinhThucHoc,DiaDiem=@DiaDiem,HocPhi=@HocPhi,DonViHocPhi=@DonViHocPhi,NguoiDeXuatId=@NguoiThucHienId,DeXuatLuc=@Now,HetHanLuc=DATEADD(hour,72,@Now)
  WHERE Id=@YeuCauId AND LienHeId=@LienHeId AND GiaSuId=@GiaSuId AND (NguoiDeXuatId=@NguoiThucHienId OR TrangThai=''ChoGiaSu'') AND TrangThai IN (''ChoGiaSu'',''ChoBenHoc'') AND HetHanLuc>@Now AND RowVersion=@RowVersionCu;
  IF @@ROWCOUNT<>1 THROW 51139,N''Yêu cầu đã đổi phiên bản, hết hạn hoặc không thuộc gia sư.'',1;
 END;
 UPDATE dbo.YeuCauKetNoiLopHoc SET TenNguoiHoc=LTRIM(RTRIM(@TenNguoiHoc)) WHERE Id=@YeuCauId;
 DELETE dbo.KhungGioDeXuat WHERE YeuCauKetNoiId=@YeuCauId;
 INSERT dbo.KhungGioDeXuat(YeuCauKetNoiId,ThuTrongTuan,GioBatDau,GioKetThuc) SELECT @YeuCauId,Thu,BatDau,KetThuc FROM @Slots;
 COMMIT;SELECT * FROM dbo.YeuCauKetNoiLopHoc WHERE Id=@YeuCauId;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK;THROW;END CATCH;
END;
';

IF DATABASE_PRINCIPAL_ID(N'KLTN_App') IS NOT NULL
BEGIN
 GRANT SELECT ON dbo.vw_HoSoGiaSuMonDay TO KLTN_App;
 GRANT SELECT ON dbo.vw_BaiTapGiao TO KLTN_App;
 GRANT SELECT,INSERT,UPDATE,DELETE ON dbo.HoSoGiaSuPhamVi TO KLTN_App;
END;
IF (SELECT COUNT(*) FROM sys.tables WHERE is_ms_shipped=0)<>50
    THROW 51237,N'Số bảng sau chuyển đổi không khớp thiết kế.',1;
COMMIT;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
-- END CHUAN_HOA_DU_LIEU
GO

IF COL_LENGTH('dbo.ThongBao', 'DaXemLuc') IS NULL
    ALTER TABLE dbo.ThongBao ADD DaXemLuc datetimeoffset(7) NULL;
GO

BEGIN TRY
 BEGIN TRAN;
 INSERT dbo.CuocHoiThoai(Id,LoaiHoiThoai,GiaSuId,BenHocId,LienHeId,TaoLuc)
 SELECT NEWID(),'TruocKetNoi',h.GiaSuId,h.BenHocId,h.Id,COALESCE(h.PhanHoiLuc,h.GuiLuc)
 FROM dbo.YeuCauLienHe h WITH (UPDLOCK,HOLDLOCK)
 WHERE h.TrangThai='ChapNhan'
 AND NOT EXISTS(SELECT 1 FROM dbo.CuocHoiThoai c WITH (UPDLOCK,HOLDLOCK) WHERE c.LienHeId=h.Id AND c.LoaiHoiThoai='TruocKetNoi');

 INSERT dbo.TinNhan(Id,CuocHoiThoaiId,NguoiGuiId,NoiDung,GuiLuc,MaThaoTac)
 SELECT NEWID(),c.Id,h.NguoiGuiId,h.LoiNhan,h.GuiLuc,h.Id
 FROM dbo.YeuCauLienHe h JOIN dbo.CuocHoiThoai c ON c.LienHeId=h.Id AND c.LoaiHoiThoai='TruocKetNoi'
 WHERE h.TrangThai='ChapNhan' AND LEN(LTRIM(RTRIM(h.LoiNhan)))>0
 AND NOT EXISTS(SELECT 1 FROM dbo.TinNhan t WITH (UPDLOCK,HOLDLOCK) WHERE t.NguoiGuiId=h.NguoiGuiId AND t.MaThaoTac=h.Id);
 COMMIT;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
GO

IF (SELECT COUNT(*) FROM sys.tables WHERE is_ms_shipped=0) <> 50
    THROW 51211,N'Bộ cài chưa tạo đủ 50 bảng. Kiểm tra lỗi ở các batch trước.',1;
SELECT DB_NAME() AS DatabaseDaTao,COUNT(*) AS SoBang FROM sys.tables WHERE is_ms_shipped=0;
GO
SET NOEXEC OFF;
GO

# Database EduConnect

[00_EduConnect_Full.sql](00_EduConnect_Full.sql) là bộ cài SQL duy nhất. File tạo CSDL với 50 bảng, Identity, chỉ mục, ràng buộc, trigger và các procedure nghiệp vụ hiện hành. NguoiThamGia là view đọc tài khoản và vai trò, không phải bảng để ghi dữ liệu.

## Cài mới

```powershell
.\Database\Setup.ps1 -Server localhost
```

Tên mặc định là KLTN_Full_V2. Tham số -Database cho phép chọn tên khác, chẳng hạn EduConnect_Verification_Local khi kiểm thử. Script kiểm tra tên và dừng nếu database đã tồn tại; không xóa dữ liệu cũ.

Có thể chạy trực tiếp bằng sqlcmd:

```powershell
sqlcmd -S localhost -d master -E -C -I -b -f 65001 -i Database\00_EduConnect_Full.sql
```

SQL chỉ tạo danh mục và vai trò, không tạo mật khẩu quản trị dùng chung. Tạo người dùng qua đăng ký; tạo quản trị bằng tools/ProvisionAdmin. Role CSDL KLTN_App dành cho database user chạy ứng dụng theo phân quyền đã thiết kế.

## Quy tắc dữ liệu

- Một nhu cầu có một môn, tham chiếu trực tiếp qua NhuCauHoc.MonHocId.
- HoSoGiaSuMonDay lưu học phí và đơn vị theo từng môn. HoSoGiaSuPhamVi lưu từng khối lớp, phần kiến thức của môn đó; view vw_HoSoGiaSuMonDay tổng hợp phạm vi để đọc và tìm kiếm. Minh chứng trình độ và kinh nghiệm tham chiếu TepDinhKem; khóa minh chứng môn cũ được giữ, không thu thập mới riêng theo môn.
- BaiTapGiao bắt buộc gắn với BuoiHoc. Lớp của bài tập được suy ra qua BuoiHoc và LichHoc trong view vw_BaiTapGiao, không lưu thêm LopHocId trên bảng bài tập.
- Khung giờ cùng ngày được phép nếu không chồng; giờ nối tiếp hợp lệ. Nhu cầu đã có lớp hoạt động giữ đóng khi sửa.
- Chấp nhận đề xuất hợp lệ tạo một lớp, đóng nhu cầu liên quan và kết thúc các đề nghị còn chờ của đúng nhu cầu trong cùng giao dịch.
- RowVersion và các ràng buộc duy nhất bảo vệ cập nhật đồng thời. Lịch sử ghi nhận buổi học giữ nhận xét trống của buổi đã diễn ra; buổi không diễn ra cần lý do.
- Không lưu mật khẩu rõ. Identity giữ hash, vai trò và trạng thái xác minh email. Dữ liệu thực tế và uploads không nằm trong Git.

## Database đã có dữ liệu

Không chạy lại bộ cài mới trên database đang dùng. Với phiên bản trước khi tách phạm vi dạy, dừng ứng dụng rồi chạy:

```powershell
.\Database\Upgrade.ps1 -Server localhost -Database KLTN_Full_V2
```

Script sao lưu và kiểm tra bản sao trước khi chạy phần chuyển đổi trong SQL 00. Chuyển đổi và triển khai mã mới cùng đợt. Script dừng nếu dữ liệu cũ có bài tập chưa gắn buổi hoặc quan hệ không hợp lệ; cần xử lý đúng dữ liệu gốc rồi chạy lại. Các script nâng cấp cũ được lưu trong lịch sử Git.

## Tệp đính kèm và ClamAV

Cài ClamAV trên máy chủ, đặt chương trình trong tools/clamav và bộ nhận diện trong tools/clamav/database. Ứng dụng dùng clamscan, hoặc clamd trên 127.0.0.1 nếu được cấu hình.

Trên Windows, chạy tools/Start-ClamAv.ps1 sau khi giải nén đầy đủ ClamAV, rồi đặt FileScanning__ClamdPort=3310. Cập nhật bộ nhận diện bằng freshclam theo cấu hình của máy chủ. Thư mục uploads cần được sao lưu cùng CSDL.

Mặc định chỉ sử dụng tệp đã quét sạch. FileScanning__AllowUnscannedUploads=true chỉ dành cho ca kiểm thử cô lập trong Development; không dùng để vận hành. Tệp thực thi và bộ nhận diện ClamAV cài riêng, không lưu trong repository.

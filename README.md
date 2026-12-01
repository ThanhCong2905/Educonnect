# EduConnect

Ứng dụng kết nối Gia sư với Học sinh và Phụ huynh, theo dõi quá trình học từ liên hệ, thống nhất lớp đến lịch học, bài tập và đánh giá sau khi kết thúc.

## Công nghệ và cấu trúc

ASP.NET Core MVC trên .NET 10, C#, Razor Views, Bootstrap, JavaScript Fetch và SignalR. ASP.NET Core Identity quản lý tài khoản; EF Core truy cập SQL Server. ClamAV quét tệp trước khi sử dụng.

| Thư mục | Nội dung |
|---|---|
| Areas | Controller, Service, ViewModel và giao diện theo nghiệp vụ |
| Infrastructure | Xác thực, phiên, quyền, tệp, email, thông báo và tác vụ nền |
| Models, Data | Thực thể và ánh xạ EF Core |
| Database | Một bộ cài SQL hiện hành, gồm 50 bảng |
| tests | Kiểm thử quy tắc, tích hợp và trình duyệt |
| tools | Cài database, tạo quản trị, kiểm tra và chạy ClamAV |
| docs | Tài liệu đối chiếu và sơ đồ chỉnh sửa được |

Controller nhận yêu cầu và xử lý giao diện; Service kiểm tra nghiệp vụ và quyền tài nguyên. SQL Server bảo vệ toàn vẹn qua khóa, ràng buộc, giao dịch và RowVersion. Tin nhắn, thông báo dùng outbox để phát sau khi dữ liệu được ghi thành công.

## Cài đặt

Cần .NET 10 SDK theo global.json, SQL Server 2022 và sqlcmd. Mở PowerShell tại thư mục dự án:

```powershell
.\Database\Setup.ps1 -Server localhost
$env:ConnectionStrings__EduConnect = 'Server=localhost;Database=KLTN_Full_V2;Integrated Security=True;TrustServerCertificate=True'
dotnet run --project EduConnect.Mvc.csproj
```

Mở http://127.0.0.1:5280. Với SQL Express, thay localhost bằng tên instance phù hợp. Bộ cài duy nhất là [00_EduConnect_Full.sql](Database/00_EduConnect_Full.sql); script từ chối ghi đè database đã tồn tại. Dữ liệu tài khoản và tệp tải lên trên máy khác cần được sao lưu, chuyển riêng.

Đăng ký trên web cấp vai trò Học sinh, Phụ huynh hoặc Gia sư. Tạo quản trị đầu tiên bằng cùng chuỗi kết nối:

```powershell
dotnet run --project tools/ProvisionAdmin/ProvisionAdmin.csproj
```

Công cụ hỏi email, họ tên và mật khẩu; không có tài khoản quản trị hoặc mật khẩu dùng chung trong bộ cài.

## Chức năng chính

- Khách tìm kiếm, lọc, xem và so sánh dữ liệu công khai. Học sinh, Phụ huynh tìm Gia sư; Gia sư tìm nhu cầu học.
- Mỗi nhu cầu có một môn. Hồ sơ Gia sư quản lý nhiều môn, phạm vi lớp và phí theo từng môn; phải được duyệt trước khi công khai.
- Liên hệ được chấp nhận mới mở hội thoại riêng. Gia sư lập đề xuất lớp; Bên học xác nhận mới tạo lớp. Mỗi bước chờ đề xuất có hạn 72 giờ.
- Lớp có lịch, buổi học, nghỉ/bù, bài tập, điểm, tiến độ và tin nhắn theo quyền. Liên kết tài khoản không tự cấp quyền vào lớp.
- Hai bên đứng tên lớp mỗi bên đánh giá một lần sau khi kết thúc và có buổi đã học thực tế.
- Quản trị duyệt hồ sơ, xử lý báo cáo, kiểm soát nội dung, quản lý tài khoản, phân quyền và xem nhật ký AAA.

Danh sách 22 UC, nguồn tài liệu và sơ đồ nằm tại [docs](docs/README.md).

## Email, tệp và triển khai

Development mặc định lưu email trong .local-mail, ngoài webroot. Muốn gửi SMTP thật, đặt Authentication__DevelopmentMailbox=false và cấu hình Smtp__Host, Smtp__Port, Smtp__From, Smtp__Username, Smtp__Password qua biến môi trường. Máy chủ SMTP cần hỗ trợ STARTTLS. Tài khoản mới thuộc luồng xác minh phải xác minh email trước khi đăng nhập; tài khoản cũ giữ trạng thái tương thích.

Cấu hình Authentication__PublicOrigin và AllowedHosts theo tên miền thực tế. Môi trường vận hành cần HTTPS, tài khoản SQL có quyền phù hợp, kho khóa Data Protection bền vững và sao lưu CSDL cùng uploads. Không đưa mật khẩu, khóa, thư email hoặc tệp người dùng vào Git.

Tải tệp yêu cầu ClamAV trên máy chủ, không phải máy của người dùng. Xem [hướng dẫn CSDL và ClamAV](Database/README.md). Chưa có bộ quét thì các thao tác tải tệp bị từ chối; các trang không tải tệp vẫn sử dụng được.

## Kiểm thử

```powershell
.\tools\Verify.ps1
```

Lệnh trên build Release, chạy các ca quy tắc không cần SQL, kiểm tra đầu vào và cú pháp JavaScript. Kết quả nằm trong artifacts.

Để chạy cả tích hợp, tạo CSDL riêng:

```powershell
.\Database\Setup.ps1 -Server localhost -Database EduConnect_Verification_Local
$env:EDU_TEST_CONNECTION = 'Server=localhost;Database=EduConnect_Verification_Local;Integrated Security=True;TrustServerCertificate=True'
.\tools\Verify.ps1 -Integration
```

Các harness từ chối database không có tiền tố EduConnect_Verification_. Kiểm thử dữ liệu không được chạy trên database đang vận hành. Kiểm thử trình duyệt cần Node.js, Playwright và Edge; xem [tests](tests/README.md).

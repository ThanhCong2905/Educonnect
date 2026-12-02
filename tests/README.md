# Kiểm thử EduConnect

## Quy tắc không cần database

```powershell
.\tools\Verify.ps1
```

Verify build Release, chạy các ca xUnit không có nhãn Integration, bộ InputContracts và kiểm tra cú pháp JavaScript. TestResults và tệp sinh nằm trong artifacts, không đưa vào Git.

## Tích hợp SQL Server

```powershell
.\Database\Setup.ps1 -Server localhost -Database EduConnect_Verification_Local
$env:EDU_TEST_CONNECTION = 'Server=localhost;Database=EduConnect_Verification_Local;Integrated Security=True;TrustServerCertificate=True'
.\tools\Verify.ps1 -Integration
```

Bộ MT1 có các ca bổ sung cho UC khác: liên kết tài khoản, quyền khách, lịch cùng ngày, đóng nhu cầu, đề xuất, minh chứng và đánh giá một lần. Các lớp kiểm tra SQL có nhãn Category=Integration. Mỗi ca sử dụng fixture riêng; chạy tuần tự để trigger kiểm rollback không tác động sang ca khác.

Các harness dịch vụ bổ sung nằm tại Integration, DesignContracts, ProfileWorkflow, UC2, UC3, ChatAttachments và Realtime. Dùng cùng EDU_TEST_CONNECTION tới CSDL kiểm thử. UC3 cần build ScannerStub theo lệnh bên dưới; bộ quét giả không chứng minh ClamAV thật hoạt động.

## Trình duyệt

Cần Node.js từ 20, Playwright và Microsoft Edge. Chạy npm ci, mở ứng dụng Development trên CSDL kiểm thử, sau đó dùng các bộ hiện hành:

| Bộ | Lệnh |
|---|---|
| Tài khoản và phân quyền | npm run test:browser |
| Luồng hệ thống | npm run test:workflow |
| Chuyển trang sau đăng nhập | node tests/Authentication/redirects.cjs |
| Hợp đồng biểu mẫu | node tests/DesignContracts/browser.cjs |
| Lớp, lịch và bài tập | node tests/UC3/browser.cjs |

Đặt EDU_TEST_SQL_SERVER nếu SQL Server khác localhost. Bộ tài khoản dùng AUTH_TEST_DATABASE và AUTH_TEST_URL; bộ hệ thống dùng EDU_FULL_TEST_DATABASE và EDU_FULL_TEST_URL. Tăng Authentication__AccountRequestLimit trên tiến trình kiểm thử khi chạy nhiều lần đăng ký liên tiếp từ cùng IP. Hộp thư thử Development không gửi email đến người dùng thật.

Các script giao diện cần fixture phải chạy sau harness tương ứng; không dùng ID hoặc dữ liệu của database vận hành. Một ca đạt chỉ chứng minh điều kiện đã kiểm tra, không thay thế đo tải, kiểm thử xâm nhập hoặc diễn tập khôi phục.

## Fixture dịch vụ và tệp đính kèm

Bộ ProfileWorkflow tạo profile-results.json cho ChatAttachments và Realtime. Chạy theo thứ tự sau với cùng EDU_TEST_CONNECTION:

```powershell
dotnet run --project tests/ProfileWorkflow/ProfileWorkflow.csproj
dotnet run --project tests/ChatAttachments/ChatAttachments.csproj
dotnet run --project tests/Realtime/Realtime.csproj
```

Các bộ phụ thuộc đọc fixture cùng cấu hình Debug/Release và framework với bộ đang chạy. Không trộn fixture của database hoặc cấu hình build khác. DesignContracts tạo results.json cho kiểm tra biểu mẫu; các script trình duyệt đọc mã đối tượng từ fixture của harness tương ứng.

## Máy quét giả của kiểm thử UC3

```powershell
dotnet build tests/UC3/ScannerStub/ScannerStub.csproj -o .uc3-build/scanner-stub
dotnet run --project tests/UC3/UC3.csproj
```

ScannerStub chỉ dùng trong thư mục tạm của kiểm thử để giả lập exit code và kiểm tra rollback tệp/dữ liệu. Không dùng nó làm máy quét của web. Dữ liệu trình duyệt UC3 nằm trong .uc3-build; web kiểm thử cần đúng database và cổng mà script sử dụng.

## Hộp thư Development

Bộ Authentication dùng AUTH_TEST_MAILBOX để tìm thư trong .local-mail nếu web chạy với contentRoot riêng. AUTH_TEST_EVIDENCE chọn thư mục kết quả và ảnh. Kiểm tra đặt lại mật khẩu không gửi SMTP thật; việc chạy các ca này không chứng minh cấu hình SMTP vận hành đã được kiểm tra.

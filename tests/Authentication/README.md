# Kiểm thử tài khoản trên trình duyệt

Dùng Node.js từ 20, Playwright và Edge. Tạo CSDL từ Database/Setup.ps1 với tên bắt đầu EduConnect_Verification_, chạy web Development với cùng chuỗi kết nối rồi đặt AUTH_TEST_DATABASE, AUTH_TEST_URL và EDU_TEST_SQL_SERVER.

```powershell
$env:AUTH_TEST_DATABASE='EduConnect_Verification_Local'
$env:AUTH_TEST_URL='http://127.0.0.1:5299'
$env:EDU_TEST_SQL_SERVER='localhost'
node tests/Authentication/browser.cjs
```

Bật Authentication__DevelopmentMailbox trên tiến trình web để kiểm tra thư mà không gửi SMTP thật. Nếu web dùng contentRoot riêng, đặt AUTH_TEST_MAILBOX tới thư mục .local-mail trong contentRoot đó. AUTH_TEST_EVIDENCE chọn nơi lưu kết quả và ảnh.

Bộ ca kiểm tra đăng ký, đăng nhập, quyền khách và người dùng, sở hữu nhu cầu, một môn, đặt lại mật khẩu, token dùng một lần, thu hồi phiên, giới hạn thử sai và giao diện mobile. Các thao tác thay thời gian phiên và bộ đếm chỉ chạy trên CSDL kiểm thử.

notifications.cjs kiểm tra thông báo; redirects.cjs dùng fixture dịch vụ đã tạo để kiểm tra điều hướng theo vai trò. Xem hướng dẫn chung tại [tests](../README.md).

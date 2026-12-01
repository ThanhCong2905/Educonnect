# Kiểm thử hồ sơ Gia sư

Tạo CSDL kiểm thử từ bộ cài SQL hiện hành và đặt EDU_TEST_CONNECTION. Harness chỉ chấp nhận database có tiền tố EduConnect_Verification_.

```powershell
dotnet run --project tests/ProfileWorkflow/ProfileWorkflow.csproj --no-launch-profile
```

Kiểm tra lưu hồ sơ và minh chứng, phạm vi/phí theo môn, điều kiện sửa, gửi duyệt, công khai, quyền và phiên bản. Dữ liệu GUID được giữ để các bộ ChatAttachments và Realtime sử dụng tiếp. File profile-results.json nằm trong thư mục output của project; các bộ phụ thuộc mặc định đọc bản Debug.

Không dùng fixture của bộ này trên CSDL vận hành. Luồng giao diện được kiểm tra thêm bởi bộ Authentication và full-system.

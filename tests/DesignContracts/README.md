# Đối chiếu hợp đồng UC1.1–UC1.4

Đặt EDU_TEST_CONNECTION tới CSDL có tiền tố EduConnect_Verification_ được tạo từ bộ cài hiện hành.

```powershell
dotnet run --project tests/DesignContracts/DesignContracts.csproj --no-launch-profile
```

Harness kiểm tra chữ ký Controller/Service, quyền người thực hiện, sở hữu nhu cầu, một môn, phiên bản, rollback, dữ liệu công khai, tìm kiếm và so sánh. CT03 kiểm tra mã sửa thiếu/sai/ngoài chủ trả NotFound và tạo mới dùng GET Tao riêng. Các ca gọi SQL thật là kiểm thử tích hợp.

Sau khi có fixture, mở web riêng trên cùng database và chạy tests/DesignContracts/browser.cjs theo URL/cổng của script. results.json và browser-results.json được ghi trong thư mục output. Không chạy trên database vận hành.

# Kiểm thử xUnit

Chạy các ca quy tắc độc lập bằng `dotnet test tests/MT1/MT1.csproj --filter 'Category!=Integration'`.

Các lớp có nhãn Integration cần SQL Server thật và biến EDU_TEST_CONNECTION trỏ tới database có tiền tố EduConnect_Verification_. Dùng Database/Setup.ps1 để tạo từ bộ cài hiện hành. Mỗi ca tạo fixture riêng; kết quả không được suy ra từ dữ liệu có sẵn trên máy phát triển.

Bộ kiểm thử gồm dữ liệu biên, quyền và sở hữu, phiên bản bản ghi, trùng lịch, một môn mỗi nhu cầu, đề xuất lớp, quyền khách, minh chứng, đóng nhu cầu và đánh giá một lần. Các mã UT cũ chạy qua SQL vẫn thuộc kiểm thử tích hợp, không được tính là unit thuần.

Xem [hướng dẫn chung](../README.md) để chạy các harness dịch vụ và trình duyệt.

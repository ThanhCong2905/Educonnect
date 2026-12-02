# Tài liệu EduConnect

Mã và tên 22 UC lấy từ FullText. Yêu cầu chi tiết đối chiếu SRS; luồng giao diện, hàm và dữ liệu nằm tại các tài liệu tương ứng.

| Tài liệu | Nơi xem |
|---|---|
| FullText | [Báo cáo](https://docs.google.com/document/d/1M6oJxORtHLy8r9x9ZSbDDSSY6jiFW70G/edit) |
| SRS | [Yêu cầu phần mềm](https://docs.google.com/document/d/1-RxUuBRLbhgCD4AsFf1BsobYmQLizrWW9OevT1EM5fA/edit) |
| System Use Case | [Đặc tả UC](https://docs.google.com/document/d/1S8X8nCGDb1_cHo5cDdrjdmEgJdzcWO9pr4rsMJAt3Jo/edit) |
| UI/UX | [Đặc tả giao diện hiện hành](https://docs.google.com/document/d/1-Vk3iiNwrJP8KtDMFd66teG_wYH2fDGQB34RiO4NwaU/edit?tab=t.2d3t5m4yn8gk) |
| Thiết kế xử lý chi tiết | [Đặc tả hàm và luồng](https://docs.google.com/document/d/19V7VK9qS6PBiV1BACusV4DehWup4EjyGhk7cWkL6DGc/edit?tab=t.i3vyis1g4oin) |
| Ánh xạ CSDL | [Thiết kế dữ liệu](https://docs.google.com/document/d/1bdIy0E3khmhhsW6B_SiepRB-1Myxg_ODR7gJzsHduWg/edit?tab=t.zdpqjbjw6m2w) |

## Sơ đồ chỉnh sửa được

- [Sơ đồ lớp](submission/SoDoLop.drawio)
- [ERD tổng thể 50 bảng](submission/ERD.drawio)
- [ERD chia theo nhóm nghiệp vụ](submission/ERD-TheoNhom.drawio): mục lục chuyển trang và bảng tra các quan hệ khác trang.
- [Sequence và activity](submission/Sequence-Activity.zip)

## Danh sách UC

| Mã | Tên |
|---|---|
| UC1.1 | Tạo và quản lý nhu cầu học |
| UC1.2 | Tìm kiếm và lọc đối tượng phù hợp |
| UC1.3 | Xem chi tiết và so sánh đối tượng |
| UC1.4 | Gửi yêu cầu liên hệ |
| UC2.1 | Tạo và gửi yêu cầu kết nối lớp học |
| UC2.2 | Phản hồi yêu cầu kết nối lớp học |
| UC2.3 | Kết thúc lớp học |
| UC3.1 | Ghi nhận buổi học |
| UC3.2 | Quản lý lịch học |
| UC3.3 | Giao bài tập |
| UC3.4 | Nộp bài tập |
| UC3.5 | Chấm bài và nhập điểm |
| UC4.1 | Đánh giá sau khi kết thúc lớp học |
| UC5.1 | Trao đổi / Nhắn tin trong hệ thống |
| UC5.2 | Báo cáo vi phạm từ người dùng |
| UC6.1 | Quản lý tài khoản người dùng (Khóa/Mở tài khoản) |
| UC6.2 | Kiểm duyệt hồ sơ gia sư |
| UC6.3 | Phân quyền truy cập |
| UC6.4 | Xem nhật ký hoạt động hệ thống |
| UC7.1 | Đăng ký tài khoản |
| UC7.2 | Đăng nhập hệ thống |
| UC7.3 | Quản lý hồ sơ cá nhân |

## Kiểm tra bản triển khai

- Build Release: 0 lỗi, 0 cảnh báo; định dạng C# và cú pháp JavaScript đạt kiểm tra.
- 305 ca xUnit đạt, gồm 115 ca không cần SQL; 30 ca biên đầu vào đạt. Số 115 là tập con của 305, không cộng hai lần.
- Harness dịch vụ Integration đạt 38 kiểm tra. Edge đạt 29 ca tài khoản, 33 ca luồng học và 46 ca hệ thống/quản trị trên CSDL riêng.
- Bộ cài duy nhất tạo mới đủ 50 bảng, 109 khóa ngoại. Chuyển đổi dữ liệu đã đối chiếu trên bản sao CSDL đang chạy. Mã và tên UC giữ theo 22 UC của FullText.

FullText còn mô tả cũ cần cập nhật: thiếu Khách trong phần tác nhân; UC1.1 còn lẫn nhu cầu nhận lớp; UC1.3 còn cho so sánh 1–3 và dùng chung tiêu chí; UC1.4 còn trạng thái Đang tiếp cận. Bản triển khai dùng các quy tắc đã chốt trong SRS và System Use Case: Gia sư quản lý môn dạy tại UC7.3, so sánh 2–3 cùng loại, liên hệ mới là Chờ phản hồi. Không đổi mã hoặc thêm UC.

Các kết quả trên không thay thế đo tải 500 phiên, kiểm thử xâm nhập, kiểm tra SMTP thật hoặc diễn tập phục hồi. Không suy ra hệ thống an toàn tuyệt đối từ việc các ca hồi quy đã đạt.

# AIswer 0.2 · Báo cáo 1 — Giới thiệu dự án

[Phạm vi](../SCOPE_V02.md) · [Kiến trúc](../ARCHITECTURE_V02.md) · [Ma trận truy vết](../TRACEABILITY_V02.md) · [Sơ đồ](../DIAGRAMS_V02.md)

### Người dùng và mục tiêu

AIswer giúp người học đặt câu hỏi tiếp nối, đối chiếu lời giải với tài liệu của mình và tổ chức các bước ôn tập. Người học quyết định nội dung được dùng, bên nhận, chi phí và thời điểm dừng. Đây là đặc tả sản phẩm. Chưa có bản cài Android hay iOS.

### Một buổi học mẫu

1. Người học chọn ảnh đề bài. M11 nhận dạng chữ ngoại tuyến. Người học sửa dấu và thứ tự A–D rồi đưa văn bản vào hội thoại M01. Nếu cần giải thích hình vẽ, M03 cho chọn riêng vùng ảnh.
2. Người học tìm một đoạn trong tài liệu đã nhập M05, kiểm tra nguồn và loại lượt trò chuyện không liên quan. M14 trình bản xem trước trước khi gửi cho model đã chọn ở M02.
3. M07 nêu điểm bất đồng và dữ kiện còn thiếu. Một lần kiểm chứng có gọi dịch vụ cần duyệt mới. Người học tự quyết định câu trả lời và tự nộp bài.
4. Người học có thể lưu quy trình ôn tập và đặt lịch nội bộ. Đến giờ, M10 chỉ chạy bước nội bộ được phép. Gặp bước phát sinh phí, hệ thống chờ người học.

### Cách đánh giá

| Câu hỏi | Dấu hiệu cần quan sát |
|---|---|
| Người học kiểm soát được ngữ cảnh? | Bỏ một lượt ở SCR-M01 thì dữ liệu chuẩn bị gửi không còn lượt đó. |
| Có thể dừng an toàn? | Hủy trước gửi tạo 0 yêu cầu. Sau khi gửi, dừng các bước kế tiếp và phân biệt kết quả chưa rõ. |
| Có thể đối chiếu với Mika? | Đánh giá từng mã theo phiên bản, đầu vào, đầu ra, quyền và lỗi. [Ma trận](../TRACEABILITY_V02.md) xác định phần cần bổ sung bằng chứng. |

Giữ đủ 16 yêu cầu AI, 12 yêu cầu tự động hóa và 14 yêu cầu Android. Cách làm thủ công giúp người học tiếp tục khi thiếu quyền. Ghi riêng khoảng cách chức năng trong trường hợp này. Không dùng mã hoặc dữ liệu trích xuất từ Mika.

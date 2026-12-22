# AIswer · Sổ rủi ro 0.2

Mọi dòng đều cần kiểm chứng trước khi phát hành tính năng tương ứng. [Ma trận ca thử](TRACEABILITY_V02.md) ghi tình trạng từng nền tảng.

| Nguy cơ | Biện pháp | Bằng chứng cần có |
|---|---|---|
| Gửi nhầm ảnh, đích hoặc ngữ cảnh | Xem trước, xóa metadata, duyệt một lần | TC-V2-AI-01/02/06 và lưu lượng thử đã lọc |
| Lộ khóa qua log hoặc sao lưu | Kho bí mật hệ điều hành, chỉ dùng KeyRef | TC-07 với khóa giả và bản sao lưu thử |
| Gửi lặp hoặc vượt ngân sách | Mã thao tác, trạng thái chờ, không tự thử lại | TC-V2-AUTO-09/10, mô phỏng mất mạng |
| Đọc nhầm trường nhạy cảm | Giới hạn cửa sổ, dừng khi rút quyền | TC-V2-AND-01/12/13 trên thiết bị thử |
| Công cụ vượt quyền | Kiểm tra schema, tách quyền và chặn lệnh từ nội dung | TC-V2-EXT-02/11/16 |
| Tài liệu đã xóa còn truy xuất được | Xóa bản lưu, chỉ mục và cache | TC-V2-AI-13 và DATA-10 |
| Lộ dữ liệu qua chia sẻ | Xem trước, không tự gửi, ngắt phiên | TC-V2-EXT-ZALO và EXT-10 |
| Chạy sai tác vụ cục bộ | Danh sách thao tác, kiểm tham số, không Root, giới hạn phiên | TC-V2-EXT-14/15/16 |
| Lời giải hoặc OCR sai | Sửa bản chép, đối chiếu và hiển thị bất đồng | TC-V2-AI-16 và AND-03 |
| Thư viện có quyền ngoài phạm vi | Rà nguồn, giấy phép và gói thực tế | TC-09 và danh sách phụ thuộc theo bản build |

## [Giải bài tập](EXERCISES.md)

Rủi ro ghi nhầm ứng dụng, ghi đè, tự chấm, nộp ngầm và đề chứa chỉ dẫn độc hại. M14 kiểm tra lại đích, quyền và thay đổi. Không xác minh được tác dụng phụ thì chỉ hỗ trợ thủ công. Kiểm tra EX-04–10.

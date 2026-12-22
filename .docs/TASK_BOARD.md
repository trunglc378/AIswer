## Ưu tiên APK cá nhân sau P0-01

[Giải bài tập](EXERCISES.md) bổ sung EX-01–10 cho APK Android cá nhân, giữ nguyên 42 mã và 18 module gốc. Người dùng tự kiểm tra và tự nộp trong ứng dụng nguồn.

1. EX-A · V2-02. Dựng luồng nhiều trang, giải cả bài bằng dữ liệu mẫu, duyệt và sao chép thủ công. Kiểm thử ngoại tuyến, build APK debug.
2. EX-B · V2-02. Tích hợp bộ giải thực qua M02/M07/M14 khi có cấu hình được phép. Kiểm tra chi phí, ảnh, lỗi từng câu, sửa và duyệt. Thiếu dịch vụ vẫn làm EX-C bằng fake.
3. EX-C · V2-04. Thử hai app Android khác package, API nháp giả và thủ công. Chỉ mở tích hợp thật theo hồ sơ đã xác minh. Kiểm thử riêng kịch bản tùy chọn và bàn giao không nộp. Ghi EX-01–10 theo từng môi trường. iOS không chặn APK cá nhân.

# AIswer · Bảng công việc

## Cập nhật 0.2

[Phạm vi 0.2](SCOPE_V02.md) · [Kiến trúc 0.2](ARCHITECTURE_V02.md) · [Master Prompt](MASTER_PROMPT.md)

| Mã | Công việc | Điều kiện hoàn thành |
|---|---|---|
| V2-01 | Truy vết và thiết kế M01–18 | Đủ 42 ca cùng bằng chứng nguồn và khoảng cách |
| V2-02 | M01–07 và M14 | Mock dữ liệu, khóa, chi phí, hủy và quyền |
| V2-03 | M08–10 | Dừng, khôi phục và phát lại không trùng |
| V2-04 | M11–13 | Đánh giá 14 AND và thử trên Android được phép |
| V2-05 | M15–17 | Thu hồi plugin/MCP, chia sẻ và thử Zalo |
| V2-05a | M17 Skydive | Mock kết nối và ngắt, xác minh điều kiện tích hợp thật |
| V2-05b | M18 Terminal và Shell | Kiểm tra giới hạn, hủy và vận hành không Root |
| V2-06 | Nghiệm thu | Kết quả riêng từng nền tảng và quyết định phát hành |

V2-01 đã có đặc tả và ma trận. Còn thiếu bằng chứng chạy đối chiếu Mika. Các bước triển khai tiếp theo chưa chạy. P0-01 là chọn package ID, SDK, thiết bị và kế hoạch macOS trước khi dựng Flutter. Mỗi tác vụ chỉ đóng sau khi ghi kết quả vào [sổ kiểm thử](TEST_RESULTS.md).

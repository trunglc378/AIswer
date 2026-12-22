# AIswer · Kết quả kiểm thử

## Cập nhật 0.2

[Phạm vi 0.2](SCOPE_V02.md) · [Kiến trúc 0.2](ARCHITECTURE_V02.md) · [Master Prompt](MASTER_PROMPT.md)

TC-V2-AI-01…16, TC-V2-AND-01…14, TC-V2-AUTO-01…12, thử plugin, MCP và Zalo đều Not Run. Chưa có app hoặc bằng chứng tương đương.

TC-V2-EXT-10 ngắt Skydive khi đang xử lý, TC-V2-EXT-14 đóng Terminal, TC-V2-EXT-15 chạy không Root và TC-V2-EXT-16 chặn tham số sai hoặc hết hạn đều Not Run. Kết nối Skydive thật đang Blocked vì thiếu đặc tả giao thức.

TC-01…11 chưa chạy trên Android và iOS. Khi thử, ghi ID, ngày, phiên bản ứng dụng, thiết bị, OS, dữ liệu giả, kỳ vọng, thực tế và bằng chứng đã lọc. Không dùng kết quả web thay cho ứng dụng.

## Prototype web

[Kiểm thử Playwright trên Edge và Chrome](prototype-v02/EVIDENCE.md) đạt với dữ liệu mô phỏng. Đã kiểm tra 5 màn hình ở 360 × 740, không phát hiện lỗi trang hoặc yêu cầu ngoài danh sách. Các trạng thái Not Run ở trên dành cho ứng dụng thực.

## [Giải bài tập](EXERCISES.md)

### Kết quả kiểm thử tự động & Build APK (2026-12-22)
- **Môi trường:** Windows 11, Flutter 3.50.4 (Dart 3.14.4), JDK 17.0.12 LTS, Android SDK (Platform 35/36, Build-Tools 35/36).
- **Package ID debug:** `com.example.aiswer` (tạm cho debug, cần chốt trước phát hành).
- **Lệnh kiểm chứng:** `flutter test` → **15/15 PASS** (gồm 10 test EX-01..10/M14/UI + 5 nhóm test V2-02..V2-05b cho M01–M18, TC-V2-AND-04..14, TC-V2-EXT-10/14/15/16); `flutter build apk --debug` → **PASS** (`app/build/app/outputs/flutter-apk/app-debug.apk`).
- **Số lần gọi Nộp bài / gửi Enter:** `0` trên toàn bộ ca kiểm thử.

| Mã | Chế độ | Kết quả | Ghi chú & bằng chứng |
|---|---|---|---|
| EX-01 | Mock / Offline | **PASS (Unit/Widget)** | 3 trang + 1 trang trùng + câu vắt trang ghép đúng, không nhân đôi. |
| EX-02 | Mock / Offline | **PASS (Unit/Widget)** | Phân loại đủ 5 dạng câu, đánh dấu thiếu hình và không chọn sẵn. |
| EX-03 | Mock / Offline | **PASS (Unit)** | 1 câu lỗi giữ nguyên câu đạt, thử lại riêng câu lỗi, `sendImages=false` gửi 0 ảnh. |
| EX-04 | Mock / Offline | **PASS (Unit)** | Sửa đề, đảo đáp án, đổi model đều vô hiệu hóa duyệt M14 cũ. |
| EX-05 | Fake API / Manual | **PASS (Unit)** | 2 package khác nhau (`com.demo.lms_draft`, `com.demo.quiz_manual`), đúng khả năng, không lẫn dữ liệu. |
| EX-06 | Fake API | **PASS (Unit)** | Báo lỗi từng câu, bảo toàn sửa tay trên app đích, không tự gửi lại khi mất mạng. |
| EX-07 | Opt-in Script (Fake) | **PASS (Unit)** | Mặc định tắt, chặn đổi cửa sổ / ô mật khẩu / tự chấm / đề chứa lệnh, chuyển thủ công. |
| EX-08 | Mock / M14 | **PASS (Unit)** | Chống nhấn đôi, hủy giữa chừng, bỏ qua phản hồi muộn, khởi động lại thu hồi duyệt cũ. |
| EX-09 | Mock / UI | **PASS (Unit/Widget)** | Không có nút Nộp trên UI, kết thúc ở bàn giao, số lần nộp & Enter = 0. |
| EX-10 | Mock / Offline | **PASS (Unit)** | Kết thúc phiên dọn sạch tệp tạm, audit log chỉ chứa mã sự kiện/lý do, không chứa nội dung riêng. |

### Phần chưa chạy / BLOCKED
- **Thiết bị Android thật & OCR ML Kit thật:** Chưa kết nối thiết bị Android vật lý/emulator (`flutter devices` chỉ có Windows/Chrome/Edge) và chưa tích hợp model ML Kit thật (đang dùng `OfflineDemoOcrEngine` có nhãn mô phỏng).
- **iOS:** Chưa chạy trên macOS/Xcode (theo kế hoạch để sau, không chặn APK).

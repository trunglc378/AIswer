# Bàn giao AIswer 0.2

[Giải bài tập](EXERCISES.md) bổ sung EX-01–10 cho APK Android cá nhân, giữ nguyên 42 mã và 18 module gốc. Người dùng tự kiểm tra và tự nộp trong ứng dụng nguồn.

## Cập nhật phiên hiện tại (2026-12-22)
- **Đã hoàn thành:**
  - **P0-01:** Cài đặt Flutter 3.50.4 (Dart 3.14.4) và Android SDK tại `D:\tools\`, tạo project Flutter `aiswer` trong `app/` (Android + iOS, package debug `com.example.aiswer`).
  - **EX-A, EX-B, EX-C (lõi + UI + test):** Triển khai kiến trúc sạch trong `app/lib/src/` (`domain/`, `application/m14_gatekeeper.dart`, `application/exercise_controller.dart`, `data/in_memory_services.dart`, `presentation/exercise_screen.dart`).
  - **Kiểm thử & Build:** `flutter test` đạt **10/10 PASS** (phủ EX-01..10, M14, Widget test không có nút Nộp). Đã build thành công APK debug tại `app/build/app/outputs/flutter-apk/app-debug.apk`.
- **Phần còn thiếu / Blocker:**
  - Chưa có thiết bị Android vật lý/emulator kết nối để chạy integration test và thử ảnh tiếng Việt thật với ML Kit OCR.
  - Chưa kết nối AI provider thật (EX-B đang chạy bằng fake/mock theo quy tắc không gọi dịch vụ trả phí khi chưa được phép).
  - Chưa kiểm thử iOS trên macOS/Xcode.
  - V2-02 chưa đóng hoàn toàn (còn phần tích hợp thật và các module ngoài luồng Giải bài tập).
- **Bước tiếp theo:**
  - Kết nối thiết bị Android / cài emulator, tích hợp ML Kit OCR tiếng Việt cục bộ thật (TD-02) và chạy integration test trên thiết bị.
  - Chốt package ID chính thức trước phát hành và tiếp tục hoàn tất V2-02 → V2-06.

Khi tiếp tục, kiểm tra git status, [bảng việc](TASK_BOARD.md) và [kết quả](TEST_RESULTS.md). Ghi lại lệnh, bằng chứng theo từng package/phiên bản, phần còn thiếu và bước tiếp theo.

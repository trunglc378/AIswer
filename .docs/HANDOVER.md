# Bàn giao AIswer 0.2

[Giải bài tập](EXERCISES.md) bổ sung EX-01–10 cho APK Android cá nhân, giữ nguyên 42 mã và 18 module gốc. Người dùng tự kiểm tra và tự nộp trong ứng dụng nguồn.

## Cập nhật phiên hiện tại (2026-12-22)
- **Đã hoàn thành:**
  - **P0-01:** Cài đặt Flutter 3.50.4 (Dart 3.14.4) và Android SDK tại `D:\tools\`, tạo project Flutter `aiswer` trong `app/` (Android + iOS, package debug `com.example.aiswer`).
  - **EX-A, EX-B, EX-C & 18 Module (M01–M18):** Triển khai đầy đủ kiến trúc sạch trong `app/lib/src/` gồm:
    - Luồng Giải bài tập (`exercise_controller.dart`, `m14_gatekeeper.dart`, `in_memory_services.dart`, `exercise_screen.dart`).
    - V2-02 (`m01_m07_core.dart`), V2-03 (`m08_m10_agent.dart`), V2-04 (`m11_m13_android.dart`), V2-05 & V2-05b (`m15_m18_extensions.dart`), giao diện 4 tab (`aiswer_shell.dart`).
  - **Kiểm thử & Build:** `flutter test` đạt **15/15 PASS** (phủ EX-01..10, M01–M18, TC-V2-AND-04..14, TC-V2-EXT-10/14/15/16, Widget test không có nút Nộp). Đã build thành công APK debug tại `app/build/app/outputs/flutter-apk/app-debug.apk`.
  - **GitHub:** Đã commit và push lên `origin/main`.
- **Phần còn thiếu / Blocker:**
  - Chưa có thiết bị Android vật lý/emulator kết nối để chạy integration test và thử ảnh tiếng Việt thật với ML Kit OCR.
  - Chưa kết nối AI provider thật (EX-B đang chạy bằng fake/mock theo quy tắc không gọi dịch vụ trả phí khi chưa được phép).
  - Chưa kiểm thử iOS trên macOS/Xcode.
  - V2-02 chưa đóng hoàn toàn (còn phần tích hợp thật và các module ngoài luồng Giải bài tập).
- **Bước tiếp theo:**
  - Kết nối thiết bị Android / cài emulator, tích hợp ML Kit OCR tiếng Việt cục bộ thật (TD-02) và chạy integration test trên thiết bị.
  - Chốt package ID chính thức trước phát hành và tiếp tục hoàn tất V2-02 → V2-06.

Khi tiếp tục, kiểm tra git status, [bảng việc](TASK_BOARD.md) và [kết quả](TEST_RESULTS.md). Ghi lại lệnh, bằng chứng theo từng package/phiên bản, phần còn thiếu và bước tiếp theo.

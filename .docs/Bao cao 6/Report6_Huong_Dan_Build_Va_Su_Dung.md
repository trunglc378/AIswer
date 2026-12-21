# AIswer · Báo cáo 6 — Hướng dẫn build và sử dụng

**Chưa có ứng dụng để build.** Các lệnh dưới đây là hướng dẫn sau khi dự án Flutter được khởi tạo có chủ đích. Không chạy lệnh khởi tạo trong thư mục nghiên cứu Mika.

## 1. Android trên Windows
1. Chuẩn bị Flutter SDK, Android SDK, bộ công cụ Java tương thích và VS Code. Đối chiếu cấu hình thực tế bằng `flutter doctor -v`, không áp phiên bản từ SATW.
2. Tại gốc mã Flutter có `pubspec.yaml`, chạy `flutter pub get`, `flutter analyze`, `flutter test`, `flutter devices`.
3. Kết nối thiết bị thử hoặc mở máy ảo; `flutter run -d <device-id>`. Dùng mock/API giả trước. Chỉ sau khi có cấu hình ký và kiểm thử mới dùng `flutter build apk --release` hoặc `flutter build appbundle --release`.

## 2. iOS
Dùng macOS, Xcode và môi trường Flutter tương thích. Kiểm `flutter doctor -v`, thử Simulator, sau đó kiểm trên iPhone thật. Bản ký để phân phối cần thiết lập signing/provisioning; sau khi đủ điều kiện, dùng `flutter build ipa`. Lệnh trên Windows không thay thế thử nghiệm iOS.

## 3. Sử dụng dự kiến
Dán câu hỏi hoặc chọn một ảnh → sửa chỗ OCR sai → kiểm tên miền và đoạn văn bản → chỉ xác nhận nếu được phép gửi → đọc lời giải, tự đối chiếu. Nếu mất mạng vẫn có thể nhập/sửa và OCR; không tự gửi lại. Không nhập khóa thật vào tài liệu hoặc dữ liệu công việc nhạy cảm vào bản thử.

## 4. Xử lý sự cố
- Không thấy thiết bị: kiểm Flutter/SDK và kết nối thiết bị thử; không cấp quyền đặc biệt cho ứng dụng.
- Ảnh không đọc được: dùng ảnh rõ hơn hoặc nhập tay; không gửi ảnh lên mạng để thay thế OCR.
- Lỗi khóa/mạng/hạn mức: đối chiếu cấu hình trong ứng dụng, không bỏ xác thực TLS; thử lại bằng xác nhận mới sau khi xử lý.

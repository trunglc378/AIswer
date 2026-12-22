# AIswer 0.2 · Báo cáo 6 — Hướng dẫn build và sử dụng

[Phạm vi](../SCOPE_V02.md) · [Kiến trúc](../ARCHITECTURE_V02.md) · [Ma trận truy vết](../TRACEABILITY_V02.md) · [Sơ đồ](../DIAGRAMS_V02.md)

### Thử giao diện cục bộ

Chưa có bản cài Flutter. Dùng [prototype HTML](../prototype-v02/index.html) với dữ liệu giả. Từ thư mục gốc, nếu có Python 3, chạy `python -m http.server 8765 --bind 127.0.0.1 --directory .docs/prototype-v02` và mở `http://127.0.0.1:8765/`. Nhấn Ctrl+C để dừng máy chủ. Nếu thiếu index.html, kiểm tra [tình trạng triển khai](../IMPLEMENTATION_STATUS.md) trước khi thử.

1. Trong **Hội thoại**, bỏ chọn “Kèm giải thích ban đầu”, nhập “Nếu khối lượng tăng gấp ba thì sao?” và chọn “Xem trước câu hỏi”. Kiểm tra phần đã bỏ rồi hủy.
2. Đổi hồ sơ từ Sen sang Mây, mở lại bản xem trước và kiểm tra đích, model, mã khóa và phí trước khi duyệt. Không nhập khóa thật.
3. Trong **Vùng ảnh**, chọn vùng ② và đối chiếu OCR với F = ma. Mở bước duyệt riêng vùng ảnh rồi hủy. Trong **Công cụ**, thử cấp và rút quyền plugin và MCP.
4. Trong **Lịch học**, chọn giờ, đặt lịch và thử “Khôi phục bài đang dở”. Chọn “Chia sẻ thẻ qua Zalo” rồi hủy. Việc mở bảng chia sẻ không xác nhận người nhận đã nhận tin.
5. Trong **Phiên thử**, dùng mã mẫu 1 cho Skydive giả và thử ngắt kết nối. Với Shell giả, nhập mã 3 ngoài phạm vi và kiểm tra tác vụ bị chặn. Tải lại trang để kết thúc quyền thử.

Đây là kịch bản đối chiếu thiết kế. Ghi riêng bước chưa có trên giao diện. Không suy ra quyền thiết bị, chất lượng OCR, phí thật hoặc khả năng gửi Zalo từ bản web.

### Build sau khi có mã Flutter

| Môi trường | Trình tự kiểm tra |
|---|---|
| Chung | Đi tới thư mục ứng dụng có pubspec.yaml. Ghi phiên bản từ `flutter doctor -v`. Chạy lần lượt `flutter pub get`, `flutter analyze`, `flutter test` và `flutter devices`. Dừng để xử lý lỗi trước khi chạy trên thiết bị. |
| Android | Chuẩn bị Android SDK và Java tương thích. Thay mã thiết bị trong `flutter run -d <device-id>`. Dùng adapter giả, ứng dụng mẫu và thiết bị không Root. Chỉ thử quan sát khi có đồng ý cho phiên. |
| iOS | Dùng macOS và Xcode, cấu hình ký phù hợp. Thử Simulator trước, sau đó iPhone thật. Kiểm tra bộ chọn, chia sẻ và thao tác thủ công riêng. |

Khi bị từ chối micro, nhập chữ. Khi bảng nổi không khả dụng, dùng giao diện trong app. Nếu Zalo vắng mặt hoặc không nhận loại tệp, hủy và tự chọn lại đích. Skydive chỉ mô phỏng. Không chạy lệnh thiết bị hoặc xin Root để thử tài liệu.

Trước khi đóng, hủy lịch thử, ngắt công cụ, kết thúc phiên và xóa dữ liệu mẫu đã chủ động lưu. Ghi môi trường và lỗi đã lọc vào [kết quả thử](../TEST_RESULTS.md).

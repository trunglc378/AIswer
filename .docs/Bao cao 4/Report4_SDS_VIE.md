# AIswer · Báo cáo 4 — Thiết kế phần mềm

**Thiết kế mục tiêu.** Chưa có cấu trúc source Flutter để xác nhận ánh xạ.

## Thành phần
| Thành phần | Trách nhiệm |
|---|---|
| Flutter UI / Dart | Nhập, sửa, hiển thị đích nhận, xác nhận và trình bày kết quả |
| Điều phối phiên | Quản lý snapshot bản nháp, vô hiệu xác nhận khi có thay đổi, ngăn gửi lặp |
| OCR Adapter | Đề xuất ML Kit trên Android và Apple Vision trên iOS; thử dữ liệu tiếng Việt khi ngoại tuyến trước khi chọn chính thức |
| Provider Adapter | Một nhà cung cấp qua HTTPS; timeout, phân loại lỗi; không chuyển hướng, không tự thử lại |
| Secure Store | Android Keystore bảo vệ khóa mã hóa dùng cho thông tin API; iOS Keychain lưu bí mật với phạm vi không đồng bộ/chuyển thiết bị; cấu hình thực tế phải được thử nghiệm |

## Trạng thái và hợp đồng
Draft → OCR (nếu có) → Review → Sending → Result hoặc Error. Chỉ nút xác nhận trong Review mới được tạo Sending. Snapshot gồm nội dung, tên miền, provider/model và số hiệu bản nháp; khi đổi bản nháp hoặc đích, phải xem lại. Kết quả muộn của yêu cầu đã hủy không gắn vào phiên mới. Nếu hủy sau khi mạng đã gửi, không hứa thu hồi nội dung từ nhà cung cấp.

Đầu vào đề xuất: QuestionDraft (text, revision), ProviderConfig (provider, model, host; không có khóa), RequestSnapshot (text, revision, destination, requestId). Đầu ra hợp đồng nội bộ: AnswerResult (suggestedAnswer tùy chọn, explanation, uncertainty, missingContext). Kiểm cấu trúc/độ dài; kết quả không hợp lệ báo lỗi thay vì thực thi hoặc đoán đáp án. Không định nghĩa backend riêng hay endpoint giả của AIswer.

## Vòng đời dữ liệu
| Dữ liệu | Nơi xử lý | Thời hạn/đích |
|---|---|---|
| Ảnh | Bộ chọn hệ thống, bộ nhớ hoặc vùng cache riêng | Chỉ OCR; xóa bản tạm sau khi không còn cần; dọn phiên bỏ dở khi mở lại; không xóa ảnh gốc |
| Bản nháp/lời giải | Bộ nhớ phiên | Chỉ phần chữ đã duyệt tới nhà cung cấp; không lưu DB mặc định |
| Khóa | Kho bí mật hệ điều hành | Chỉ gửi cho đích cấu hình dưới dạng thông tin xác thực; không sao lưu hoặc log |
| Cấu hình không bí mật | Vùng riêng của app | Provider/model; không sinh tệp đính kèm chẩn đoán mặc định |

## Ranh giới phát hành
Tách adapter giả dùng trong test khỏi đường gửi thật; không nhúng tài khoản thử hoặc cấu hình HTTP vào bản phát hành. Kiểm quyền Manifest hợp nhất, thành phần được xuất, quyền và cấu hình mạng iOS, bản sao lưu, dependency và giấy phép. Không nhập dữ liệu nội bộ. Không tuyên bố OCR hỗ trợ mọi ảnh hoặc nhà cung cấp không lưu dữ liệu; chính sách lưu của nhà cung cấp là việc cần kiểm trước khi chọn.

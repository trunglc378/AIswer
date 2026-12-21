# AIswer · Báo cáo 2 — Kế hoạch quản lý dự án

## Phạm vi, nhân lực và mốc
Một người phát triển; quản lý theo sản phẩm kiểm chứng được, không ấn định ngày phát hành trước khi xác nhận môi trường.

| Mốc | Đầu ra | Điều kiện chuyển mốc |
|---|---|---|
| P0 | Chọn định danh ứng dụng, SDK, công cụ kiểm thử mạng và nhà cung cấp; dựng Flutter độc lập | Ghi phiên bản thật, chốt mẫu giả và chạy app mẫu Android; lập kế hoạch máy Mac |
| P1 | Luồng văn bản, xem trước, API giả, kết quả và lỗi | TC-01/04/05/08 chạy bằng dữ liệu giả, chưa cần khóa thật |
| P2 | OCR cục bộ, khóa bảo mật, HTTPS và API thật được phép | TC-02/03/06/07/09/10 đạt trên Android; kiểm soát chi phí đã cấu hình |
| P3 | Build và kiểm thử iOS, rà soát gói phát hành | TC-11 trên iPhone; toàn bộ ca chặn phát hành đạt riêng theo nền tảng |
| Sau MVP | Xem xét ngân hàng câu hỏi và ôn tập | Thay đổi yêu cầu, dữ liệu lưu và kiểm thử được duyệt riêng |

## Kiểm soát thay đổi
Mỗi thay đổi ghi phạm vi, mã FR/SEC/TC bị ảnh hưởng, dữ liệu đi đâu và kết quả kiểm thử. Chưa có bằng chứng thì giữ Not Run/Blocked; không dùng kết quả SATW thay thế. Giữ tài liệu nghiên cứu đọc riêng, không đưa vào gói phát hành hoặc nhánh công khai.

## Rủi ro quản lý
Thiếu macOS/iPhone: phát triển luồng Android và test Dart trước, giữ iOS “chưa xác minh”. OCR tiếng Việt sai: cho sửa và dùng bộ ảnh tổng hợp có dấu ở P2. API thay điều khoản hoặc vượt chi phí: kiểm chứng giá/giới hạn trước khi dùng API thật, test bằng adapter giả. Thay đổi quyền/thư viện: rà gói sau hợp nhất, không chỉ rà nguồn.

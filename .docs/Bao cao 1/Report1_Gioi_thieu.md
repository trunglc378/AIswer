# AIswer · Báo cáo 1 — Giới thiệu dự án

## I. Lịch sử thay đổi
| Phiên bản | Nội dung |
|---|---|
| 0.1 | Đặt tên AIswer; chuyển bản giới thiệu sang hồ sơ Markdown, bổ sung ranh giới từ phân tích Mika. |

## II. Thuật ngữ
| Từ | Nghĩa |
|---|---|
| OCR | Nhận dạng chữ trong ảnh |
| MVP | Bản tối thiểu để kiểm chứng luồng sử dụng chính |
| API AI | Giao diện gửi nội dung và nhận kết quả từ nhà cung cấp AI |
| Bản phát hành | Gói ứng dụng được biên dịch và ký theo nền tảng |

## III. Giới thiệu dự án
### 1. Tổng quan
AIswer là trợ lý học tập cá nhân trên Android và iOS, do Đàm Quang Trung phát triển. Người phát triển phụ trách cả yêu cầu, triển khai và kiểm thử; người dùng mục tiêu là người tự học với bài luyện được phép dùng AI.
### 2. Bối cảnh
Khi gặp câu hỏi trong tài liệu hoặc ứng dụng khác, người học thường phải gõ lại, chuyển ứng dụng và tự lọc thông tin không liên quan. Kết quả AI cũng có thể sai dù trình bày thuyết phục.
### 3. Giải pháp hiện có
Chat AI thông thường nhận câu hỏi trực tiếp nhưng người dùng tự kiểm tra dữ liệu gửi đi. Một trợ lý tổng quát như Mika cho phép tương tác sâu hơn với điện thoại; các khả năng đó không cần thiết đối với phạm vi AIswer.
### 4. Giải pháp đề xuất
Một dự án Flutter/Dart, hai bản phát hành. Luồng chính: dán câu hỏi hoặc chọn ảnh → OCR cục bộ nếu là ảnh → sửa và xem trước → xác nhận → nhận lời giải → tự đối chiếu. Bản Android làm trước trên Windows; iOS kiểm chứng riêng với macOS/Xcode.
### 5. Phạm vi và giới hạn
MVP chỉ hỗ trợ ảnh do người dùng chọn và văn bản nhập trực tiếp, một nhà cung cấp được cấu hình, không lưu lịch sử mặc định và không gửi ảnh. Không tự nhập/nộp bài, đọc màn hình nền, thông báo hay dữ liệu cá nhân; không dùng Shell, ADB đặc quyền, Root, Jailbreak, MCP hoặc relay. Không dùng cho bài thi không cho phép AI. Mở rộng ngân hàng câu hỏi, ôn tập và lịch sử là đề xuất sau MVP, không cam kết.
### 6. Điều kiện bàn giao
Bản thử có ca ngoại tuyến, cổng xác nhận không gửi trước, xử lý lỗi không rò khóa, kiểm thử nội dung cố sai khiến AI thực hiện hành động và bằng chứng riêng Android/iOS. Xem [Báo cáo 5](../Bao%20cao%205/Report5_Test_Documentation.md). Nhà cung cấp, giới hạn chi phí và nền tảng tối thiểu còn mở.

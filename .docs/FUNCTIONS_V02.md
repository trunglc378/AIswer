[Giải bài tập](EXERCISES.md) bổ sung EX-01–10 cho APK Android cá nhân, giữ nguyên 42 mã và 18 module gốc. Người dùng tự kiểm tra và tự nộp trong ứng dụng nguồn. Ví dụ bạn nhập ba trang từ A, giải cả bài và sao chép lời giải. Với B có API nháp được phép, bạn duyệt nhóm đáp án cần điền.

# AIswer 0.2 · 42 chức năng qua ví dụ

Đây là hành vi dự kiến trong [phạm vi 0.2](SCOPE_V02.md). Prototype web chỉ mô phỏng. Mọi thao tác Android phụ thuộc quyền, thiết bị và kịch bản được phép.

## AI và học tập

| Mã | Chức năng | Module | Ví dụ |
|---|---|---|---|
| AI-01 | Trò chuyện với AI | M01 | Hỏi vì sao trời mưa, rồi hỏi tiếp “Thế còn mưa đá?” mà không phải nhắc lại chủ đề. |
| AI-02 | Kết nối nhiều nhà cung cấp AI | M02 | Chọn nhà cung cấp A cho bài tiếng Anh và B cho toán, xem lại nơi nhận trước khi gửi. |
| AI-03 | Quản lý nhiều API Key | M02 | Đặt tên khóa “Cá nhân” và “Lớp học”, thu hồi khóa lớp khi hết khóa học. |
| AI-04 | Luân chuyển API Key | M02 | Thay khóa theo lịch của trường, dừng tác vụ còn dùng khóa cũ. |
| AI-05 | Xử lý mô hình dự phòng | M02 | Khi model chính lỗi, xem giá model thay thế rồi quyết định có thử lại. |
| AI-06 | Phân tích hình ảnh | M03 | Khoanh biểu đồ nhiệt độ và duyệt riêng vùng ảnh để AI giải thích xu hướng. |
| AI-07 | Tạo hình ảnh | M03 | Tạo tranh minh họa vòng tuần hoàn nước, xem trước rồi chọn lưu. |
| AI-08 | Tạo video | M03 | Yêu cầu video ngắn mô tả các pha của Mặt Trăng. |
| AI-09 | Xử lý âm thanh | M03 | Cắt 20 giây khó nghe từ bài luyện phát âm rồi phát lại. |
| AI-10 | Chuyển giọng nói thành văn bản | M03 | Đọc câu hỏi bằng giọng nói và sửa tên riêng trước khi gửi. |
| AI-11 | Chuyển văn bản thành giọng nói | M03 | Nghe ứng dụng đọc bản tóm tắt khi đi xe buýt, tạm dừng khi đến trạm. |
| AI-12 | Ghi nhớ thông tin người dùng | M04 | Cho phép nhớ sở thích “giải thích bằng ví dụ lớp 8”, sau đó có thể xóa. |
| AI-13 | Quản lý kho kiến thức | M05 | Nhập giáo trình, tìm định nghĩa có dẫn nguồn, thay bản cũ và cập nhật kết quả tìm kiếm. |
| AI-14 | Quản lý kỹ năng | M06 | Bật kỹ năng luyện từ vựng cho buổi học rồi tắt khi chuyển môn. |
| AI-15 | Xây dựng và quản lý Prompt | M06 | Lưu mẫu “Tạo 5 câu hỏi về {chủ đề}” và quay lại phiên bản trước khi cần. |
| AI-16 | Kiểm tra lại câu trả lời | M07 | So hai lời giải bài toán và đánh dấu bước đổi dấu cho kết quả khác nhau. |

## Tương tác Android

| Mã | Chức năng | Module | Ví dụ |
|---|---|---|---|
| AND-01 | Đọc cấu trúc giao diện | M11 | Trong phiên được phép, tìm tiêu đề bài đọc và bỏ qua ô mật khẩu. |
| AND-02 | Chụp màn hình | M11 | Cho phép chụp vùng đề bài rồi kết thúc phiên chụp. |
| AND-03 | Nhận dạng văn bản OCR | M11 | Đọc chữ từ ảnh trang sách ngay trên máy và sửa chữ nhận sai. |
| AND-04 | Nhấn vào phần tử | M12 | Nhấn “Bài tiếp theo” theo kịch bản đã duyệt, dừng nếu có hai nút trùng tên. |
| AND-05 | Nhấn giữ | M12 | Nhấn giữ một từ để mở menu tra nghĩa theo kịch bản. |
| AND-06 | Thực hiện cử chỉ | M12 | Cuộn xuống một trang trong bài đọc và dừng ở cuối bài. |
| AND-07 | Nhập văn bản | M12 | Điền đoạn tóm tắt đã duyệt vào ô nháp, để bạn tự nộp. |
| AND-08 | Mở ứng dụng | M12 | Mở ứng dụng từ điển đã chọn. |
| AND-09 | Chuyển ứng dụng | M12 | Chuyển từ từ điển về ứng dụng học theo kịch bản được phép. |
| AND-10 | Xử lý clipboard | M12 | Chọn dán một câu vừa sao chép để dịch, không theo dõi clipboard nền. |
| AND-11 | Hiển thị lớp giao diện nổi | M13 | Hiện bảng nhỏ có nút dừng khi đang đọc tài liệu. |
| AND-12 | Theo dõi thay đổi màn hình | M11 | Chờ trang bài tập tải xong, quá thời gian thì dừng. |
| AND-13 | Xác định trường nhập liệu | M11 | Phân biệt ô ghi chú với ô đăng nhập trước khi điền. |
| AND-14 | Tương tác liên kết và hệ thống | M12 | Xem đích của liên kết bài giảng trước khi mở. |

## Tự động hóa

| Mã | Chức năng | Module | Ví dụ |
|---|---|---|---|
| AUTO-01 | Phân tích yêu cầu người dùng | M08 | Tách yêu cầu “Ôn chương 3 tối nay” thành đọc, tóm tắt và tự kiểm tra. |
| AUTO-02 | Lựa chọn công cụ | M08 | Chọn tìm trong giáo trình cho câu hỏi về sách, chọn OCR nếu đầu vào là ảnh. |
| AUTO-03 | Thực thi nhiều bước | M08 | Đọc trang sách, tạo bản tóm tắt rồi soạn câu hỏi ôn tập. |
| AUTO-04 | Lặp lại quy trình | M09 | Chạy lại quy trình tạo thẻ ghi nhớ cho chương tiếp theo. |
| AUTO-05 | Ghi nhận hướng dẫn | M09 | Lưu các bước bạn chủ động chỉ dẫn để soạn đề cương. |
| AUTO-06 | Học quy trình | M09 | Từ hai ví dụ bạn chọn, đề xuất mẫu ôn bài và chờ duyệt. |
| AUTO-07 | Lập lịch nhiệm vụ | M10 | Đặt lịch nội bộ nhắc ôn từ mới lúc 20 giờ. |
| AUTO-08 | Kích hoạt nhiệm vụ theo điều kiện | M10 | Khi thêm tài liệu vào bộ môn Sử trong app, đề xuất tạo câu hỏi. |
| AUTO-09 | Khôi phục nhiệm vụ gián đoạn | M10 | Mở lại sau gián đoạn ở bước duyệt, tránh gửi lại yêu cầu đã xử lý. |
| AUTO-10 | Yêu cầu người dùng xác nhận | M14 | Xem văn bản, nơi nhận và chi phí trước khi đồng ý gửi. |
| AUTO-11 | Kiểm soát hành động nguy hiểm | M14 | Chặn thao tác nhập mật khẩu dù nội dung tài liệu yêu cầu. |
| AUTO-12 | Chuyển quyền điều khiển cho người dùng | M14 | Gặp bước cần đăng nhập thì dừng để bạn tự thao tác. |

## Các tích hợp bổ sung

- **Plugin** — Bật tiện ích tạo thẻ học đã duyệt. Khi thu hồi, tác vụ đang chờ phải dừng.
- **MCP** — Cho phép một công cụ tra cứu thư viện. Nếu máy chủ đổi mô tả công cụ, duyệt lại trước khi dùng.
- **Chia sẻ** — Mở bảng chia sẻ để bạn chọn Zalo và tự gửi đề cương. Mở bảng chưa chứng minh gửi thành công.
- **Skydive** — Thử ngắt một phiên kết nối giả. Tích hợp thật còn thiếu giao thức được phép.
- **Terminal và Shell** — Xem kết quả một lệnh chẩn đoán cục bộ được phép, có thể hủy, không tự nâng quyền.

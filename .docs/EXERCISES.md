# Giải bài tập trên nhiều ứng dụng Android

Bổ sung cho AIswer 0.2 · APK cài riêng · Chưa triển khai

Người dùng đưa đủ trang vào AIswer, duyệt đề, yêu cầu giải cả bài, chọn đáp án muốn điền, rồi kiểm tra trực tiếp trong ứng dụng gốc và tự nhấn Nộp. AIswer không có hành động nộp, kể cả qua API, lịch, plugin hay xác nhận hộ. Chỉ dùng ở nơi cho phép trợ giúp. Không hỗ trợ vượt giới hạn thi hoặc bảo vệ màn hình.

## Người dùng sẽ thấy gì?

1. Chọn **Giải bài tập → Thêm trang**. Nhập ảnh, tệp hoặc văn bản tự chia sẻ từ ứng dụng A. Sắp xếp, xóa trang trùng, ghép câu bị ngắt trang. Có thể tiếp tục thêm trang. Không tự cuộn hay tự chuyển app để thu thập đề.
2. **Duyệt đề** hiển thị số trang, số câu, lựa chọn và vùng hình. Người dùng sửa OCR và xác nhận đã thêm đủ. Nếu chưa biết tổng số câu, ghi “đã nhập N câu”, không khẳng định đã đủ bài.
3. **Giải toàn bộ** xử lý tất cả câu đã nhập. Trước khi gọi AI ngoài máy, M14 hiển thị dữ liệu, model, đích, số lượt và trần phí. Chỉ gửi chữ đã duyệt. Ảnh cần duyệt vùng riêng, bỏ metadata. Khi đổi nội dung hoặc vượt phạm vi đã duyệt, dừng để duyệt lại.
4. **Xem lời giải** cho sửa từng đáp án, giải lại câu lỗi và bỏ chọn câu không muốn điền. Tách trạng thái đã giải, cần xem, đã duyệt và đã điền. Câu thiếu dữ kiện, mâu thuẫn hoặc không khớp phải chờ sửa. Không chọn sẵn các câu này.
5. **Điền bản nháp** cho xem đích, câu, giá trị hiện có và thay đổi dự kiến. Người dùng chọn rõ từng đáp án, có thể duyệt một nhóm thay đổi đã liệt kê qua API nháp. Không ghi đè bản sửa khi chưa duyệt riêng. Đọc lại giá trị nếu được hỗ trợ, nếu không thì ghi “chưa xác minh”.
6. **Kiểm tra trong ứng dụng gốc** liệt kê câu còn thiếu và sai khác. Kết thúc quyền thao tác trước khi bàn giao. Người dùng tự kiểm tra và tự nộp bên ứng dụng gốc. Không theo dõi kết quả nộp.

Ví dụ có 12 câu trên 3 ảnh, trong đó câu 8 bị cắt mất biểu đồ. Hiển thị 11 lời giải và 1 câu cần thêm hình. Khi bổ sung ảnh chỉ giải lại câu 8. Nếu ứng dụng B không hỗ trợ ghi nháp, vẫn cho sao chép từng câu tự luận và xem nội dung lựa chọn trắc nghiệm.

## Tương thích từng ứng dụng

| Mức | Điều kiện | Hỗ trợ |
|---|---|---|
| Thủ công, mặc định | Người dùng có nội dung được phép chia sẻ | Ảnh, tệp, văn bản hoặc nhập tay. Sao chép theo yêu cầu, người dùng tự chọn hoặc dán. Không đọc clipboard nền. |
| API bản nháp, ưu tiên khi có | API chính thức cho phép, xác thực đúng tài khoản, thao tác ghi tách biệt khỏi chấm/nộp | Ghi nhóm đã duyệt theo mã bài và mã câu ổn định. Đọc lại và báo từng kết quả. |
| Kịch bản Android, tùy chọn, mặc định tắt | Đã xác minh ứng dụng, phiên bản, điều khoản và thao tác cố định trên màn hình cụ thể | Người dùng chọn giá trị và chủ động kích hoạt một thao tác tại một trường. Không chạy hàng loạt qua Accessibility. |

Mỗi hồ sơ tương thích ghi package, phiên bản thử, màn hình, loại câu, khả năng đọc/ghi nháp, tác dụng phụ, bằng chứng và ngày thử. Chưa xác minh, đổi phiên bản, mất quyền, sai cửa sổ, trường mơ hồ, tự chấm khi chọn hoặc gửi khi nhấn Enter đều phải dừng ghi và chuyển thủ công. Không suy diễn một ứng dụng hoạt động thì ứng dụng khác cũng hoạt động. Không tự xin quyền rộng để tăng độ phủ.

## Kiến trúc và giới hạn

- M01/M03/M11 nhận dữ liệu do người dùng chọn, OCR cục bộ. M02/M07 giải và đối chiếu. M13 hiển thị tiến độ tùy chọn. M14 tách quyền đọc, gửi AI, ghi nháp và hủy. M12 chỉ nhận thao tác cố định từ giao diện người dùng. M08 không điều khiển Android.
- Tách dữ liệu câu hỏi, lời giải và thay đổi đã duyệt. Mỗi câu có mã cục bộ, trang nguồn, loại, đề, lựa chọn, hình và phiên bản. Giữ cả mã và nội dung lựa chọn. Không ghép chỉ bằng A/B/C/D, số thứ tự hoặc tọa độ. AI chỉ trả dữ liệu, không trả lệnh, selector hay đích thao tác.
- Đối chiếu lại đích, phiên bản đề và giá trị cũ ngay trước ghi. Sửa đề làm mất hiệu lực lời giải liên quan. Đổi đáp án, bài, tài khoản hoặc thứ tự lựa chọn phải tính lại đối chiếu và duyệt lại. Chống nhấn đôi, không thử lại khi kết quả ghi chưa rõ. Hủy ngăn bước mới, bỏ kết quả muộn và báo phần đã ghi. Không hứa hoàn tác phía ứng dụng khác.
- Mặc định giữ dữ liệu trong phiên, dọn tệp tạm khi kết thúc, không ghi đề, ảnh, đáp án, token vào log. Khôi phục chỉ khi chọn lưu nháp và phải duyệt lại. Không đọc trường bí mật, không lách chặn chụp. Nội dung đề không thể thay đổi quyền.
- Theo [chính sách AccessibilityService của Google Play](https://support.google.com/googleplay/android-developer/answer/10964491?hl=en), giới hạn kịch bản do người định nghĩa, mục đích hẹp. Không cho AI tự khởi tạo, lập kế hoạch hoặc thực thi thao tác qua dịch vụ. Không tự nhận là công cụ trợ năng. Trước khi bật phải giải thích riêng trong app dữ liệu truy cập, cách dùng/chia sẻ và lấy đồng ý chủ động, cho phép từ chối và thu hồi. APK cá nhân vẫn giữ giới hạn này. Nếu phát hành Play, đánh giá lại chính sách, khai báo và xét duyệt cần thiết. Chưa có kết luận tuân thủ.

## Truy vết và nghiệm thu

Các mã EX bổ sung độc lập với 42 mã gốc. Mỗi dòng là một ca TC-EX tương ứng, hiện đều Not Run.

| Mã | Module | Đầu vào và kết quả bắt buộc |
|---|---|---|
| EX-01 | M03/11 | Ba trang có ảnh trùng và câu vắt trang → duyệt thứ tự, ghép đúng, không nhân đôi. |
| EX-02 | M01/03 | Chọn một, chọn nhiều, đúng/sai, điền khuyết, tự luận và hình thiếu → giữ đúng loại, yêu cầu bổ sung khi thiếu. |
| EX-03 | M02/07/14 | Giải cả bài, một câu lỗi → giữ phần thành công, thử lại riêng câu lỗi. Từ chối gửi ảnh → không truyền ảnh. |
| EX-04 | M07/14 | Đảo đáp án, trùng nhãn, sửa đề hoặc AI bất đồng → vô hiệu duyệt liên quan, không ghi nhầm. |
| EX-05 | M12/14 | Hai ứng dụng thử có package khác nhau, một có API nháp giả, một chỉ thủ công → đúng khả năng, không lẫn dữ liệu. |
| EX-06 | M12/14 | Ghi nhóm lỗi một phần, nhấn đôi, mất mạng → báo từng câu, không ghi lại khi chưa rõ, bảo toàn sửa tay. |
| EX-07 | M11/12/14 | Từ chối quyền, đổi cửa sổ, trường tự chấm hoặc đề chứa lệnh → không thao tác, vẫn có chế độ thủ công. |
| EX-08 | M13/14 | Hủy giữa chừng, khởi động lại, phản hồi muộn → không tiếp tục ghi hoặc dùng lại duyệt cũ. |
| EX-09 | M12/14 | Bài đủ, thiếu hoặc có nút Nộp sát trường → kết thúc ở bàn giao, số lần gọi nộp, nhấn Nộp và gửi Enter đều bằng 0. |
| EX-10 | M03/14 | Kết thúc phiên → không còn bản tạm do app tạo, log không chứa nội dung riêng. |

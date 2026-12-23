# Giải bài tập tự động trên ứng dụng Android (Ứng dụng A)

Cập nhật cho AIswer bản dùng thật · APK Android · Tích hợp Bảng nổi chạy nền, OCR cục bộ (ML Kit), AI thật (Gemini/OpenAI) và Tự động điền vào Ứng dụng A.

## Quy trình chuẩn

1. **Người dùng mở Ứng dụng A**: Tự đăng nhập và mở màn hình bài tập trên Ứng dụng A.
2. **AIswer tự động thu thập đề (Bảng nổi / Chạy nền)**: Thông qua nút nổi `AIswer` hoặc dịch vụ Trợ năng (`AiswerAccessibilityService`), AIswer tự động đọc/copy văn bản hoặc chụp ảnh màn hình bài tập từ Ứng dụng A, sau đó chạy **ML Kit OCR cục bộ** để chuẩn hóa thành văn bản câu hỏi.
3. **AI giải bài tập**: AIswer gửi nội dung câu hỏi qua **Google Gemini API** hoặc **OpenAI / Compatible API** (dùng API Key do người dùng cấu hình và lưu cục bộ trên thiết bị) để giải chi tiết từng câu.
4. **AIswer tự động điền kết quả vào Ứng dụng A**: AIswer tự động điền đáp án vào các ô nhập liệu / lựa chọn trắc nghiệm tương ứng trên Ứng dụng A.
   - *Đã loại bỏ chức năng "Điền bản nháp (Draft API)" vì không cần thiết.*
5. **Người dùng tự kiểm tra & quyết định nộp bài**: AIswer **tuyệt đối không bao giờ** nhấn nút Nộp bài / Gửi / Submit. Người dùng tự kiểm tra lại bài làm trực tiếp trên Ứng dụng A và tự quyết định nộp bài hay không.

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

# AIswer · Rủi ro và kiểm soát từ phân tích Mika

Nguồn tham khảo cục bộ: báo cáo tổng hợp và 14 chuyên đề trong thư mục nghiên cứu Mika, bản phân tích ghi Git HEAD e8b538562. Phát hiện từ đọc tĩnh là khả năng có điều kiện, không phải kết luận có mã độc, đã khai thác hay đã gửi dữ liệu. Bản trích xuất không thuộc mã nguồn, build hay gói phát hành AIswer.

| Chuyên đề nguồn | Quyết định AIswer | Kiểm chứng |
|---|---|---|
| 01, 02, 03, 12: dữ liệu điện thoại, màn hình, thông báo và quyền | Chỉ nhận văn bản hoặc ảnh tự chọn; không đọc ứng dụng bên ngoài hoặc yêu cầu quyền rộng | TC-02/03/09 |
| 04, 09: máy chủ từ xa, HTTP và chứng chỉ | Chỉ một nhà cung cấp được chọn, hiển thị đích, HTTPS, không redirect hoặc relay | TC-04/06 |
| 05, 07, 10: cấp quyền hàng loạt, shell, trình chạy và công cụ | Không cài hoặc chạy các thành phần đó; AI trả văn bản, không có quyền hành động | TC-08/09 |
| 06, 14: thư viện đóng gói, dấu vết nguồn | Rà nguồn độc lập, phiên bản, giấy phép và quyền; không mang bản nhị phân Mika sang | TC-09 |
| 08, 11, 13: bí mật dạng rõ, dữ liệu lưu và sao lưu | Không xuất cấu hình chứa khóa, không log nội dung, không lưu lịch sử mặc định, dọn ảnh tạm | TC-03/07 |

Rủi ro còn lại: nhà cung cấp có chính sách giữ dữ liệu riêng, OCR đọc sai, AI giải sai, và khóa trên thiết bị người dùng không bảo đảm an toàn trước thiết bị đã bị xâm phạm. Không thử khóa thật trước khi chốt nhà cung cấp và giới hạn chi phí. Căn cứ nghiệm thu nằm ở [Báo cáo 5](Bao%20cao%205/Report5_Test_Documentation.md), không dựa vào mức điểm của Mika.

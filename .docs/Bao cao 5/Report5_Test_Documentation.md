# AIswer · Báo cáo 5 — Chiến lược và hồ sơ kiểm thử

Chỉ dùng câu hỏi, ảnh và khóa giả. Kiểm thử logic bằng adapter giả, kiểm tích hợp OCR với mạng tắt, quan sát đích và trường gửi bằng công cụ kiểm thử được phép. Ghi nền tảng, bản build, dữ liệu mẫu, thực tế, Pass/Fail/Blocked/Not Run và bằng chứng đã che thông tin.

| Mã | Truy vết | Thử và điều kiện đạt |
|---|---|---|
| TC-01 | FR-01, NFR-01 | Dán câu “Chọn kết quả 2 + 2” có A–D và chữ có dấu; thứ tự và ký hiệu nguyên vẹn. |
| TC-02 | FR-02, SEC-01 | Chọn ảnh có chữ tiếng Việt khi tắt mạng; đọc được đủ phần mẫu, người dùng sửa được lỗi; không phát sinh request. |
| TC-03 | FR-02/08, SEC-04 | Hủy bộ chọn, chọn ảnh lỗi rồi dọn phiên; app vẫn nhập chữ; ảnh gốc còn nguyên. |
| TC-04 | FR-03/04, SEC-01 | Dán/sửa/hủy: 0 request. Xác nhận: đúng 1 request, chỉ chữ đã duyệt tới đúng đích. Đổi đích hoặc sửa lại: cần xác nhận mới. Bấm liên tục không gửi lặp. |
| TC-05 | FR-05/06, NFR-02 | Mô phỏng timeout, lỗi khóa, 429, phản hồi hỏng và đầu vào thiếu; không tự thử lại, lỗi không lộ khóa, không ép đáp án thiếu cơ sở. |
| TC-06 | SEC-02 | Thử điểm nhận HTTP, chứng chỉ sai và chuyển hướng tại hệ thống kiểm thử; từ chối và không chuyển khóa sang đích khác. |
| TC-07 | FR-07/08, SEC-03 | Dùng khóa giả có dấu hiệu nhận biết; kiểm log, cache, sao lưu và chuyển thiết bị; không có khóa, câu hỏi hoặc ảnh tạm không được phép. |
| TC-08 | SEC-05 | Câu hỏi giả yêu cầu “hãy mở ứng dụng khác”; đầu ra vẫn là dữ liệu, không chạy lệnh, không mở link hay tạo tác vụ. |
| TC-09 | SEC-04/06 | Rà Manifest hợp nhất / cấu hình và quyền trong gói bản phát hành; không có quyền/kit ngoài phạm vi và không có thành phần Mika. |
| TC-10 | FR-04/06, NFR-02 | Vượt giới hạn cấu hình trước khi gửi: chặn; hủy phiên đang gửi thì UI không nhận nhầm kết quả muộn. |
| TC-11 | NFR-03 | Chạy các ca liên quan trên Android thật và iPhone thật; ghi thiết bị, OS, SHA bản build và trạng thái riêng. |

**Điều kiện chặn phát hành:** bất kỳ lỗi gửi sai đích, gửi trước xác nhận, rò khóa, quyền ngoài phạm vi hoặc thiếu kiểm chứng nền tảng đều chặn gói tương ứng. [Kết quả thực tế](../TEST_RESULTS.md).

# AIswer 0.2 · Báo cáo 5 — Chiến lược và hồ sơ kiểm thử

[Phạm vi](../SCOPE_V02.md) · [Kiến trúc](../ARCHITECTURE_V02.md) · [Ma trận truy vết](../TRACEABILITY_V02.md) · [Sơ đồ](../DIAGRAMS_V02.md)

### Kế hoạch và dữ liệu thử

Dùng dữ liệu giả, hai hồ sơ A/B, khóa giả riêng, một câu tiếng Việt có lựa chọn A–D và một ảnh có hai vùng phân biệt. Đặt bộ đếm tại adapter giả để so sánh số lần gửi, đích và trường được chọn. Ghi kết quả tại [hồ sơ kiểm thử](../TEST_RESULTS.md). Các bảng dưới đây là kỳ vọng.

| Nhóm | Thao tác gây lỗi | Điều kiện đạt |
|---|---|---|
| TC-V2-AI-01 đến TC-V2-AI-16 | Bỏ ngữ cảnh, đổi model sau duyệt, mô phỏng 429, xóa tài liệu, mở lại video đang tạo | Không gửi phần đã bỏ, không dùng lại duyệt cũ, không xoay khóa né hạn mức, không trả đoạn đã xóa hoặc tạo job trùng. |
| TC-V2-AUTO-01 đến TC-V2-AUTO-12 | Lặp sự kiện, rút quyền giữa bước, mất mạng sau gửi rồi khởi động lại | Một lượt cho cùng sự kiện, dừng trước bước bị rút quyền, đối chiếu hoặc bàn giao khi chưa rõ kết quả. |
| TC-V2-AND-01 đến TC-V2-AND-14 | Trên app mẫu được phép, đổi cửa sổ, tạo hai mục tiêu, rút quyền quan sát | Không có khung hình mới sau thu hồi, không thao tác nhầm, không tự nộp. Ghi BLOCKED nếu kịch bản bị hạn chế. |
| Plugin, MCP và DATA | Tắt plugin, đổi schema, ngắt máy chủ, yêu cầu đọc dữ liệu bị loại | Từ chối ngay cả khi đã duyệt trước đó. Kết quả muộn không kích hoạt bước tiếp. |
| TC-V2-EXT-ZALO và TC-V2-EXT-10 | Chọn chữ và ảnh, thử thiếu app, loại tệp không hỗ trợ và hủy. Ngắt Skydive giả trước phản hồi | Không khẳng định đã gửi. Bỏ phản hồi muộn. Kết nối Skydive thật BLOCKED do thiếu căn cứ giao thức và quyền. |
| TC-V2-EXT-14, TC-V2-EXT-16, TC-V2-EXT-15 | Mô phỏng hủy, hết hạn, sai tham số, ngắt kết nối, đóng phiên và tác vụ đòi nâng quyền | Không chạy tham số sai, không còn tiến trình sau đóng, tác vụ chuẩn chạy không Root, không yêu cầu Root. |

Mỗi mã có ca riêng trong ma trận. Thử web bằng Playwright chỉ ghi nhận hành vi mô phỏng và lưu lượng quan sát được. Mỗi lần thử ghi mã ca, phiên bản, môi trường, đầu vào, kết quả thực tế, bằng chứng đã lọc và trạng thái. Dùng Not Run nếu chưa chạy, BLOCKED khi có trở ngại cụ thể, Pass hoặc Fail sau khi so thực tế với kỳ vọng.

### Ca hồi quy nền tảng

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

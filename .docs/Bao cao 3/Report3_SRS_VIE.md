# AIswer 0.2 · Báo cáo 3 — Đặc tả yêu cầu phần mềm

[Phạm vi](../SCOPE_V02.md) · [Kiến trúc](../ARCHITECTURE_V02.md) · [Ma trận truy vết](../TRACEABILITY_V02.md) · [Sơ đồ](../DIAGRAMS_V02.md)

### Tác nhân và luồng nghiệp vụ

Người học khởi tạo yêu cầu và phê duyệt. Hệ điều hành kiểm soát quyền thiết bị. Nhà cung cấp AI và máy chủ MCP chỉ nhận dữ liệu được phép. Từng mã trong bảng 42 chức năng của phạm vi là một yêu cầu bắt buộc. Mã UC-Mxx và SCR-Mxx lần lượt chỉ ca sử dụng và màn hình của module tương ứng.

| Ca sử dụng | Khi người học thực hiện | Kết quả bắt buộc và ngoại lệ |
|---|---|---|
| UC-M01, UC-M02, UC-M14 | Soạn câu hỏi, chọn lượt, đích, model và khóa | SCR-M14 cho xem dữ liệu và phí. Thay bất kỳ lựa chọn nào phải duyệt lại. Khóa bị thu hồi làm dừng tác vụ. |
| UC-M03 | Chọn ảnh, âm thanh hoặc yêu cầu tạo phương tiện | Xem trước vùng ảnh, bản chép sửa được và mã tác vụ video. Từ chối micro vẫn nhập chữ được. |
| UC-M04, UC-M05 | Bật sở thích, nhập và tìm tài liệu | Tắt bộ nhớ ngăn truy xuất mới. Sửa tài liệu cập nhật chỉ mục. Xóa phải loại cả đoạn trích và cache tương ứng trong kho. |
| UC-M06, UC-M07 | Chọn kỹ năng, mẫu và kiểm tra lại | Loại kỹ năng tắt, hiển thị mẫu đúng phiên bản, nêu bất đồng và duyệt riêng mỗi lần gọi. |
| UC-M08, UC-M09, UC-M10 | Lập kế hoạch, dạy bằng ví dụ, duyệt quy trình và đặt lịch | Giới hạn bước, thời gian và phí. Hai kích hoạt trùng tạo tối đa một lượt. Khi bàn giao phải chờ người học tiếp tục. |
| UC-M11, UC-M12, UC-M13 | Chọn kịch bản Android cố định trong phiên được cấp | Dừng khi đổi cửa sổ, gặp trường bí mật, mục tiêu mơ hồ hoặc hết quyền. Bảng trong app thay bảng nổi nếu thiếu quyền. |
| UC-M15, UC-M16 | Chọn plugin hoặc công cụ MCP | Kiểm phiên bản, quyền, đích và cấu trúc tham số. Dừng khi quyền bị rút hoặc mô tả đổi. |
| UC-M17 | Chọn nội dung chia sẻ hoặc thử Skydive giả | Chỉ ghi nhận mở bảng chia sẻ nếu có bằng chứng. Ngắt phiên loại kết quả muộn. |
| UC-M18 | Tại máy, chọn chẩn đoán và duyệt qua M14 | Chỉ nhận tham số hợp lệ. Dừng khi hủy hoặc hết hạn. Từ chối mọi yêu cầu từ Agent, lịch và công cụ. |

### Quyền dữ liệu

DATA-07 và DATA-10 giới hạn ở phương tiện và tệp đã chọn. DATA-12 tắt mặc định, cho phép quên từng mục. Loại các nguồn DATA còn lại kể cả qua plugin. Lịch và thông báo nhắc do ứng dụng tạo. Mọi lần gửi, thay đổi dữ liệu hoặc phát sinh phí đều cần phê duyệt một lần cho đúng thao tác.

### Yêu cầu chức năng
| Mã | Yêu cầu quan sát được |
|---|---|
| FR-01 | Dán/sửa văn bản; giữ thứ tự và ký hiệu lựa chọn. |
| FR-02 | Chỉ đọc ảnh người dùng chọn; OCR chạy tại máy và không đòi AI trực tuyến. |
| FR-03 | Xem nội dung nguyên vẹn sẽ gửi cùng thông tin nhà cung cấp và tên miền; xác nhận sau mỗi lần đổi nội dung, model hoặc đích. Hủy không gửi. |
| FR-04 | Gửi một yêu cầu cho mỗi xác nhận; chống bấm lặp; kết nối chỉ tới đích HTTPS đã cấu hình. |
| FR-05 | Hiển thị đáp án đề xuất nếu đủ dữ kiện, lời giải và điểm chưa chắc; nếu đầu vào thiếu thì không ép chọn đáp án. |
| FR-06 | Không tự thử lại; cho phép người dùng chủ động thử lại bằng xác nhận mới. |
| FR-07 | Cho phép cấu hình/xóa khóa. Không hiển thị lại khóa nguyên văn, không đưa khóa vào báo cáo hoặc bản sao lưu. |
| FR-08 | Kết thúc phiên xóa dữ liệu tạm do app tạo; không lưu lịch sử câu hỏi mặc định và không xóa nguồn. |

### Yêu cầu phi chức năng và an toàn
| Mã | Tiêu chí |
|---|---|
| SEC-01 | Nhập và OCR ngoại tuyến. Chỉ gửi chữ đã duyệt trong luồng chữ. Chế độ thị giác cần duyệt riêng vùng ảnh đã bỏ metadata. |
| SEC-02 | Xác minh TLS, chỉ HTTPS, không tự chuyển hướng. Mỗi thao tác một đích. Đổi đích, model, khóa hay giá phải duyệt lại. |
| SEC-03 | Khóa trong vùng lưu bảo mật của hệ điều hành; không log request body, khóa, token, ảnh hoặc câu hỏi. Loại dữ liệu tạm/bí mật khỏi sao lưu, chuyển thiết bị và gói chẩn đoán. |
| SEC-04 | Cấm đọc nguồn DATA đã loại. Chỉ xét M11–M13 khi đủ quyền, đúng phiên và phù hợp chính sách. Không cho AI tự điều khiển thiết bị. |
| SEC-05 | Nội dung không tin cậy không cấp quyền. Plugin và MCP phải qua M14. Cấm tự mở URL, cài plugin, chạy lệnh từ nội dung hoặc nhận lệnh điều khiển từ xa. |
| SEC-06 | Chỉ dùng thành phần đã kiểm nguồn, phiên bản, giấy phép. Không dùng mã/thư viện từ bản Mika trích xuất; rà quyền và mô-đun thực tế của gói phát hành. |
| NFR-01 | Unicode tiếng Việt; nhập chữ vẫn hoạt động khi hủy chọn ảnh hoặc mất mạng. |
| NFR-02 | Hạn mức văn bản, hình ảnh, thời gian chờ và chi phí cấu hình trước khi chạy API thật; không tự tăng ngưỡng. |
| NFR-03 | Không ghi nhận Android/iOS đạt nếu chưa kiểm thử riêng trên từng nền tảng. |

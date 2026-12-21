# AIswer · Báo cáo 3 — Đặc tả yêu cầu phần mềm

## Tác nhân và use case
| Mã | Tác nhân | Điều kiện và luồng chính | Ngoại lệ |
|---|---|---|---|
| UC-01 | Người học | Dán câu hỏi và các lựa chọn → xem/sửa văn bản | Rỗng: không cho gửi, giải thích cần nhập nội dung |
| UC-02 | Người học, OCR cục bộ | Chọn một ảnh qua bộ chọn hệ thống → OCR → sửa văn bản | Hủy/tệp lỗi/ảnh mờ: không gửi; cho nhập tay |
| UC-03 | Người học, nhà cung cấp AI | Có bản xem trước và đích hợp lệ → xác nhận → nhận lời giải | Mất mạng, lỗi khóa, quá giới hạn, quá thời gian: báo lỗi, không tự gửi lại |
| UC-04 | Người học | Kết thúc phiên: xóa bản nháp/ảnh tạm; khóa do người dùng quản lý riêng | Không xóa ảnh gốc do người dùng chọn |
| UC-05 | Người học | Đổi hoặc xóa khóa và cấu hình nhà cung cấp | Thay đổi đích hoặc nội dung làm mất xác nhận cũ |

## Yêu cầu chức năng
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

## Yêu cầu phi chức năng và an toàn
| Mã | Tiêu chí |
|---|---|
| SEC-01 | Không gửi mạng trong luồng nhập/OCR; chỉ gửi văn bản được duyệt khi xác nhận. Không gửi ảnh, siêu dữ liệu hoặc bản nháp. Hướng dẫn gửi cố định của ứng dụng không chứa dữ liệu cá nhân; khóa chỉ dùng cho xác thực. |
| SEC-02 | Dùng HTTPS, xác minh TLS bình thường, không cho chuyển hướng tự động; không có dự phòng HTTP hoặc nhà cung cấp khác. |
| SEC-03 | Khóa trong vùng lưu bảo mật của hệ điều hành; không log request body, khóa, token, ảnh hoặc câu hỏi. Loại dữ liệu tạm/bí mật khỏi sao lưu, chuyển thiết bị và gói chẩn đoán. |
| SEC-04 | Không quyền đọc thông báo, SMS, danh bạ, vị trí, cuộc gọi, sức khỏe, trợ năng hoặc thu màn hình toàn hệ thống. Không can thiệp ứng dụng ngoài. |
| SEC-05 | Văn bản đầu vào/đầu ra là dữ liệu không tin cậy; không khai báo công cụ AI, không tải nội dung từ URL trong câu trả lời, không chạy lệnh/plugin hay nhận lệnh từ xa. |
| SEC-06 | Chỉ dùng thành phần đã kiểm nguồn, phiên bản, giấy phép. Không dùng mã/thư viện từ bản Mika trích xuất; rà quyền và mô-đun thực tế của gói phát hành. |
| NFR-01 | Unicode tiếng Việt; nhập chữ vẫn hoạt động khi hủy chọn ảnh hoặc mất mạng. |
| NFR-02 | Hạn mức văn bản, hình ảnh, thời gian chờ và chi phí cấu hình trước khi chạy API thật; không tự tăng ngưỡng. |
| NFR-03 | Không ghi nhận Android/iOS đạt nếu chưa kiểm thử riêng trên từng nền tảng. |

Không hỗ trợ PDF/Word, nền tảng thi, tự nộp, trợ lý hệ thống, nhiều nhà cung cấp cùng lúc, đồng bộ hoặc lịch sử trong MVP.

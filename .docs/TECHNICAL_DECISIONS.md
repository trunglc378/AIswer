# AIswer · Quyết định kỹ thuật

| Mã | Định hướng | Đánh đổi hoặc điều kiện xem lại |
|---|---|---|
| TD-01 | Một Flutter/Dart, Android trước; lớp kết nối Kotlin/Swift khi cần | Không chia hai dự án trừ khi thử nghiệm cho thấy API bản địa không đáp ứng; iOS vẫn cần macOS/Xcode |
| TD-02 | OCR cục bộ, ML Kit và Apple Vision là phương án đề xuất | Chỉ chốt sau đo tiếng Việt và xác nhận offline; OCR không làm đổi nội dung đã duyệt |
| TD-03 | Một adapter AI, đích HTTPS cố định theo nhà cung cấp, không server trung gian | Chọn provider sau khi kiểm chi phí, việc giữ dữ liệu và kiểu xác thực; chưa chọn |
| TD-04 | Không lưu lịch sử MVP, không có agents/tools hoạt động trên thiết bị | Nếu sau này thêm lịch sử, ra yêu cầu riêng về xóa, sao lưu và chuyển máy |
| TD-05 | Không chép mã, thư viện hoặc script Mika | Giữ kiểm chứng nguồn phụ thuộc và giấy phép; đổi kiến trúc qua đặc tả, không tự tăng quyền |

Ranh giới bắt buộc: xem [SRS](Bao%20cao%203/Report3_SRS_VIE.md). Quyết định chọn phiên bản SDK, định danh package/bundle ID và máy iPhone kiểm thử còn mở.

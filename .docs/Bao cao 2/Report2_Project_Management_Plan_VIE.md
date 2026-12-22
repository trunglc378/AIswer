# AIswer 0.2 · Báo cáo 2 — Kế hoạch quản lý dự án

[Phạm vi](../SCOPE_V02.md) · [Kiến trúc](../ARCHITECTURE_V02.md) · [Ma trận truy vết](../TRACEABILITY_V02.md) · [Sơ đồ](../DIAGRAMS_V02.md)

### Trình tự và điều kiện chuyển bước

Theo dõi trạng thái tại [bảng việc](../TASK_BOARD.md). Các mốc dưới đây mô tả điều kiện cần đạt. Chưa ấn định ngày phát hành.

| Mốc | Đầu ra và trách nhiệm | Điều kiện chuyển bước |
|---|---|---|
| V2-01 | Phân tích nghiệp vụ lập ma trận, thiết kế module và sơ đồ | Rà 18 tiêu chí, 42 mã duy nhất, DATA và EXT. Đánh dấu mọi khoảng trống nguồn. |
| P0-01 | Kỹ thuật xác định package ID, SDK, máy thử và dự án Flutter độc lập | Có app mẫu Android và kế hoạch máy Mac, trước khi tích hợp native. Có thể thử HTML độc lập. |
| V2-02 | Kỹ thuật xây M14 cùng M01–M07 bằng dữ liệu giả | Kiểm tra thu hồi khóa, thay model, giới hạn phí và hủy. |
| V2-03 | Kỹ thuật nối M08–M10 qua M14 | Thử lịch trùng, gián đoạn và khôi phục khi chưa biết kết quả. |
| V2-04 | Phụ trách Android rà từng AND trước khi làm M11–M13 | Mỗi dòng có đánh giá chính sách, quyền và phương án khi bị chặn. Chỉ thử kịch bản được phép. |
| V2-05 | Phụ trách tích hợp thử M15–M17 | Kiểm quyền từng công cụ, ngắt MCP, tắt plugin và hủy chia sẻ. |
| V2-05a | Thử bộ kết nối Skydive giả | Ghi BLOCKED cho kết nối thật tới khi xác minh giao thức, tài khoản và quyền. |
| V2-05b | Thử thiết kế M18 độc lập | Chặn tham số sai, kiểm tra dừng phiên, giới hạn đầu ra và vận hành không Root. |
| V2-06 | QA tổng hợp kết quả, chủ dự án quyết định phát hành | Đủ bằng chứng riêng cho từng nền tảng và xử lý các lỗi chặn. |

### Kiểm soát thay đổi

Khi đổi một quyền, đích hoặc loại dữ liệu, cập nhật [quyết định](../TECHNICAL_DECISIONS.md), [rủi ro](../SECURITY_RISK_REGISTER.md), đặc tả module và ca âm liên quan. QA chạy lại ca bị ảnh hưởng trên đúng bản build. Nếu chưa có giới hạn chi phí, thời gian hoặc số bước, chỉ thử mô phỏng. Khi bàn giao, ghi rõ mốc bị chặn, nguyên nhân và bằng chứng còn cần trong [hồ sơ bàn giao](../HANDOVER.md).

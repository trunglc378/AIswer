# AIswer 0.2 · Báo cáo 4 — Thiết kế phần mềm

[Phạm vi](../SCOPE_V02.md) · [Kiến trúc](../ARCHITECTURE_V02.md) · [Ma trận truy vết](../TRACEABILITY_V02.md) · [Sơ đồ](../DIAGRAMS_V02.md)

### Ranh giới thực thi

Flutter/Dart quản lý giao diện và trạng thái. Adapter Kotlin và Swift chỉ cung cấp thao tác nền tảng đã được phép. M14 kiểm tra mọi thao tác, kể cả khi khôi phục. Không yêu cầu backend riêng cho bản thử.

| Đường đi | Hợp đồng và điều kiện dừng |
|---|---|
| M01 → M08 → M14 | ContextSelection giới hạn ngữ cảnh. TaskPlan gồm bước, thời gian và ngân sách. Nếu thiếu thông tin, hỏi lại trước khi chọn công cụ. |
| M14 → M02, M03, M07 | ActionPreview gắn với nội dung, đích, model, KeyRef, phiên bản công cụ và giá. Chỉ M02 tra bí mật lúc gửi qua HTTPS có xác minh TLS. Đổi khóa hoặc model dự phòng tạo bản duyệt mới. Không tự chuyển hướng hoặc đổi khóa để vượt hạn mức. |
| M14 → M04, M05, M06 | MemoryItem cần đồng ý. Document quản lý phiên bản và vòng đời. Chunk và Citation phục vụ tìm kiếm và dẫn nguồn. PromptVersion và SkillManifest không cấp quyền thực thi. |
| M09, M10 → M08 → M14 | Gắn WorkflowVersion và OperationId vào Checkpoint. Mỗi lần phát lại kiểm lại quyền, dữ liệu và phiên bản. |
| M14 → M15, M16, M17 | Kiểm plugin đóng gói, schema MCP và đích chia sẻ riêng. Không thực thi chỉ dẫn chứa trong kết quả. Skydive chỉ dùng mock. |
| Người học → M14 → M11–M13 | Chỉ kịch bản Android cố định do người học chọn. Không cho AI tự lập và chạy thao tác qua AccessibilityService. MediaProjection giới hạn từng phiên. |
| Người học tại máy → M14 → M18 | Terminal quản lý phiên. Shell nhận CommandSpec có kiểu trong phạm vi app Android, giới hạn thư mục, thời gian và đầu ra. Cấm Agent, plugin, MCP, Skydive và lịch truy cập. iOS chỉ chẩn đoán trong app. |

### Gửi và phục hồi

1. Tạo mã thao tác và bản xem trước. Ngay trước khi gửi, kiểm lại quyền và tiêu thụ phê duyệt đúng một lần. Chặn bấm lặp. Hủy trước thời điểm này tạo 0 yêu cầu.
2. Nếu mất mạng sau khi bắt đầu gửi, giữ trạng thái chưa rõ. Khi mở lại, bỏ duyệt cũ, đối chiếu mã tác vụ qua M14 nếu được phép hoặc bàn giao. Không phát lại yêu cầu chưa rõ kết quả.
3. Đối chiếu mã phiên và mã thao tác trước khi nhận kết quả. Loại kết quả muộn của phiên đã hủy. Dừng bước tiếp theo và giải phóng tài nguyên phiên. Không cam kết thu hồi dữ liệu đã gửi.

### Lưu trữ

Xóa bản tạm khi kết thúc phiên. Giữ riêng tài liệu nhập kho, sở thích, lịch và quy trình theo lựa chọn đến khi xóa. Mã hóa dữ liệu riêng, loại bí mật khỏi sao lưu. Checkpoint chỉ giữ mã, phiên bản, bước và trạng thái cần phục hồi. Nhật ký chỉ chứa mã lỗi và thông tin kỹ thuật tối thiểu.

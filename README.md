**Ưu tiên triển khai** · [Giải bài tập](.docs/EXERCISES.md) tự động trên ứng dụng Android (Ứng dụng A): Người dùng mở Ứng dụng A, đăng nhập và mở bài tập → AIswer tự động đọc/chụp đề, OCR cục bộ (ML Kit), giải bằng AI thật (Gemini/OpenAI) và tự động điền kết quả vào Ứng dụng A → Người dùng tự kiểm tra và tự quyết định nộp bài. (Đã bỏ chức năng điền nháp qua Draft API).

# AIswer — Trợ lý AI học tập và tác vụ

Ứng dụng Flutter/Dart hỗ trợ Android (kèm Bảng nổi chạy nền & Dịch vụ Trợ năng tự động điền) và iOS.

Bắt đầu tại [mục lục](.docs/INDEX.md), [18 tiêu chí và 42 yêu cầu](.docs/SCOPE_V02.md), [18 module](.docs/ARCHITECTURE_V02.md) và [Master Prompt tài liệu cũ](.docs/MASTER_PROMPT.md).

Luồng thử đầu tiên giữ OCR cục bộ, duyệt văn bản và API giả. Đích mở rộng gồm AI Agent, đa phương tiện, tự động hóa, tích hợp Android, plugin, MCP và chia sẻ có kiểm soát. Phát triển độc lập, không chạy hoặc sao chép Mika, không đưa khóa thật hay dữ liệu riêng vào Git.

## Xem thử

Mở [index.html](.docs/prototype-v02/index.html) từ bản sao cục bộ. [Kết quả và cách chạy Playwright](.docs/prototype-v02/EVIDENCE.md) chỉ áp dụng cho prototype. Android được ưu tiên triển khai. iOS cần kiểm chứng riêng.

Tra [ma trận yêu cầu](.docs/TRACEABILITY_V02.md) và [sơ đồ](.docs/DIAGRAMS_V02.md) để tìm module, luồng xử lý và ca kiểm thử.

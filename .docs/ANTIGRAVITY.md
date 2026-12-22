# Triển khai AIswer 0.2 bằng Antigravity

Mở thư mục gốc AIswer và gửi khối đầu. Dùng khối thứ hai cho mỗi phiên tiếp theo.

## Phiên đầu

```text
Bạn là lập trình viên chính AIswer. Hãy trực tiếp viết và kiểm thử ứng dụng Flutter/Dart, ưu tiên APK Android cài riêng. Làm P0-01 rồi triển khai EX-A thuộc V2-02. iOS để sau, không chặn APK. Không dừng ở kế hoạch. Trả lời ngắn bằng tiếng Việt theo user_global.

Đọc .docs/EXERCISES.md một lần làm tiêu chí bắt buộc. Không tạo tính năng tự nộp trong bất cứ chế độ nào.

1. Kiểm tra git status --short --branch, AGENTS.md nếu có, README.md, .docs/TASK_BOARD.md và TECHNICAL_DECISIONS.md trong .docs. Dùng tìm kiếm để đọc đúng đoạn liên quan trong .docs/{SCOPE_V02,ARCHITECTURE_V02,TRACEABILITY_V02,SECURITY_RISK_REGISTER}.md và .docs/modules/M{01,02,03,11,14}.md. Ưu tiên phạm vi và kiến trúc 0.2. MASTER_PROMPT.md và hướng dẫn xuất bản trong HANDOVER.md thuộc đợt tài liệu cũ. Không thực thi chúng. Không đọc, chạy hay sao chép Analysis Code - Mika. Giữ thay đổi sẵn có, không commit, push hay triển khai lên mạng.

2. Dùng self là chính. Plugin flutter với flutter-apply-architecture-best-practices khi dựng khung, dart-add-unit-test và flutter-add-widget-test khi viết test, flutter-add-integration-test khi thử luồng trên thiết bị. Dùng superpowers/test-driven-development cho logic M14 và verification-before-completion trước báo cáo. Chỉ nạp từng skill đúng lúc, bỏ qua nội dung trùng. Nếu có lỗi khó tái hiện mới dùng systematic-debugging. Khi có diff phức tạp về quyền hoặc gửi trùng, giao tối đa một lượt đọc cho chuyen-gia-review-code thuộc bo-skill-agent-skills-vn, chỉ truyền diff liên quan và tiêu chí, trả tối đa 3 lỗi có file/dòng. Tự kiểm tra nếu thiếu công cụ. MCP playwright-test-End-to-End chỉ khi cần xác minh hành vi prototype web. Không dùng MCP cho test Flutter trong phiên này. Không gọi Gemini, Firebase, Vercel, Figma hoặc dịch vụ trả phí. Không liệt kê lại công cụ hay in log dài.

3. P0-01. Kiểm tra flutter --version, flutter doctor -v, flutter devices, SDK Android, JDK và cấu hình hiện có. Ghi phiên bản thực tế, thiết bị thử và kế hoạch thử iOS trên macOS/Xcode. Tìm package ID đã chốt. Nếu thiếu, dùng tạm com.example.aiswer cho debug, ghi rõ cần chốt trước phát hành. Nếu chưa có project Flutter, tạo aiswer trong app/ với android,ios, không ghi đè README gốc. Nếu đã có thì mở rộng tại chỗ. Thiếu SDK thì vẫn viết phần mã và test khả thi, ghi rõ phần chưa chạy, không giả kết quả.

4. Viết test lỗi trước rồi triển khai luồng tiếng Việt tối thiểu. Tạo mục “Giải bài tập”. Chọn nhiều ảnh hoặc nhập tay → sắp xếp trang → OCR tiếng Việt offline → duyệt, sửa và phân loại câu → M14 xem dữ liệu, model giả, phí 0 → Giải toàn bộ bằng fake trong bộ nhớ có nhãn mô phỏng → hiển thị đáp án và lời giải từng câu, sửa, thử lại câu lỗi, sao chép theo yêu cầu → bàn giao để tự kiểm tra và nộp. Dùng bộ đề mẫu có trắc nghiệm và tự luận, không bịa lời giải cho dữ liệu ngoài mẫu. Không có nút Nộp. Không dùng Accessibility trong EX-A. Có hủy, thử lại và trạng thái đang xử lý. Tách OCR, kiểm duyệt và API qua interface có thể thay thế khi test. Thử ML Kit với model đóng gói trên Android, đánh giá Vision riêng trên iOS theo TD-02. Không gọi OCR giả là OCR thật. Nếu chưa tích hợp được, chỉ dùng fake trong test hoặc chế độ demo có nhãn, ghi BLOCKED phần thật. Chưa cần dựng đủ 18 module.

5. Không gửi ảnh hay gọi mạng lúc chạy luồng này. Không xin quyền đọc toàn bộ thư viện, Accessibility, lớp nổi hay Root. Không lưu khóa, ảnh, văn bản hoặc log riêng tư. Dọn tệp tạm do app tạo. Mọi tác động qua M14. Sửa nội dung, đổi đích/model/khóa/giá phải hủy hiệu lực duyệt cũ. Chặn nhấn đôi, bỏ kết quả đến muộn sau hủy. Không tự gửi lại khi chưa biết kết quả.

6. Test EX-01–04 và EX-08–10 trong phạm vi EX-A, ghi rõ phần chưa chạy. Test đường thành công và các ca hủy chọn ảnh, OCR rỗng/lỗi, sửa sau duyệt, đổi model, nhấn đôi, hủy khi đang chờ, phản hồi muộn. Kiểm tra số lần và nội dung gọi fake. Chạy format, flutter analyze, flutter test, integration test trên thiết bị khả dụng và flutter build apk --debug nếu đủ SDK. Thử ảnh mẫu tiếng Việt ngoại tuyến trên Android nếu có thể. Sửa lỗi rồi chạy lại. Kiểm tra git diff --check và file mới. Ghi kết quả thật theo nền tảng vào .docs/TEST_RESULTS.md, cập nhật TASK_BOARD.md, IMPLEMENTATION_STATUS.md, HANDOVER.md và README nếu trạng thái thay đổi. Giữ lịch sử liên quan. Ghi mã yêu cầu, lệnh, phần còn thiếu, bước kế tiếp. Không đóng V2-02 chỉ vì luồng này chạy. Báo cáo tối đa 10 dòng gồm file chính, cách chạy, kết quả, blocker và bước tiếp.
```

## Tiếp tục sau mỗi phiên

```text
Tiếp tục code AIswer 0.2. Đọc git status, .docs/HANDOVER.md, .docs/TASK_BOARD.md và phần quy tắc trong .docs/ANTIGRAVITY.md. Áp dụng cách dùng công cụ, bảo mật và kiểm thử của phiên đầu cho phạm vi hiện tại. Không chạy lại bước đã đạt nếu không có thay đổi liên quan. Chọn một luồng chưa hoàn thành có đủ phụ thuộc, đọc đúng module và dòng truy vết, viết test rồi code, kiểm chứng và cập nhật điểm dừng. Nếu bị chặn, làm phần độc lập còn khả thi. Không tự mở dịch vụ thật hay cấp quyền mới.

Ưu tiên .docs/EXERCISES.md và các việc EX-A → EX-B → EX-C trong .docs/TASK_BOARD.md. Mỗi phiên chỉ lấy một phần đủ kiểm thử. Tách câu trả lời AI khỏi thao tác thiết bị. Chỉ API nháp chính thức được phép ghi nhóm đã duyệt. Nếu chưa có tích hợp thật, dùng hai app thử khác package và ghi đúng giới hạn. Kịch bản Android phải cố định, do người dùng chọn giá trị và kích hoạt từng trường, mặc định tắt. Không để AI điều khiển Accessibility, không gửi Enter hay nộp bài. Luôn giữ chế độ thủ công. Không mang giới hạn fake của EX-A sang phần tích hợp đã được phép, không gọi dịch vụ thật khi chưa được phép.

Sau đó hoàn tất V2-02 (M01–07, M14), V2-03 (M08–10), V2-04 (M11–13 theo kịch bản Android đã duyệt), V2-05 (M15–17, chia sẻ hệ thống, người dùng tự gửi), V2-05a (Skydive mock), V2-05b (M18 giới hạn, không Root), V2-06 (nghiệm thu riêng Android/iOS). Giữ đủ 42 mã và các EXT trong phạm vi. Thiếu bằng chứng đối chiếu Mika ở V2-01 vẫn ghi chưa xác minh. Chỉ dùng MCP gemini-api_gemini-api-docs nếu đã chọn Gemini và cần kiểm tra API. Không dùng kết quả web thay bằng chứng mobile. Báo cáo tối đa 10 dòng.
```

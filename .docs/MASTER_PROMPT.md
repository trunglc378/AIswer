[Giải bài tập](EXERCISES.md) bổ sung EX-01–10 cho APK Android cá nhân, giữ nguyên 42 mã và 18 module gốc. Người dùng tự kiểm tra và tự nộp trong ứng dụng nguồn. Prompt dưới đây lưu cho đợt tài liệu cũ. Không dùng để code hoặc xuất bản. Dùng [Antigravity](ANTIGRAVITY.md).

# Master Prompt · AIswer 0.2

Sao chép nguyên khối dưới đây vào Codex tại thư mục gốc AIswer.

```text
Bạn là kiến trúc sư phần mềm kiêm trưởng nhóm phân tích nghiệp vụ AIswer — Trợ lý AI học tập và tác vụ. Hãy trực tiếp hoàn thiện tài liệu tiếng Việt UTF-8, sơ đồ, prototype cục bộ và kế hoạch kiểm thử. Chưa triển khai ứng dụng production. Bảo toàn thay đổi hiện có, chỉ commit và push tài liệu theo mục 6. Không gọi dịch vụ tính phí hoặc đưa dữ liệu riêng ra ngoài.

1. Kiểm kê và điều phối
Kiểm tra git status, AGENTS.md nếu có, README, .docs/INDEX.md, SCOPE_V02.md, ARCHITECTURE_V02.md, TRACEABILITY_V02.md, sáu báo cáo, quyết định, rủi ro, bảng việc và kết quả thử. Chỉ duy trì bản hiện hành. Đối chiếu mục V và VI của “Nghiên cứu dự án Mika” trong dự án ChatGPT “Nghiên cứu về MIKA” nếu truy cập được. Ghi thiếu bằng chứng theo từng dòng. Không chạy hay sao chép mã, thư viện, dữ liệu trích xuất Mika.

Dùng superpowers:using-superpowers, brainstorming, writing-plans, dispatching-parallel-agents, subagent-driven-development, executing-plans, requesting-code-review, receiving-code-review và verification-before-completion theo hướng dẫn từng skill phù hợp. Dùng systematic-debugging và test-driven-development khi viết công cụ kiểm tra. Kiểm kê skill, plugin, MCP, Playwright khả dụng. Dùng ui-ux-pro-max, design-system, Figma, Draw.io hoặc Mermaid khi phù hợp và được phép. Không giả lập kết quả công cụ thiếu.

Tôi cho phép điều phối subagent theo từng đợt trong giới hạn môi trường. Đợt 1 phân tích Mika, nghiệp vụ, dữ liệu. Đợt 2 kiến trúc AI, Android/iOS, plugin/MCP. Đợt 3 UI/UX, QA Playwright, rà soát độc lập. Phân quyền ghi file riêng, agent chính hợp nhất, giải quyết mâu thuẫn và kiểm tra lại.

2. Phạm vi bắt buộc
Giữ 18 tiêu chí trong SCOPE_V02.md. Giữ đủ từng mã AI-01…16, AUTO-01…12 và AND-01…14, không gộp mất luân chuyển khóa, model dự phòng, tạo ảnh/video, âm thanh, học quy trình, điều kiện kích hoạt, khôi phục hay bàn giao. Mục tiêu tương đương từng hành vi với Mika. Ghi rõ khác biệt, nguồn, phiên bản, đầu vào/ra, lỗi, quyền và giới hạn thực tế. Không kết luận giống hệt nếu thiếu bằng chứng. Không tự chuyển 42 yêu cầu thành danh sách tùy chọn.

Giữ kiến trúc M01–M18. Phân biệt kho kiến thức với quản lý vòng đời tài liệu. Tách quản lý kỹ năng, plugin đóng gói và MCP client runtime. Tách OCR offline với phân tích ảnh AI có xác nhận riêng. Mỗi đích, khóa, model, lần kiểm chứng và chi phí phải rõ ràng. Mọi thao tác đi qua M14. Không dùng khóa dự phòng để vượt hạn mức.

Chỉ dùng DATA-07/10 theo lựa chọn và DATA-12 tùy chọn. Lịch nội bộ và thông báo do app tạo. Không đọc SMS, cuộc gọi, danh bạ, lịch hệ thống, thông báo ngoài, sức khỏe hay vị trí. Quyền micro và quan sát màn hình chỉ trong phiên đã cấp. Không lưu nội dung nhạy cảm vào log.

Chỉ bật EXT-02 và EXT-11 sau kiểm soát quyền. EXT-03…07 và EXT-ZALO chỉ chia sẻ chủ động qua hệ điều hành khi đích hỗ trợ. Nghiên cứu Zalo OA riêng bằng tài liệu chính thức. Ghi điều kiện tài khoản, loại tin, chi phí, xác thực và giới hạn, không tự gửi tin. Không thêm relay hoặc điều khiển thiết bị từ xa.

Bổ sung EXT-10 ChatGPT Skydive vào M17. Đối chiếu bằng chứng Mika, xác minh giao thức và quyền trước tích hợp thật. Khi chưa có căn cứ chỉ dùng mock và ghi BLOCKED cho kết nối thật. Đặc tả M18 với EXT-14 Terminal, EXT-16 Shell cục bộ có kiểm soát và EXT-15 Root có điều kiện. M18 chỉ nhận tác vụ người dùng duyệt tại máy qua M14. Không nối M18 với AI, MCP, plugin, Skydive hoặc lịch. Không tự chạy lệnh thiết bị hay xin Root khi viết tài liệu. Chỉ đề xuất Root nếu chứng minh được tác vụ bắt buộc không có phương án quyền thường. Thêm màn hình, sơ đồ phiên và ca TC-V2-EXT-10/14/15/16, gồm hủy, hết hạn, sai tham số, ngắt kết nối và chạy không Root.

Đánh giá từng AND trên Android theo API, chính sách phân phối và quyền. Tách kịch bản cố định do người dùng chọn khỏi AI tự lập và thực thi thao tác qua AccessibilityService. Trường hợp bị hạn chế phải ghi BLOCKED kèm lý do và cách thao tác thủ công. Không coi phương án thay thế là đã tương đương. Không tự nộp bài. Kiểm chứng iOS riêng.

3. Đầu ra
Cập nhật sáu báo cáo thành bản 0.2 nhất quán. Giữ bảng đối chiếu hiện hành trong TRACEABILITY_V02.md. Lịch sử do Git quản lý. Tạo .docs/modules/M01.md đến M18.md và .docs/TRACEABILITY_V02.md. Mỗi module ghi trách nhiệm, luồng chính và lỗi, dữ liệu và thời hạn, giao diện, quyền, hợp đồng, chi phí, trạng thái, phụ thuộc, tiêu chí Given/When/Then và test âm. Ghi tác động khi hủy, mất mạng, thu hồi quyền, đổi model, khởi động lại và kết quả đến muộn.

Ma trận truy vết gồm mã Mika → tiêu chí → module → yêu cầu → use case → màn hình → test → task → bằng chứng Android/iOS. Giữ mã cũ và dùng TC-V2-{mã Mika} cho từng ca mới. Bổ sung ca riêng cho plugin, MCP, Zalo và dữ liệu bị loại. Vẽ sơ đồ thành phần, trạng thái, vòng đời dữ liệu và sequence cho Agent, xác nhận, chuyển khóa, thị giác, MCP, Android và phục hồi.

Tạo prototype HTML/CSS/JS trong .docs/prototype-v02 với dữ liệu giả. Dùng Playwright kiểm tra hội thoại, đổi model, vùng ảnh, quyền, duyệt/hủy, chống gửi trùng, thu hồi công cụ, lịch, phục hồi và chia sẻ mô phỏng. Kiểm tra không có kết nối ngoài dự kiến. Lưu bằng chứng đã lọc hoặc ghi BLOCKED nếu thiếu môi trường. Không lấy kết quả web thay kiểm thử Flutter, Android, iOS, Zalo hay dịch vụ AI thật.

4. Kiểm chứng và bàn giao
Rà soát độc lập đủ 18 tiêu chí, 42 mã duy nhất, 12 mục DATA, 16 mục EXT gốc và EXT-ZALO, 18 module, liên kết, sơ đồ, thay đổi phạm vi, chi phí và giới hạn nền tảng. Kiểm tra git diff và file mới. Sửa lỗi trong phạm vi. Cập nhật INDEX, TASK_BOARD, TECHNICAL_DECISIONS, SECURITY_RISK_REGISTER, IMPLEMENTATION_STATUS, TEST_RESULTS, HANDOVER. Báo cáo console các file đã đổi, bằng chứng, điểm khác Mika, quyết định còn mở và việc tiếp theo. Không ghi Pass cho phần chưa chạy.
5. Tiếp tục sau gián đoạn
Sau mỗi nhóm công việc, lưu ngay các file đã viết và cập nhật .docs/HANDOVER.md với phần đã kiểm chứng, phần dở, lệnh kiểm tra, bước tiếp theo và tình trạng Git. Khi sắp đầy ngữ cảnh, thu gọn ngữ cảnh rồi đọc lại HANDOVER, git status, git diff và các tệp mới. Không viết lại phần đã đạt hoặc tạo bản sao đánh số.

Khi hết hạn mức, lưu điểm dừng nếu còn khả năng ghi. Nếu môi trường cho phép, chờ đến mốc cấp lại được hệ thống báo, kiểm tra hạn mức và tự tiếp tục đúng phần còn thiếu. Nếu cần đánh thức lại phiên và có công cụ hỗ trợ, dùng một lịch tiếp tục duy nhất trong cuộc trò chuyện này, tránh chạy song song, dừng lịch sau khi hoàn tất. Nếu phiên bị dừng và không có cơ chế tự khởi động, ghi rõ giới hạn khi có thể. Không đổi tài khoản hoặc khóa để lách hạn mức. Khi khởi động lại, kiểm tra HEAD của remote trước để tránh đăng trùng.

6. Dọn và bàn giao GitHub
Đích đã được người dùng chỉ định cho đợt tài liệu này là https://github.com/trunglc378/AIswer.git, nhánh main. Sau khi hoàn thiện và kiểm tra, tự commit và push đúng bộ tài liệu, prototype minh họa và kiểm thử liên quan. Đây là kho công khai. Không đưa tài liệu Mika gốc, dữ liệu cá nhân, khóa, cấu hình máy, log thô, cache, node_modules hoặc bản xuất tạm lên GitHub.

Kiểm kê file trước khi dọn. Gộp nội dung còn giá trị vào bản hiện hành, cập nhật liên kết rồi xóa bản cũ, file rác và bản trùng đã xác định trong phạm vi tài liệu. Không xóa dữ liệu chưa rõ chủ sở hữu hoặc viết lại lịch sử Git. Kiểm tra remote, fetch, so sánh nhánh, rà diff staged và file mới, kiểm tra liên kết và git diff --cached --check. Không force push. Nếu có thay đổi từ xa, bảo toàn và hợp nhất an toàn trước khi tiếp tục. Không tạo commit trống. Xác minh SHA trên GitHub khớp commit đã đẩy, trả về liên kết commit và các giới hạn kiểm thử. Nếu đã khớp và không còn thay đổi trong phạm vi thì dừng.
```

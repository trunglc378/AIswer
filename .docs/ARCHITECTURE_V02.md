[Giải bài tập](EXERCISES.md) bổ sung EX-01–10 cho APK Android cá nhân, giữ nguyên 42 mã và 18 module gốc. Người dùng tự kiểm tra và tự nộp trong ứng dụng nguồn. Tách lời giải AI khỏi thao tác Android. M14 chỉ duyệt bản nháp.

# AIswer 0.2 · Kiến trúc và module

[Phạm vi và ca nghiệm thu](SCOPE_V02.md) · [Master Prompt](MASTER_PROMPT.md)

Một ứng dụng Flutter/Dart có các module độc lập. Kotlin phụ trách tích hợp Android. Swift phụ trách các tính năng iOS được hỗ trợ. Không yêu cầu backend riêng trong bản thử. MCP từ xa là đích mạng riêng phải được duyệt. Mọi module dưới đây đang ở mức thiết kế.

```mermaid
flowchart TD
 UI["Flutter • Chat, học tập, tác vụ, quyền"] --> Session["M01 Hội thoại"]
 Session --> Agent["M08 Agent và kế hoạch"]
 Workflow["M09 Quy trình"] --> Agent
 Schedule["M10 Lịch và phục hồi"] --> Agent
 Agent --> Gate["M14 Kiểm soát quyền, xác nhận và chi phí"]
 Gate --> AI["M02 Provider và khóa • M03 Đa phương tiện • M07 Kiểm chứng"]
 Gate --> Context["M04 Bộ nhớ • M05 Kho kiến thức • M06 Prompt và kỹ năng"]
 Gate --> Tools["M15 Plugin • M16 MCP • M17 Kết nối"]
 UI --> LocalCheck["M14 Xác nhận cục bộ"]
 LocalCheck --> Terminal["M18 Terminal và Shell"]
 Terminal --> UI
 UI --> Script["Kịch bản Android cố định do người dùng chọn"]
 Script --> Policy["M14 Kiểm tra riêng cho Android"]
 Policy --> Native["M11 Quan sát • M12 Hành động • M13 Bảng nổi"]
 Native --> UI
 AI --> Session
 Context --> Session
 Tools --> Session
```

## Trách nhiệm và dữ liệu

| Module | Trách nhiệm | Hợp đồng chính |
|---|---|---|
| M01 | Hội thoại và ngữ cảnh từng lượt | Conversation, Turn, ContextSelection |
| M02 | Hồ sơ, model, khóa, luân chuyển và dự phòng | ProviderProfile, ModelPolicy, KeyRef |
| M03 | Thị giác, tạo ảnh/video, âm thanh, STT/TTS | MediaSelection, GenerationJob, Transcript |
| M04 | Sở thích và bộ nhớ được duyệt | MemoryItem, ConsentRecord |
| M05 | Tài liệu, phiên bản, tìm kiếm và dẫn nguồn | Document, Chunk, Citation |
| M06 | Kỹ năng và mẫu hướng dẫn | SkillManifest, PromptVersion |
| M07 | Đối chiếu lời giải và phát hiện mâu thuẫn | VerificationReport |
| M08 | Phân rã mục tiêu, chọn công cụ và điều phối | TaskPlan, Step, ToolResult |
| M09 | Ghi nhận, học và phát lại quy trình | WorkflowVersion, Demonstration |
| M10 | Lịch, điều kiện, phục hồi, loại trùng | Trigger, Checkpoint, OperationId |
| M11 | Cấu trúc UI, chụp, OCR, chờ và nhận diện trường | ScreenScope, FieldMatch |
| M12 | Cử chỉ, nhập liệu, chuyển ứng dụng và liên kết | FixedAction, TargetConstraint |
| M13 | Bảng nổi, trạng thái phiên và dừng khẩn | OverlayState |
| M14 | Quyền, ngân sách, xác nhận, hủy và bàn giao | ActionPreview, Approval, Budget |
| M15 | Plugin đóng gói đã rà soát, phiên bản và thu hồi | PluginManifest, CapabilityGrant |
| M16 | MCP client runtime, danh mục công cụ và ngắt kết nối | ServerProfile, ToolSchema, Invocation |
| M17 | Chia sẻ, Zalo và ChatGPT Skydive | SharePreview, ShareOutcome, ConnectorState |
| M18 | Terminal, Shell cục bộ và đánh giá nhu cầu Root | TerminalSession, CommandSpec, ExecutionResult |

## Luồng thực thi

1. M01 chọn các lượt, tài liệu và vùng ảnh được phép. M08 nhận mục tiêu, lập kế hoạch có giới hạn bước, thời gian và ngân sách. Thiếu giới hạn thì chỉ chạy mock.
2. M14 kiểm tra từng bước với giao của quyền ứng dụng, quyền phiên, công cụ, đích và dữ liệu. Cho phép chuỗi xử lý nội bộ đã duyệt. Trước từng lần gửi dữ liệu ra ngoài, thao tác thay đổi dữ liệu hoặc phát sinh phí, hiển thị nội dung, đích, model, phiên bản công cụ và chi phí. Thay đổi bất kỳ trường nào hủy phê duyệt. Hủy trước gửi tạo 0 yêu cầu. Một phê duyệt chỉ dùng một lần cho một thao tác. Không tự thử lại.
3. M02 chỉ tra khóa theo KeyRef tại thời điểm gửi. Không cho model, MCP, plugin hoặc checkpoint đọc bí mật. HTTPS xác minh TLS, không chuyển hướng tự động. M03 tách OCR ngoại tuyến khỏi phân tích thị giác trực tuyến. Tắt truyền ảnh mặc định. M07 yêu cầu duyệt mới khi cần gọi AI lần nữa.
4. M15 dùng thành phần đã đóng gói, xác định quyền và phiên bản. M16 chỉ kết nối đích đã chọn, kiểm schema, giới hạn dữ liệu và thời gian. Thay đổi schema phải duyệt lại. Không tự bật máy chủ theo phản hồi AI. Cả hai dùng cùng M14, không có đường tới thao tác Android đặc quyền. Kết quả là dữ liệu không tin cậy.
5. M10 lưu mã thao tác, phiên bản quy trình, bước và trạng thái tối thiểu. Khi khởi động lại, bỏ phê duyệt cũ. Với thao tác chưa biết kết quả, đối chiếu trạng thái hoặc bàn giao. Lịch chỉ tự chạy bước nội bộ đã cho phép. Bước cần duyệt chuyển sang chờ. Nút dừng ngăn bước tiếp theo, không hứa thu hồi yêu cầu đã gửi.

```mermaid
stateDiagram-v2
 [*] --> Draft
 Draft --> Planned
 Planned --> Check
 Check --> Blocked : denied
 Check --> Waiting : approval needed
 Check --> Running : allowed local step
 Waiting --> Running : approved
 Waiting --> Planned : changed
 Waiting --> Cancelled : refused
 Running --> Check : next step
 Running --> Paused : handover or interruption
 Paused --> Check : resume after reconciliation
 Running --> Done : completed
 Running --> Failed : error or limit
 Running --> Cancelled : stop
```

## Kết nối Skydive và phiên cục bộ

**M17 · EXT-10.** Báo cáo Mika chỉ ra APP/skydive/ và CORE/cap/phone/skydive/SkydiveCapability.kt. Chưa xác minh được giao thức, tài khoản, quyền hoặc API công khai. Không mặc định đây là OpenAI API hay MCP. Dùng adapter giả với các trạng thái chưa hỗ trợ, sẵn sàng, chờ xác nhận, đang xử lý, đã ngắt và lỗi. Khi ngắt, bỏ kết quả muộn và thu hồi quyền phiên. Chỉ mở thử nghiệm thật sau khi kiểm chứng tài liệu tích hợp được phép.

**M18 · EXT-14/16.** Terminal quản lý giao diện và vòng đời phiên. Shell thực thi tác vụ cục bộ do người dùng chọn như xem phiên bản ứng dụng, thống kê dung lượng cache và kiểm tra tệp mẫu. M14 duyệt tên tác vụ và tham số có kiểu trước khi chạy. Không ghép chuỗi lệnh tự do từ nội dung AI, clipboard hoặc tài liệu. Không cho MCP, plugin, Skydive, lịch hay agent gọi M18. Không truyền khóa, dữ liệu riêng hoặc đầu ra sang dịch vụ ngoài. Tách stdout, stderr và mã thoát, giới hạn đầu ra, dừng khi hết hạn, hủy hoặc đóng phiên. Không lưu lịch sử mặc định. Android thử trong quyền ứng dụng. iOS chỉ cung cấp chẩn đoán trong app.

**EXT-15.** Hiện chưa có tác vụ bắt buộc cần Root. Không yêu cầu quyền này khi khởi động hoặc tự thử quyền. Chỉ xem xét lại qua quyết định kỹ thuật riêng nếu có ca sử dụng cụ thể, bằng chứng API thường không đáp ứng, phạm vi thiết bị, đánh giá rủi ro và phương án không Root.

## Giới hạn nền tảng và khác biệt với Mika

- Android có 14 yêu cầu AND. Tách việc AI đề xuất lời giải khỏi kịch bản thao tác có mục tiêu hẹp, cố định và do người dùng chọn. Không nối AgentLoop với AccessibilityService để AI tự khởi tạo, lập kế hoạch và thực thi. [Google Play](https://support.google.com/googleplay/android-developer/answer/10964491?hl=en) hạn chế cách dùng đó. Phải đánh giá từng kịch bản, công bố, đồng ý và khai báo cần thiết trước phát hành. Nếu không phù hợp thì chặn kịch bản, ghi rõ khoảng cách với Mika. Không tự nhận là công cụ trợ năng.
- Khi dùng [MediaProjection](https://developer.android.com/media/grow/media-projection), xin đồng ý cho từng phiên. Hết phiên thì dừng đọc. Không vượt màn hình được bảo vệ, ghi bí mật, tự nộp bài hoặc điều khiển nền. Kiểm thử với app mẫu được phép, quyền bị rút, đổi cửa sổ và trường nhạy cảm.
- iOS dùng giao diện trong app, bộ chọn, bảng chia sẻ và thao tác thủ công. Chưa cam kết tương đương 14 khả năng Android. Kiểm tra từng tính năng trên iPhone riêng.
- Zalo dùng M17 trước. OA chỉ mở sau quyết định riêng. Không coi việc cài ứng dụng là bằng chứng hỗ trợ mọi kiểu chia sẻ.

## Ràng buộc thiết kế

| Mã liên quan | Áp dụng trong 0.2 |
|---|---|
| TD-07, FR-03/04/07, SEC-02 | Nhiều hồ sơ và khóa, một đích mỗi thao tác. Giữ xác nhận, TLS và chống gửi trùng. |
| FR-02, SEC-01 | Giữ OCR offline. Chế độ thị giác riêng cho phép ảnh đã duyệt. Không gửi bản nháp hoặc metadata. |
| TD-08, FR-08, SEC-03 | Phiên mặc định không lưu. Chỉ lưu dữ liệu đã chọn, mã hóa dữ liệu riêng và loại bí mật khỏi sao lưu. |
| SEC-04 | Chỉ xét ngoại lệ Android theo phạm vi M11–13. Mặc định tắt. Cấm quyền cá nhân ngoài bảng DATA. |
| SEC-05 | Cho phép M15–16 có M14 kiểm soát. Không thực thi lệnh từ nội dung, tự cài plugin hay nhận lệnh điều khiển thiết bị từ xa. |
| TD-01/02/05, SEC-06, NFR-01…03 | Giữ phát triển độc lập, kiểm chứng nguồn phụ thuộc, Unicode, hạn mức và bằng chứng từng nền tảng. |

[Giải bài tập](EXERCISES.md) bổ sung EX-01–10 cho APK Android cá nhân, giữ nguyên 42 mã và 18 module gốc. Người dùng tự kiểm tra và tự nộp trong ứng dụng nguồn. Phạm vi EX ưu tiên khi xử lý bài tập.

# AIswer 0.2 · Phạm vi trợ lý AI học tập và tác vụ

Giữ tên AIswer để duy trì nhận diện và đường dẫn dự án. Tên mô tả mới là **AIswer — Trợ lý AI học tập và tác vụ**. Đây là yêu cầu đích, chưa có bản build. Khi xung đột, tài liệu này và [kiến trúc 0.2](ARCHITECTURE_V02.md) được ưu tiên.

## 18 tiêu chí sản phẩm

| Tiêu chí | Mika theo báo cáo | Đích 0.2 |
|---|---|---|
| AI Agent | AgentLoop | M08 lập kế hoạch, chọn công cụ, quan sát và dừng |
| Chat nhiều lượt | AI-01 | M01 chọn ngữ cảnh từng lượt |
| Nhiều nhà cung cấp AI | AI-02 | M02 nhiều hồ sơ, chọn đích mỗi lần gọi |
| Quản lý nhiều API key | AI-03/04 | M02 nhiều khóa, luân chuyển và thu hồi |
| Phân tích hình ảnh bằng AI | AI-06 | M03 thị giác cục bộ hoặc gửi ảnh đã duyệt riêng |
| Nhận dạng giọng nói | AI-10 | M03 thu, chép, sửa |
| Đọc văn bản | AI-11 | M03 đọc và điều khiển phát |
| Bộ nhớ người dùng | AI-12 | M04 ghi nhớ tùy chọn |
| Kho kiến thức | AI-13 | M05 lưu tài liệu, tìm theo nội dung và dẫn nguồn |
| Quản lý kiến thức | AI-13 | M05 nhập, phân loại, sửa, cập nhật chỉ mục và xóa |
| Prompt management | AI-15 | M06 mẫu có biến và phiên bản |
| Kiểm tra lại câu trả lời | AI-16 | M07 đối chiếu lập luận và chỉ ra bất đồng |
| Tự động hóa nhiều bước | AUTO-01…06 | M08–09 kế hoạch, dạy và phát lại |
| Plugin | EXT-11 | M15 plugin đã duyệt, có thể vô hiệu hóa |
| MCP runtime | EXT-02 | M16 kết nối máy chủ được chọn, cấp quyền theo công cụ |
| Khôi phục nhiệm vụ | AUTO-09 | M10 lưu điểm dừng và chống gửi trùng |
| Lập lịch | AUTO-07/08 | M10 lịch và điều kiện kích hoạt |
| Xác nhận hành động | AUTO-10…12 | M14 duyệt tác động, chặn và bàn giao |

## 42 chức năng bắt buộc đối chiếu với Mika

Nguồn là mục V trong báo cáo “Nghiên cứu dự án Mika” thuộc dự án ChatGPT “Nghiên cứu về MIKA”. Giữ nguyên tên và mã ở [ma trận](TRACEABILITY_V02.md). Cột cuối là tiêu chí AIswer đề xuất, không phải mô tả đã kiểm chứng của Mika. Mỗi dòng có mã kiểm thử TC-V2-{mã nguồn}. Tất cả đang Not Run. Muốn kết luận giống hệt phải đối chiếu cùng đầu vào, đầu ra, quyền, trạng thái lỗi và phiên bản. Chỗ thiếu bằng chứng ghi chưa xác minh.

| Mã | Khả năng Mika | Module | Hành vi đích và cách kiểm |
|---|---|---|---|
| AI-01 | Trò chuyện với AI | M01 | Hỏi tiếp có ngữ cảnh. Bỏ một lượt khỏi bản xem trước và kiểm tra lượt đó không được gửi. |
| AI-02 | Kết nối nhiều nhà cung cấp AI | M02 | Tạo hai hồ sơ nhà cung cấp. Đổi hồ sơ làm mất xác nhận cũ và không chuyển khóa giữa hai đích. |
| AI-03 | Quản lý nhiều API Key | M02 | Thêm, đặt tên, thu hồi nhiều khóa. Xóa một khóa thì mọi tác vụ tham chiếu phải dừng để chọn lại. |
| AI-04 | Luân chuyển API Key | M02 | Luân chuyển khóa theo phiên bản hoặc lịch đã cấu hình. Không dùng khóa hết hạn hay đổi khóa để vượt hạn mức. |
| AI-05 | Xử lý mô hình dự phòng | M02 | Chọn model dự phòng khi lỗi. Hiển thị lại đích, giá và yêu cầu phê duyệt trước lần gọi mới. |
| AI-06 | Phân tích hình ảnh | M03 | Phân tích ảnh bằng mô hình thị giác, phân biệt với OCR. Mặc định tại máy. Chỉ gửi vùng ảnh đã duyệt riêng, loại metadata và kiểm tra hủy gửi. |
| AI-07 | Tạo hình ảnh | M03 | Tạo ảnh minh họa từ mô tả. Cho xem trước, hủy và chỉ lưu khi người dùng chọn. |
| AI-08 | Tạo video | M03 | Tạo video bài học. Theo dõi mã tác vụ, chi phí và trạng thái, không tạo lại video khi mở lại phiên. |
| AI-09 | Xử lý âm thanh | M03 | Cắt và phát thử âm thanh đã chọn. Hủy phải dọn bản tạm. |
| AI-10 | Chuyển giọng nói thành văn bản | M03 | Chép lời nói thành văn bản có thể sửa. Từ chối micro vẫn cho nhập chữ. |
| AI-11 | Chuyển văn bản thành giọng nói | M03 | Đọc văn bản với tạm dừng, tiếp tục và dừng. Thử tiếng Việt khi mất mạng. |
| AI-12 | Ghi nhớ thông tin người dùng | M04 | Ghi nhớ sở thích theo từng lựa chọn. Tắt ghi nhớ thì lượt mới không truy xuất hồ sơ. |
| AI-13 | Quản lý kho kiến thức | M05 | Nhập, phân loại, lập chỉ mục, tìm, sửa, trích dẫn và xóa tài liệu. Sau xóa, truy vấn không trả về đoạn cũ. |
| AI-14 | Quản lý kỹ năng | M06 | Tạo, bật, tắt và quản lý phiên bản kỹ năng. Kỹ năng tắt không xuất hiện trong danh sách công cụ. |
| AI-15 | Xây dựng và quản lý Prompt | M06 | Tạo mẫu prompt, biến, phiên bản và khôi phục. Sửa mẫu phải cập nhật bản xem trước. |
| AI-16 | Kiểm tra lại câu trả lời | M07 | Kiểm tra lại lập luận và hiển thị bất đồng. Nếu thiếu dữ kiện, không coi hai câu trả lời giống nhau là bằng chứng đúng. |
| AND-01 | Đọc cấu trúc giao diện | M11 | Đọc cấu trúc UI trong phiên được phép. Bỏ qua trường bí mật và ngừng ngay khi rời phạm vi. |
| AND-02 | Chụp màn hình | M11 | Chụp vùng màn hình qua phiên được người dùng cấp phép. Từ chối hoặc dừng phiên thì không còn khung hình mới. |
| AND-03 | Nhận dạng văn bản OCR | M11 | OCR cục bộ trên vùng chọn. Kiểm tra thứ tự A–D tiếng Việt khi tắt mạng. |
| AND-04 | Nhấn vào phần tử | M12 | Nhấn đúng phần tử theo kịch bản cố định. Không nhấn nếu có hai mục tiêu phù hợp. |
| AND-05 | Nhấn giữ | M12 | Nhấn giữ mục tiêu đã chọn. Hủy trước khi thực hiện phải không gây tác động. |
| AND-06 | Thực hiện cử chỉ | M12 | Thực hiện cử chỉ định trước. Dừng khi cửa sổ đích thay đổi. |
| AND-07 | Nhập văn bản | M12 | Điền văn bản đã duyệt vào trường cho phép. Không nhập vào ô mật khẩu hoặc tự nộp bài. |
| AND-08 | Mở ứng dụng | M12 | Mở ứng dụng người dùng chọn. Nếu chưa cài thì báo lỗi, không chọn ứng dụng khác. |
| AND-09 | Chuyển ứng dụng | M12 | Chuyển qua ứng dụng đã chọn và trả quyền điều khiển. Kiểm tra hủy chuyển. |
| AND-10 | Xử lý clipboard | M12 | Sao chép hoặc dán chủ động. Không theo dõi clipboard nền. |
| AND-11 | Hiển thị lớp giao diện nổi | M13 | Bảng nổi có nút đóng và dừng. Khi không được cấp quyền, dùng bảng trong app. |
| AND-12 | Theo dõi thay đổi màn hình | M11 | Chờ thay đổi giao diện trong phiên có thời hạn. Hết hạn thì ngừng quan sát. |
| AND-13 | Xác định trường nhập liệu | M11 | Xác định trường nhập theo nhãn và kiểu. Gặp trường mơ hồ thì yêu cầu chọn lại. |
| AND-14 | Tương tác liên kết và hệ thống | M12 | Xem trước liên kết hoặc hành động hệ thống. Chặn URI không cho phép và không mở theo văn bản AI trả về. |
| AUTO-01 | Phân tích yêu cầu người dùng | M08 | Phân tích mục tiêu thành kế hoạch có đầu ra và ngân sách. Hỏi lại khi thiếu thông tin. |
| AUTO-02 | Lựa chọn công cụ | M08 | Chọn công cụ đã bật theo quyền phiên. Công cụ ngoài danh mục phải bị từ chối. |
| AUTO-03 | Thực thi nhiều bước | M08 | Thực thi chuỗi bước nội bộ có giới hạn. Dừng khi vượt số bước, thời gian hoặc chi phí. |
| AUTO-04 | Lặp lại quy trình | M09 | Phát lại quy trình theo phiên bản. Thay đổi đích hoặc tham số làm mất xác nhận cũ. |
| AUTO-05 | Ghi nhận hướng dẫn | M09 | Ghi nhận hướng dẫn do người học cung cấp. Cho sửa và bỏ qua bước trước khi lưu. |
| AUTO-06 | Học quy trình | M09 | Đề xuất quy trình từ ví dụ đã chọn. Không kích hoạt trước khi người dùng duyệt. |
| AUTO-07 | Lập lịch nhiệm vụ | M10 | Lập lịch theo múi giờ. Thử đổi giờ, tắt lịch và tránh chạy trùng. |
| AUTO-08 | Kích hoạt nhiệm vụ theo điều kiện | M10 | Kích hoạt theo sự kiện nội bộ đã chọn. Hai sự kiện trùng chỉ tạo một lượt. |
| AUTO-09 | Khôi phục nhiệm vụ gián đoạn | M10 | Khôi phục tại bước an toàn. Nếu trạng thái gửi chưa rõ, đối chiếu mã tác vụ hoặc hỏi lại, không gửi trùng. |
| AUTO-10 | Yêu cầu người dùng xác nhận | M14 | Hiển thị hành động, dữ liệu, chi phí và đích. Hủy phải tạo 0 tác động ngoài. |
| AUTO-11 | Kiểm soát hành động nguy hiểm | M14 | Chặn thao tác vượt quyền kể cả khi prompt hoặc công cụ yêu cầu. Ghi mã lý do không kèm nội dung. |
| AUTO-12 | Chuyển quyền điều khiển cho người dùng | M14 | Tạm dừng và bàn giao điều khiển. Không tự tiếp tục sau khi người dùng can thiệp. |

## Dữ liệu cá nhân tối thiểu

| Mika | Quyết định | Dữ liệu, thời hạn và thu hồi |
|---|---|---|
| DATA-07 | Chỉ phương tiện được chọn | Ảnh, video, âm thanh theo phiên. Xóa bản tạm, giữ tệp gốc. Micro chỉ khi bấm thu. |
| DATA-10 | Chỉ tệp được chọn | Mặc định xử lý trong phiên. Khi nhập kho, lưu bản riêng tới khi xóa cùng chỉ mục và cache. |
| DATA-12 | Hồ sơ học tập tùy chọn | Chỉ sở thích đã duyệt. Xem, sửa, quên từng mục hoặc xóa hết. Tắt mặc định. |
| DATA-05/09 | Không đọc lịch hoặc thông báo hệ thống | Dùng lịch nội bộ. Chỉ xin quyền phát nhắc nhở khi bật, hủy lịch thì hủy nhắc. |
| DATA-01/02/03/04/06/08/11 | Loại trừ | Không đọc/gửi SMS, truy cập cuộc gọi, danh bạ, sức khỏe hay vị trí. Không cấp gián tiếp qua công cụ. |

Mẫu thao tác, bản nháp phục hồi và lịch lưu theo lựa chọn riêng. Không lưu ảnh màn hình, âm thanh, văn bản trường nhập hoặc khóa trong nhật ký. Xóa phiên không đồng nghĩa với xóa dữ liệu đã gửi cho bên nhận.

## Kết nối chọn lọc

- EXT-02 MCP và EXT-11 plugin thuộc phạm vi. Kiểm thử bắt buộc gồm máy chủ mất kết nối, quyền bị thu hồi và mô tả công cụ thay đổi.
- EXT-03/04/05/06/07 gồm Telegram, Discord, Slack, WeChat, Feishu. Chỉ chia sẻ nội dung đã chọn qua hệ điều hành nếu ứng dụng đích xuất hiện. Không đọc hội thoại hoặc cài bot.
- EXT-ZALO là bổ sung riêng. Thử văn bản và ảnh trên Android và iOS, cả trường hợp thiếu ứng dụng, không hỗ trợ loại dữ liệu, hủy và chia sẻ. Chỉ ghi đã mở bảng chia sẻ, không suy ra đã gửi thành công. Nếu cần tương tác doanh nghiệp, đánh giá [Zalo OA OpenAPI](https://developers.zalo.me/) riêng theo quyền OA, điều kiện người nhận, chi phí và nơi giữ bí mật. Chưa duyệt máy chủ OA hoặc tự gửi từ tài khoản cá nhân.

| Mã | Chức năng | Phạm vi và điều kiện nghiệm thu |
|---|---|---|
| EXT-10 | ChatGPT Skydive · M17 | Nghiên cứu bộ kết nối theo Mika. Kiểm tra khả dụng, kết nối, duyệt dữ liệu, hủy và ngắt kết nối bằng mock. Chưa mở kết nối thật khi chưa xác minh giao thức và quyền. |
| EXT-14 | Terminal · M18 | Mở phiên cục bộ, nhập tác vụ, xem đầu ra, mã kết thúc, dừng và xóa phiên. Đóng phiên phải giải phóng tiến trình. |
| EXT-16 | Shell · M18 | Chạy tác vụ chẩn đoán được duyệt trong phạm vi ứng dụng Android. Kiểm tra tham số, thư mục làm việc, giới hạn thời gian và dung lượng đầu ra. |
| EXT-15 | Root · M18 | Tùy chọn có điều kiện, hiện không cần. Mọi tính năng chuẩn hoạt động không cần Root. Nếu yêu cầu quyền cao hơn, báo không hỗ trợ thay vì tự nâng quyền. |

EXT-01/08/09/12/13 vẫn ngoài phạm vi gồm điều khiển trình duyệt, Tailscale, relay, mini app và môi trường chạy mã tùy ý.

Tham chiếu chia sẻ qua [Android Sharesheet](https://developer.android.com/develop/ui/compose/sharing/send) và [Apple UIActivityViewController](https://developer.apple.com/documentation/uikit/collaborating-and-sharing-copies-of-your-data).

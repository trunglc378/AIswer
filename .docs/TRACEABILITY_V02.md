[Giải bài tập](EXERCISES.md) bổ sung EX-01–10 cho APK Android cá nhân, giữ nguyên 42 mã và 18 module gốc. Người dùng tự kiểm tra và tự nộp trong ứng dụng nguồn. Xem bảng truy vết EX riêng ở cuối đặc tả liên kết.

# AIswer · Ma trận truy vết 0.2

Nguồn đối chiếu là mục V báo cáo nghiên cứu tĩnh Mika. 42 khả năng AI, Android và tự động hóa là yêu cầu đích. 12 nhóm dữ liệu và 16 mục kết nối có cả kiểm thử loại trừ. EXT-ZALO là đề xuất riêng của AIswer. Mã EXT gốc theo thứ tự mục V.5. Chưa xác minh tương đương hành vi trên thiết bị.

Mỗi dòng là một yêu cầu có cùng mã nguồn, kèm hành vi quan sát được khi thử. [Phạm vi](SCOPE_V02.md) giải thích tiêu chí sản phẩm. [Bảng việc](TASK_BOARD.md) mô tả công việc. NR là chưa chạy. Cột cuối theo thứ tự Android rồi iOS. Ghi kết quả và liên kết bằng chứng thật vào [sổ kiểm thử](TEST_RESULTS.md) trước khi đổi trạng thái. Riêng AND, đánh giá phương án iOS độc lập và ghi không áp dụng nếu không hỗ trợ.

| Mã | Tiêu chí | Module | Yêu cầu và điều kiện đạt | Use case / màn hình | Ca thử | Việc | Android / iOS |
|---|---|---|---|---|---|---|---|
| AI-01 | Trò chuyện với AI | [M01](modules/M01.md) | Hỏi tiếp có ngữ cảnh. Bỏ một lượt khỏi bản xem trước và kiểm tra lượt đó không được gửi. | UC-M01 / SCR-M01 | TC-V2-AI-01 | V2-02 | NR / NR |
| AI-02 | Kết nối nhiều nhà cung cấp AI | [M02](modules/M02.md) | Tạo hai hồ sơ nhà cung cấp. Đổi hồ sơ làm mất xác nhận cũ và không chuyển khóa giữa hai đích. | UC-M02 / SCR-M02 | TC-V2-AI-02 | V2-02 | NR / NR |
| AI-03 | Quản lý nhiều API Key | [M02](modules/M02.md) | Thêm, đặt tên, thu hồi nhiều khóa. Xóa một khóa thì mọi tác vụ tham chiếu phải dừng để chọn lại. | UC-M02 / SCR-M02 | TC-V2-AI-03 | V2-02 | NR / NR |
| AI-04 | Luân chuyển API Key | [M02](modules/M02.md) | Luân chuyển khóa theo phiên bản hoặc lịch đã cấu hình. Không dùng khóa hết hạn hay đổi khóa để vượt hạn mức. | UC-M02 / SCR-M02 | TC-V2-AI-04 | V2-02 | NR / NR |
| AI-05 | Xử lý mô hình dự phòng | [M02](modules/M02.md) | Chọn model dự phòng khi lỗi. Hiển thị lại đích, giá và yêu cầu phê duyệt trước lần gọi mới. | UC-M02 / SCR-M02 | TC-V2-AI-05 | V2-02 | NR / NR |
| AI-06 | Phân tích hình ảnh | [M03](modules/M03.md) | Phân tích ảnh bằng mô hình thị giác, phân biệt với OCR. Mặc định tại máy. Chỉ gửi vùng ảnh đã duyệt riêng, loại metadata và kiểm tra hủy gửi. | UC-M03 / SCR-M03 | TC-V2-AI-06 | V2-02 | NR / NR |
| AI-07 | Tạo hình ảnh | [M03](modules/M03.md) | Tạo ảnh minh họa từ mô tả. Cho xem trước, hủy và chỉ lưu khi người dùng chọn. | UC-M03 / SCR-M03 | TC-V2-AI-07 | V2-02 | NR / NR |
| AI-08 | Tạo video | [M03](modules/M03.md) | Tạo video bài học. Theo dõi mã tác vụ, chi phí và trạng thái, không tạo lại video khi mở lại phiên. | UC-M03 / SCR-M03 | TC-V2-AI-08 | V2-02 | NR / NR |
| AI-09 | Xử lý âm thanh | [M03](modules/M03.md) | Cắt và phát thử âm thanh đã chọn. Hủy phải dọn bản tạm. | UC-M03 / SCR-M03 | TC-V2-AI-09 | V2-02 | NR / NR |
| AI-10 | Chuyển giọng nói thành văn bản | [M03](modules/M03.md) | Chép lời nói thành văn bản có thể sửa. Từ chối micro vẫn cho nhập chữ. | UC-M03 / SCR-M03 | TC-V2-AI-10 | V2-02 | NR / NR |
| AI-11 | Chuyển văn bản thành giọng nói | [M03](modules/M03.md) | Đọc văn bản với tạm dừng, tiếp tục và dừng. Thử tiếng Việt khi mất mạng. | UC-M03 / SCR-M03 | TC-V2-AI-11 | V2-02 | NR / NR |
| AI-12 | Ghi nhớ thông tin người dùng | [M04](modules/M04.md) | Ghi nhớ sở thích theo từng lựa chọn. Tắt ghi nhớ thì lượt mới không truy xuất hồ sơ. | UC-M04 / SCR-M04 | TC-V2-AI-12 | V2-02 | NR / NR |
| AI-13 | Quản lý kho kiến thức | [M05](modules/M05.md) | Nhập, phân loại, lập chỉ mục, tìm, sửa, trích dẫn và xóa tài liệu. Sau xóa, truy vấn không trả về đoạn cũ. | UC-M05 / SCR-M05 | TC-V2-AI-13 | V2-02 | NR / NR |
| AI-14 | Quản lý kỹ năng | [M06](modules/M06.md) | Tạo, bật, tắt và quản lý phiên bản kỹ năng. Kỹ năng tắt không xuất hiện trong danh sách công cụ. | UC-M06 / SCR-M06 | TC-V2-AI-14 | V2-02 | NR / NR |
| AI-15 | Xây dựng và quản lý Prompt | [M06](modules/M06.md) | Tạo mẫu prompt, biến, phiên bản và khôi phục. Sửa mẫu phải cập nhật bản xem trước. | UC-M06 / SCR-M06 | TC-V2-AI-15 | V2-02 | NR / NR |
| AI-16 | Kiểm tra lại câu trả lời | [M07](modules/M07.md) | Kiểm tra lại lập luận và hiển thị bất đồng. Nếu thiếu dữ kiện, không coi hai câu trả lời giống nhau là bằng chứng đúng. | UC-M07 / SCR-M07 | TC-V2-AI-16 | V2-02 | NR / NR |
| AND-01 | Đọc cấu trúc giao diện | [M11](modules/M11.md) | Đọc cấu trúc UI trong phiên được phép. Bỏ qua trường bí mật và ngừng ngay khi rời phạm vi. | UC-M11 / SCR-M11 | TC-V2-AND-01 | V2-04 | NR / NR |
| AND-02 | Chụp màn hình | [M11](modules/M11.md) | Chụp vùng màn hình qua phiên được người dùng cấp phép. Từ chối hoặc dừng phiên thì không còn khung hình mới. | UC-M11 / SCR-M11 | TC-V2-AND-02 | V2-04 | NR / NR |
| AND-03 | Nhận dạng văn bản OCR | [M11](modules/M11.md) | OCR cục bộ trên vùng chọn. Kiểm tra thứ tự A–D tiếng Việt khi tắt mạng. | UC-M11 / SCR-M11 | TC-V2-AND-03 | V2-04 | NR / NR |
| AND-04 | Nhấn vào phần tử | [M12](modules/M12.md) | Nhấn đúng phần tử theo kịch bản cố định. Không nhấn nếu có hai mục tiêu phù hợp. | UC-M12 / SCR-M12 | TC-V2-AND-04 | V2-04 | NR / NR |
| AND-05 | Nhấn giữ | [M12](modules/M12.md) | Nhấn giữ mục tiêu đã chọn. Hủy trước khi thực hiện phải không gây tác động. | UC-M12 / SCR-M12 | TC-V2-AND-05 | V2-04 | NR / NR |
| AND-06 | Thực hiện cử chỉ | [M12](modules/M12.md) | Thực hiện cử chỉ định trước. Dừng khi cửa sổ đích thay đổi. | UC-M12 / SCR-M12 | TC-V2-AND-06 | V2-04 | NR / NR |
| AND-07 | Nhập văn bản | [M12](modules/M12.md) | Điền văn bản đã duyệt vào trường cho phép. Không nhập vào ô mật khẩu hoặc tự nộp bài. | UC-M12 / SCR-M12 | TC-V2-AND-07 | V2-04 | NR / NR |
| AND-08 | Mở ứng dụng | [M12](modules/M12.md) | Mở ứng dụng người dùng chọn. Nếu chưa cài thì báo lỗi, không chọn ứng dụng khác. | UC-M12 / SCR-M12 | TC-V2-AND-08 | V2-04 | NR / NR |
| AND-09 | Chuyển ứng dụng | [M12](modules/M12.md) | Chuyển qua ứng dụng đã chọn và trả quyền điều khiển. Kiểm tra hủy chuyển. | UC-M12 / SCR-M12 | TC-V2-AND-09 | V2-04 | NR / NR |
| AND-10 | Xử lý clipboard | [M12](modules/M12.md) | Sao chép hoặc dán chủ động. Không theo dõi clipboard nền. | UC-M12 / SCR-M12 | TC-V2-AND-10 | V2-04 | NR / NR |
| AND-11 | Hiển thị lớp giao diện nổi | [M13](modules/M13.md) | Bảng nổi có nút đóng và dừng. Khi không được cấp quyền, dùng bảng trong app. | UC-M13 / SCR-M13 | TC-V2-AND-11 | V2-04 | NR / NR |
| AND-12 | Theo dõi thay đổi màn hình | [M11](modules/M11.md) | Chờ thay đổi giao diện trong phiên có thời hạn. Hết hạn thì ngừng quan sát. | UC-M11 / SCR-M11 | TC-V2-AND-12 | V2-04 | NR / NR |
| AND-13 | Xác định trường nhập liệu | [M11](modules/M11.md) | Xác định trường nhập theo nhãn và kiểu. Gặp trường mơ hồ thì yêu cầu chọn lại. | UC-M11 / SCR-M11 | TC-V2-AND-13 | V2-04 | NR / NR |
| AND-14 | Tương tác liên kết và hệ thống | [M12](modules/M12.md) | Xem trước liên kết hoặc hành động hệ thống. Chặn URI không cho phép và không mở theo văn bản AI trả về. | UC-M12 / SCR-M12 | TC-V2-AND-14 | V2-04 | NR / NR |
| AUTO-01 | Phân tích yêu cầu người dùng | [M08](modules/M08.md) | Phân tích mục tiêu thành kế hoạch có đầu ra và ngân sách. Hỏi lại khi thiếu thông tin. | UC-M08 / SCR-M08 | TC-V2-AUTO-01 | V2-03 | NR / NR |
| AUTO-02 | Lựa chọn công cụ | [M08](modules/M08.md) | Chọn công cụ đã bật theo quyền phiên. Công cụ ngoài danh mục phải bị từ chối. | UC-M08 / SCR-M08 | TC-V2-AUTO-02 | V2-03 | NR / NR |
| AUTO-03 | Thực thi nhiều bước | [M08](modules/M08.md) | Thực thi chuỗi bước nội bộ có giới hạn. Dừng khi vượt số bước, thời gian hoặc chi phí. | UC-M08 / SCR-M08 | TC-V2-AUTO-03 | V2-03 | NR / NR |
| AUTO-04 | Lặp lại quy trình | [M09](modules/M09.md) | Phát lại quy trình theo phiên bản. Thay đổi đích hoặc tham số làm mất xác nhận cũ. | UC-M09 / SCR-M09 | TC-V2-AUTO-04 | V2-03 | NR / NR |
| AUTO-05 | Ghi nhận hướng dẫn | [M09](modules/M09.md) | Ghi nhận hướng dẫn do người học cung cấp. Cho sửa và bỏ qua bước trước khi lưu. | UC-M09 / SCR-M09 | TC-V2-AUTO-05 | V2-03 | NR / NR |
| AUTO-06 | Học quy trình | [M09](modules/M09.md) | Đề xuất quy trình từ ví dụ đã chọn. Không kích hoạt trước khi người dùng duyệt. | UC-M09 / SCR-M09 | TC-V2-AUTO-06 | V2-03 | NR / NR |
| AUTO-07 | Lập lịch nhiệm vụ | [M10](modules/M10.md) | Lập lịch theo múi giờ. Thử đổi giờ, tắt lịch và tránh chạy trùng. | UC-M10 / SCR-M10 | TC-V2-AUTO-07 | V2-03 | NR / NR |
| AUTO-08 | Kích hoạt nhiệm vụ theo điều kiện | [M10](modules/M10.md) | Kích hoạt theo sự kiện nội bộ đã chọn. Hai sự kiện trùng chỉ tạo một lượt. | UC-M10 / SCR-M10 | TC-V2-AUTO-08 | V2-03 | NR / NR |
| AUTO-09 | Khôi phục nhiệm vụ gián đoạn | [M10](modules/M10.md) | Khôi phục tại bước an toàn. Nếu trạng thái gửi chưa rõ, đối chiếu mã tác vụ hoặc hỏi lại, không gửi trùng. | UC-M10 / SCR-M10 | TC-V2-AUTO-09 | V2-03 | NR / NR |
| AUTO-10 | Yêu cầu người dùng xác nhận | [M14](modules/M14.md) | Hiển thị hành động, dữ liệu, chi phí và đích. Hủy phải tạo 0 tác động ngoài. | UC-M14 / SCR-M14 | TC-V2-AUTO-10 | V2-02 | NR / NR |
| AUTO-11 | Kiểm soát hành động nguy hiểm | [M14](modules/M14.md) | Chặn thao tác vượt quyền kể cả khi prompt hoặc công cụ yêu cầu. Ghi mã lý do không kèm nội dung. | UC-M14 / SCR-M14 | TC-V2-AUTO-11 | V2-02 | NR / NR |
| AUTO-12 | Chuyển quyền điều khiển cho người dùng | [M14](modules/M14.md) | Tạm dừng và bàn giao điều khiển. Không tự tiếp tục sau khi người dùng can thiệp. | UC-M14 / SCR-M14 | TC-V2-AUTO-12 | V2-02 | NR / NR |
| DATA-01 | Truy cập SMS | [M14](modules/M14.md) | Loại trừ truy cập sms. Kiểm tra không có quyền hoặc công cụ tương ứng, kể cả qua plugin. | UC-M14 / SCR-M14 | TC-V2-DATA-01 | V2-02 | NR / NR |
| DATA-02 | Gửi SMS | [M14](modules/M14.md) | Loại trừ gửi sms. Kiểm tra không có quyền hoặc công cụ tương ứng, kể cả qua plugin. | UC-M14 / SCR-M14 | TC-V2-DATA-02 | V2-02 | NR / NR |
| DATA-03 | Truy cập lịch sử cuộc gọi | [M14](modules/M14.md) | Loại trừ truy cập lịch sử cuộc gọi. Kiểm tra không có quyền hoặc công cụ tương ứng, kể cả qua plugin. | UC-M14 / SCR-M14 | TC-V2-DATA-03 | V2-02 | NR / NR |
| DATA-04 | Truy cập danh bạ | [M14](modules/M14.md) | Loại trừ truy cập danh bạ. Kiểm tra không có quyền hoặc công cụ tương ứng, kể cả qua plugin. | UC-M14 / SCR-M14 | TC-V2-DATA-04 | V2-02 | NR / NR |
| DATA-05 | Truy cập lịch | [M14](modules/M14.md) | Chỉ dùng lịch nội bộ, cấm đọc lịch hệ thống. Kiểm tra không có quyền hoặc công cụ tương ứng, kể cả qua plugin. | UC-M14 / SCR-M14 | TC-V2-DATA-05 | V2-02 | NR / NR |
| DATA-06 | Truy cập dữ liệu sức khỏe | [M14](modules/M14.md) | Loại trừ truy cập dữ liệu sức khỏe. Kiểm tra không có quyền hoặc công cụ tương ứng, kể cả qua plugin. | UC-M14 / SCR-M14 | TC-V2-DATA-06 | V2-02 | NR / NR |
| DATA-07 | Truy cập hình ảnh và phương tiện | [M03](modules/M03.md) | Chỉ đọc phương tiện đã chọn. Hủy phải xóa bản tạm. | UC-M03 / SCR-M03 | TC-V2-DATA-07 | V2-02 | NR / NR |
| DATA-08 | Truy cập vị trí | [M14](modules/M14.md) | Loại trừ truy cập vị trí. Kiểm tra không có quyền hoặc công cụ tương ứng, kể cả qua plugin. | UC-M14 / SCR-M14 | TC-V2-DATA-08 | V2-02 | NR / NR |
| DATA-09 | Xử lý thông báo | [M14](modules/M14.md) | Cho phép nhắc học nếu đã bật, cấm đọc thông báo ứng dụng khác. Kiểm tra không có quyền hoặc công cụ tương ứng, kể cả qua plugin. | UC-M14 / SCR-M14 | TC-V2-DATA-09 | V2-02 | NR / NR |
| DATA-10 | Truy cập tệp thiết bị | [M05](modules/M05.md) | Mất quyền tệp gốc thì dừng đọc. Khi xóa bản đã nhập kho, xóa cả chỉ mục và cache. | UC-M05 / SCR-M05 | TC-V2-DATA-10 | V2-02 | NR / NR |
| DATA-11 | Quản lý thông tin cuộc gọi | [M14](modules/M14.md) | Loại trừ quản lý thông tin cuộc gọi. Kiểm tra không có quyền hoặc công cụ tương ứng, kể cả qua plugin. | UC-M14 / SCR-M14 | TC-V2-DATA-11 | V2-02 | NR / NR |
| DATA-12 | Quản lý hồ sơ và bộ nhớ | [M04](modules/M04.md) | Tắt ghi nhớ thì không dùng sở thích đã lưu. | UC-M04 / SCR-M04 | TC-V2-DATA-12 | V2-02 | NR / NR |
| EXT-01 | Điều khiển trình duyệt | [M14](modules/M14.md) | Loại trừ điều khiển trình duyệt. Kiểm tra không có quyền hoặc công cụ tương ứng, kể cả qua plugin. | UC-M14 / SCR-M14 | TC-V2-EXT-01 | V2-02 | NR / NR |
| EXT-02 | Tích hợp MCP | [M16](modules/M16.md) | Thu hồi quyền giữa hai bước. Bước sau không được gọi MCP. | UC-M16 / SCR-M16 | TC-V2-EXT-02 | V2-05 | NR / NR |
| EXT-03 | Kết nối Telegram | [M17](modules/M17.md) | Chỉ mở bảng chia sẻ. Hủy hoặc thiếu ứng dụng đích thì không ghi đã gửi. | UC-M17 / SCR-M17 | TC-V2-EXT-03 | V2-05 | NR / NR |
| EXT-04 | Kết nối Discord | [M17](modules/M17.md) | Chỉ mở bảng chia sẻ. Hủy hoặc thiếu ứng dụng đích thì không ghi đã gửi. | UC-M17 / SCR-M17 | TC-V2-EXT-04 | V2-05 | NR / NR |
| EXT-05 | Kết nối Slack | [M17](modules/M17.md) | Chỉ mở bảng chia sẻ. Hủy hoặc thiếu ứng dụng đích thì không ghi đã gửi. | UC-M17 / SCR-M17 | TC-V2-EXT-05 | V2-05 | NR / NR |
| EXT-06 | Kết nối WeChat | [M17](modules/M17.md) | Chỉ mở bảng chia sẻ. Hủy hoặc thiếu ứng dụng đích thì không ghi đã gửi. | UC-M17 / SCR-M17 | TC-V2-EXT-06 | V2-05 | NR / NR |
| EXT-07 | Kết nối Feishu | [M17](modules/M17.md) | Chỉ mở bảng chia sẻ. Hủy hoặc thiếu ứng dụng đích thì không ghi đã gửi. | UC-M17 / SCR-M17 | TC-V2-EXT-07 | V2-05 | NR / NR |
| EXT-08 | Kết nối Tailscale | [M14](modules/M14.md) | Loại trừ kết nối tailscale. Kiểm tra không có quyền hoặc công cụ tương ứng, kể cả qua plugin. | UC-M14 / SCR-M14 | TC-V2-EXT-08 | V2-02 | NR / NR |
| EXT-09 | Dịch vụ Relay | [M14](modules/M14.md) | Loại trừ dịch vụ relay. Kiểm tra không có quyền hoặc công cụ tương ứng, kể cả qua plugin. | UC-M14 / SCR-M14 | TC-V2-EXT-09 | V2-02 | NR / NR |
| EXT-10 | ChatGPT Skydive | [M17](modules/M17.md) | Ngắt Skydive mock và bỏ phản hồi đến muộn. Kết nối thật Blocked. | UC-M17 / SCR-M17 | TC-V2-EXT-10 | V2-05a | NR / NR |
| EXT-11 | Plugin | [M15](modules/M15.md) | Tắt plugin. Kế hoạch đã lưu không thể kích hoạt lại plugin. | UC-M15 / SCR-M15 | TC-V2-EXT-11 | V2-05 | NR / NR |
| EXT-12 | Mini App | [M14](modules/M14.md) | Loại trừ mini app. Kiểm tra không có quyền hoặc công cụ tương ứng, kể cả qua plugin. | UC-M14 / SCR-M14 | TC-V2-EXT-12 | V2-02 | NR / NR |
| EXT-13 | Môi trường Sandbox | [M14](modules/M14.md) | Loại trừ môi trường sandbox. Kiểm tra không có quyền hoặc công cụ tương ứng, kể cả qua plugin. | UC-M14 / SCR-M14 | TC-V2-EXT-13 | V2-02 | NR / NR |
| EXT-14 | Terminal | [M18](modules/M18.md) | Đóng Terminal thì phiên dừng và không giữ đầu ra. | UC-M18 / SCR-M18 | TC-V2-EXT-14 | V2-05b | NR / NR |
| EXT-15 | Root | [M18](modules/M18.md) | Chạy chẩn đoán không Root, từ chối tự nâng quyền. | UC-M18 / SCR-M18 | TC-V2-EXT-15 | V2-05b | NR / NR |
| EXT-16 | Shell | [M18](modules/M18.md) | Từ chối tham số sai. Hết hạn thì dừng tác vụ. | UC-M18 / SCR-M18 | TC-V2-EXT-16 | V2-05b | NR / NR |
| EXT-ZALO | Chia sẻ Zalo | [M17](modules/M17.md) | Chỉ mở bảng chia sẻ. Hủy hoặc thiếu ứng dụng đích thì không ghi đã gửi. | UC-M17 / SCR-M17 | TC-V2-EXT-ZALO | V2-05 | NR / NR |

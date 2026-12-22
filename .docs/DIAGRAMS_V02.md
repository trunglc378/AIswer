# Luồng dữ liệu và trình tự xử lý

Xem [sơ đồ thành phần và trạng thái](ARCHITECTURE_V02.md) để tra mã module. Các sơ đồ mô tả thiết kế. User là người dùng, Server là máy chủ MCP đã chọn.

## Vòng đời dữ liệu

```mermaid
flowchart LR
 Pick["Dữ liệu được chọn"] --> Session["Bộ nhớ phiên"]
 Session --> Gate["M14 • Duyệt từng lần"]
 Gate --> Destination["Đích đã chọn"]
 Session --> Clear["Kết thúc phiên hoặc hủy"]
 Gate --> Opt["Chọn lưu riêng"]
 Opt --> Store["M04 / M05 • Kho cục bộ"]
 Store --> Delete["Xóa bản lưu, chỉ mục và cache"]
 Clear --> Temp["Dọn tệp tạm, giữ nguyên bản gốc"]
```

Dữ liệu đã gửi có thời hạn lưu riêng theo bên nhận. Không dùng thao tác xóa cục bộ làm bằng chứng xóa từ xa.

## Agent và ngân sách

```mermaid
sequenceDiagram
M01->>M08: Mục tiêu và ngữ cảnh đã chọn
M08->>M14: Đề nghị bước tiếp theo
alt Đủ quyền và ngân sách
 M14->>M15: Chạy bước nội bộ được phép
 M15-->>M08: Dữ liệu kết quả
 M08-->>M01: Kết quả hoặc kế hoạch tiếp
else Vượt giới hạn
 M14-->>M01: Dừng và bàn giao
end
```

## Xác nhận một lần

```mermaid
sequenceDiagram
M01->>M14: Nội dung, đích, chi phí và phiên bản
M14-->>User: Xem trước
alt Hủy hoặc thay đổi
 User->>M14: Hủy hiệu lực
 M14-->>M01: Quay lại bản nháp
else Đồng ý
 User->>M14: Duyệt một lần
 M14->>M02: Tiêu thụ quyền theo mã thao tác
 M02-->>M01: Trạng thái, bỏ qua lần bấm trùng
end
```

## Đổi khóa và model

```mermaid
sequenceDiagram
M02-->>M01: Khóa bị thu hồi hoặc model lỗi
M01->>User: Chọn lại hồ sơ và xem giá
alt Khóa bị thu hồi
 User->>M02: Chọn KeyRef khác
else Model lỗi
 User->>M02: Chọn model dự phòng và kiểm tra giá
end
M02->>M14: Hủy phê duyệt cũ
M14-->>User: Xác nhận lại trước yêu cầu mới
```

## OCR và thị giác

```mermaid
sequenceDiagram
User->>M03: Cắt vùng ảnh
M03->>M14: Kiểm quyền đọc vùng chọn
M14->>M11: OCR tại máy nếu hợp lệ
M11-->>User: Chữ có thể chỉnh sửa
opt Chọn phân tích ảnh trực tuyến
 M03->>M14: Vùng ảnh đã loại metadata
 M14-->>User: Hiển thị đích và ảnh
 User->>M14: Duyệt riêng
 M14->>M02: Chỉ gửi vùng ảnh được duyệt
end
```

## Gọi MCP

```mermaid
sequenceDiagram
M08->>M14: Yêu cầu công cụ và tham số
M14->>M16: Kiểm tra quyền, phiên bản và đích
alt Quyền bị thu hồi hoặc schema thay đổi
 M16-->>M08: Chặn, yêu cầu duyệt mới
else M14 đã nhận xác nhận hợp lệ
 M16->>Server: Gọi công cụ đã duyệt
 Server-->>M16: Kết quả
 M16-->>M08: Dữ liệu đã kiểm tra, không chạy lệnh
end
```

## Tương tác Android

```mermaid
sequenceDiagram
User->>M14: Chọn kịch bản cố định và cấp quyền phiên
M14->>M11: Xác định cửa sổ và trường
alt Đích duy nhất và hợp lệ
 M11-->>M14: Xác nhận đích
 M14->>M12: Một thao tác đã cho phép
else Không rõ đích
 M11-->>User: Dừng và chuyển thao tác thủ công
end
User->>M13: Dừng phiên
M13->>M14: Thu hồi quyền
```

## Phục hồi nhiệm vụ

```mermaid
sequenceDiagram
M10->>M14: Đọc điểm dừng, bỏ xác nhận cũ
alt Không rõ kết quả gửi
 M14-->>User: Đề nghị đối chiếu mã thao tác
else Bước nội bộ an toàn
 M14->>M08: Tiếp tục từ bước chưa hoàn tất
end
```

## Skydive mô phỏng

```mermaid
sequenceDiagram
User->>M17: Mở kết nối giả
M17->>M14: Kiểm tra phiên và dữ liệu
M14-->>User: Duyệt yêu cầu mẫu
User->>M17: Ngắt kết nối
M17->>M17: Hủy phiên và loại kết quả muộn
```

## Terminal cục bộ

```mermaid
sequenceDiagram
User->>M18: Chọn tác vụ chẩn đoán
M18->>M14: Kiểm tra nguồn gọi và tham số
alt Tác vụ hợp lệ và được duyệt
 M14-->>M18: Cho phép với quyền ứng dụng
 M18-->>User: Đầu ra giới hạn và mã thoát
else Lỗi hoặc yêu cầu Root
 M14-->>User: Từ chối
end
User->>M18: Đóng phiên và xóa bộ đệm
```

## [Giải bài tập](EXERCISES.md)

```mermaid
flowchart TD
  A[Nhập các trang] --> B[Duyệt đề và quyền gửi]
  B --> C[Giải cả bài và kiểm tra từng câu]
  C --> D[Người dùng chọn đáp án]
  D --> E{Cơ chế đã xác minh}
  E -->|API nháp| F[Duyệt nhóm và đọc lại]
  E -->|Kịch bản cố định| G[Chủ động điền từng trường]
  E -->|Không rõ| H[Sao chép thủ công]
  F --> I[Dừng và bàn giao]
  G --> I
  H --> I
  I --> J[Người dùng tự kiểm tra và nộp ở app gốc]
```

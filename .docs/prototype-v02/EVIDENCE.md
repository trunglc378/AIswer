# Kiểm tra giao diện AIswer 0.2

Mở [index.html](index.html) trực tiếp. Dùng dữ liệu giả. Trong thẻ Lịch học, đặt giờ rồi tải lại cùng tab để khôi phục bước 2. Chỉ giờ và trạng thái bài mẫu được giữ trong sessionStorage.

## Chạy lại từ gốc dự án trong PowerShell

```powershell
npm.cmd install --prefix "$env:TEMP/aiswer-test-v02" playwright@1.66.1 --ignore-scripts --no-audit --no-fund
$env:NODE_PATH="$env:TEMP/aiswer-test-v02/node_modules"
$env:CHANNEL="msedge"
node .docs/prototype-v02/check.cjs
$env:CHANNEL="chrome"
node .docs/prototype-v02/check.cjs
```

Ngày 22/12/2026 · Node 24.22.1 · Playwright 1.66.1 · Windows. Cả hai lần chạy [check.cjs](check.cjs) trả mã 0.

| Kiểm tra trên dữ liệu mẫu | Edge 159.0.4402.78 | Chrome 159.0.8154.108 |
|---|---|---|
| Bỏ ngữ cảnh, đổi hồ sơ, hủy, duyệt hai lần chỉ tăng bộ đếm một lần | Đạt | Đạt |
| Chọn vùng ②, OCR, hủy và duyệt ảnh riêng | Đạt | Đạt |
| Plugin và MCP bị khóa trước cấp quyền và sau thu hồi | Đạt | Đạt |
| Lịch sau tải lại, khôi phục một lần, chia sẻ Zalo chưa gửi | Đạt | Đạt |
| Skydive và Shell trong Terminal, hủy, hết hạn, ngắt, sai mã, quyền thường, nhãn chặn Root | Đạt | Đạt |
| 5 màn hình ở 360 × 740 không tràn ngang | Đạt | Đạt |
| Lỗi trang hoặc console, yêu cầu ngoài danh sách | 0 / 0 | 0 / 0 |

Playwright theo dõi yêu cầu của ngữ cảnh trình duyệt, chỉ cho phép ba tệp HTML, CSS, JS cục bộ và chặn WebSocket. Không đo lưu lượng nền của máy. Kết quả chỉ áp dụng cho giao diện web. Vùng ảnh cố định, phản hồi AI, quyền, lịch, phiên, lỗi và bộ đếm đều mô phỏng. Chưa kiểm chứng chống trùng phía máy chủ, bộ hẹn giờ thực, kết quả muộn, Flutter, Android, iOS, Zalo, dịch vụ AI hay lệnh thiết bị.

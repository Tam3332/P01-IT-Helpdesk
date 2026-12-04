# Retest BUG-HD-009 (CSP) – 04/12/2026 (T7-02, Khánh SE193903)

Phạm vi: kiểm tra CSP mới sau PR #102 (bỏ `'unsafe-inline'` ở `style-src` và 2 host Google Fonts) trên lab nhóm, theo phân công retest BUG-HD-009 trước hạn Accepted risk 23:59 06/12.

## Môi trường
- Lab nhóm, WAF On (PL1, 5/4).
- Gateway: PR #102 (merge `820cdb2`), Chính deploy và kiểm lúc 14:52 ngày 04/12 (`nginx -t` successful, healthy, HTTP 200). Gateway image `sha256:c95914e1855c41791e6745c2a63864a218f99e04948b64d8b31cb7b29b1ba5b3`.
- Backend/frontend giữ bản B `0996a92` (file HTML có `Last-Modified: Wed, 02 Dec 2026 10:10:22 GMT`).
- Trình duyệt Brave, cửa sổ ẩn danh, DevTools (Network: Keep log, Disable cache; Console: Preserve log, lọc `Content Security Policy`).

CSP trước khi sửa (bản B, `evidence/T7-07/headers-B-0996a92.txt`): `style-src 'self' 'unsafe-inline' https://fonts.googleapis.com; font-src 'self' https://fonts.gstatic.com`.

## Kết quả
| Kiểm tra | Kết quả | Ảnh |
|---|---|---|
| Header trang (document `/employee`, 15:13:25) | `default-src 'self'; style-src 'self'; font-src 'self'; img-src 'self' data: blob:; connect-src 'self'; frame-ancestors 'none'; base-uri 'self'; form-action 'self'`, 1 dòng | `EV-HD-28_BUG-009_csp_document_20261204.png` |
| Header API (`GET /api/v1/tickets`, 15:12:12) | Có CSP giống trang | `EV-HD-28_BUG-009_csp_api_20261204.png` |
| Response 403 của WAF (tìm `<script>`, 15:27:53) | Có CSP mới; HSTS, X-Content-Type-Options mỗi header 1 dòng; toast hiển thị đúng | `EV-HD-28_BUG-009_toast_20261204.png` |
| Font | 18 file tải từ `assets/` của lab, 200; không có request Google Fonts | `EV-HD-28_BUG-009_font_20261204.png` |
| Console Employee (Tổng quan; chi tiết HD-2026-0001) | 0 lỗi CSP | `EV-HD-28_BUG-009_console_overview_20261204.png`, `EV-HD-28_BUG-009_console_detail_20261204.png` |
| Console IT Manager (Tổng quan, Quản lý ticket, hộp thoại Phân công rồi huỷ, Giám sát SLA) | 0 lỗi CSP | `EV-HD-28_BUG-009_console_manager_20261204.png` |
| Console Admin (Người dùng, Nhật ký hệ thống, Cấu hình SLA) | 0 lỗi CSP | `EV-HD-28_BUG-009_console_admin_20261204.png` |
| DevTools Issues | 2 lỗi `<label for>` + 4 cảnh báo thiếu id/name trên form: accessibility, không liên quan CSP | `EV-HD-28_BUG-009_issues_20261204.png` |

**PASS.** CSP mới áp dụng trên trang, API và trang lỗi WAF; UI ba vai trò hiển thị bình thường, không có vi phạm CSP, font tự host hoạt động. Đề xuất Khiêm chuyển BUG-HD-009 từ Accepted risk sang Fixed (người quyết định: Khiêm).

## Giới hạn
- Kiểm thủ công trên các màn chính, không phải toàn bộ màn hình; không chạy lại ZAP baseline sau sửa (cảnh báo 10055 chưa đo lại).
- Một số giờ là ước lượng theo thứ tự thao tác (xem `requests_20261204.txt`); giờ chính xác của header lấy từ trường `Date` trong ảnh.
- Trong lúc test có người khác dùng tài khoản Employee A trên lab (ticket HD-2026-0022/0023 "[Edge] Mass assignment test"); không ảnh hưởng kết quả CSP.
- Issues accessibility (`<label for>`, thiếu id/name) là quan sát phụ, chưa ghi BUG.
- Ảnh đã thu gọn mục General và bỏ thanh địa chỉ; không có IP, token, mật khẩu.


## Baseline lab do Chính chụp (sau ca test)
File: `lab-baseline-20261204T085423Z.txt` (Chính gửi 04/12, nguyên văn). Capture `2026-12-04T08:54:23Z` (15:54:23 giờ VN), **sau** ca retest/audit-test, không phải đúng thời điểm test.
- Git HEAD trên lab: `0996a9247062f3677b5410cfa08fa921efc52c25`; worktree: `nginx/nginx-waf.conf` modified, 1 file `.tar.gz` chưa tracked.
- SHA256 `nginx/nginx-waf.conf` trên lab = `8e3b99c57f7bea9beec121f401b22f8b146d436a57a830a8ee22ffb05e76dbc5`, **trùng byte-for-byte** với file này ở main `820cdb2` (PR #102) – Khánh tự tính lại từ repo; bản `0996a92` là `1958132d…`. File sửa lúc 07:34:33 UTC (14:34 giờ VN), trước khi Chính kiểm 14:52.
- Gateway image `sha256:c95914e1…` là image OWASP ModSecurity CRS đã ghim trong `docker-compose.yml`, không đổi; thay đổi CSP nằm ở file cấu hình mount vào container. Gateway running/healthy.
- Ghi nhận: lab áp PR #102 bằng cách sửa file trong worktree trên nền HEAD `0996a92`, chưa checkout `820cdb2`; nội dung cấu hình CSP vẫn đúng bản đã merge.
- **Xác nhận của Chính (04/12 17:25):** từ 07:34 đến 08:54 UTC ngày 04/12 không deploy hoặc restart lab. Vì vậy baseline 08:54:23Z đại diện được cho bản lab lúc retest: Git HEAD `0996a92` + `nginx/nginx-waf.conf` trùng byte với main `820cdb2` (PR #102). Đây là xác nhận của người triển khai, không phải build attestation độc lập.

# BUG-HD-012 – ca audit-test (mật khẩu cố định cũ) – 04/12/2026 (T7-02, Khánh SE193903)

Điều kiện đóng BUG-HD-012 còn thiếu (`evidence/T6-02/retest_list.md` dòng 112, `evidence/T6-16/Defect_Log.md`): tài khoản thứ 7 `audit-test` (Chính đổi mật khẩu 28/11) chưa được kiểm mật khẩu cũ → NOT RUN.

## Môi trường
- Lab nhóm, WAF On. Backend/frontend bản B `0996a92`; gateway sau PR #102 (`820cdb2`, deploy 14:52).
- Tài khoản: `audit-test@helpdesk.local` (tên đăng nhập `audit.test`, họ tên "Audit Test T6-10", vai trò Nhân viên, phòng IT, Đang hoạt động – Khánh xem qua Admin → Người dùng lúc ~14:07, chỉ xem).
- Trình duyệt Brave, cửa sổ ẩn danh mới, DevTools mở.

## Thực hiện
Khoảng 15:45–15:47 (08:45–08:47 UTC), đăng nhập `audit-test@helpdesk.local` bằng **mật khẩu cố định cũ** (chuỗi mặc định trong `UserService.resetUserPassword` trước PR #57, commit cha của `1df7236`). Không ghi giá trị mật khẩu trong evidence.

## Kết quả
| Kiểm tra | Kết quả | Ảnh |
|---|---|---|
| Phản hồi đăng nhập | UI báo "Email hoặc mật khẩu không đúng"; không vào được hệ thống | (ảnh trang đăng nhập không dùng vì ô mật khẩu đang hiện chữ) |
| Console trình duyệt | 3 dòng `POST /api/v1/auth/login` → **401**, cả 3 lần nhập đúng chuỗi cố định cũ | `EV-HD-28_BUG-012_audit_test_console_401_20261204.png` |
| Audit LOGIN_FAILED | Chờ Hoà đối chiếu (số dòng, giờ, correlation_id; không có LOGIN_SUCCESS của audit-test trong khung giờ) | – |

**Kết quả phía trình duyệt: PASS** – mật khẩu cố định cũ không còn đăng nhập được vào `audit-test`.

## Phạm vi tài khoản (Hoà/Chính đối chiếu 04/12)
- DB lab có 8 tài khoản: id 1–7 đã rotation 28/11 (6 seed + audit-test), không có ADMIN_RESET_PASSWORD tương ứng; id 10 tạo 02/12, sau khi deploy v0.6-final.
- 7 event ADMIN_RESET_PASSWORD thuộc id 8 (3, BEFORE trên rc1) và id 9 (4, AFTER trên final); cả hai đã không còn trong DB. id 8 = tài khoản test X lượt BEFORE rc1 (`retest_list.md` mục BUG-HD-012 BEFORE); id 9 = `khanh.final.2225` (xoá 29/11 21:33).
- Mốc so sánh là thời điểm deploy v0.6-final lên lab (backend khởi động ~20:12:30 ngày 28/11), không phải giờ merge PR #57.

## Giới hạn
- Có 3 lần đăng nhập sai (không phải 1); dừng ở 3 để không chạm ngưỡng khóa 5 lần/5 phút.
- X-Request-Id phía trình duyệt không lưu được (đã tải lại trang); đối chiếu audit dựa theo giờ và tài khoản.
- Audit lab chỉ có dữ liệu từ 26/11 (Hoà).
- Quyết định đóng BUG-HD-012 thuộc Khiêm, sau khi có kết quả đối chiếu audit của Hoà.


## Baseline lab do Chính chụp (sau ca test)
File: `lab-baseline-20261204T085423Z.txt` (Chính gửi 04/12, nguyên văn). Capture `2026-12-04T08:54:23Z` (15:54:23 giờ VN), **sau** ca retest/audit-test, không phải đúng thời điểm test.
- Git HEAD trên lab: `0996a9247062f3677b5410cfa08fa921efc52c25`; worktree: `nginx/nginx-waf.conf` modified, 1 file `.tar.gz` chưa tracked.
- SHA256 `nginx/nginx-waf.conf` trên lab = `8e3b99c57f7bea9beec121f401b22f8b146d436a57a830a8ee22ffb05e76dbc5`, **trùng byte-for-byte** với file này ở main `820cdb2` (PR #102) – Khánh tự tính lại từ repo; bản `0996a92` là `1958132d…`. File sửa lúc 07:34:33 UTC (14:34 giờ VN), trước khi Chính kiểm 14:52.
- Gateway image `sha256:c95914e1…` là image OWASP ModSecurity CRS đã ghim trong `docker-compose.yml`, không đổi; thay đổi CSP nằm ở file cấu hình mount vào container. Gateway running/healthy.
- Ghi nhận: lab áp PR #102 bằng cách sửa file trong worktree trên nền HEAD `0996a92`, chưa checkout `820cdb2`; nội dung cấu hình CSP vẫn đúng bản đã merge.

# BUG-HD-012 – ca audit-test (mật khẩu cố định cũ) – 04/12/2026 (T7-02, Khánh SE193903)

Điều kiện lịch sử còn thiếu trước lượt 04/12 là kiểm mật khẩu cũ của tài khoản thứ 7 `audit-test` (Chính đổi mật khẩu 28/11). PR109 bổ sung kết quả PASS bên dưới; Khiêm review và chốt Closed trong phạm vi evidence lab ngày 04/12. Giới hạn nguồn vẫn giữ nguyên.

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
| Audit ứng dụng | 3 event LOGIN_FAILED của audit-test lúc 15:45:23.005, 15:45:52.602, 15:46:03.087 (giờ VN); cả 3 FAILURE / HTTP 401; correlation_id rút gọn `eacb295d`, `d6214c3e`, `60132607`; **không có LOGIN_SUCCESS** trong bản trích | `application-audit-evidence-20261204.tar.gz` (Chính trích, Hoà kiểm) |
| Audit WAF | 31 records (28 HTTP 200, 3 HTTP 401); WAF `unique_id` ↔ application `correlation_id` **MATCH 3/3** | như trên |

**PASS.** Mật khẩu cố định cũ không còn đăng nhập được vào `audit-test`: trình duyệt nhận 3 × 401; audit ứng dụng ghi đúng 3 LOGIN_FAILED, không có LOGIN_SUCCESS; WAF ↔ application khớp 3/3.

## Đối chiếu audit (Hoà, 04/12 ~17:00)
Nguồn: gói `application-audit-evidence-20261204.tar.gz` do Chính trích từ lab (khung 08:44–08:48 UTC); Hoà kiểm trực tiếp: SHA256 gói khớp, checksum 3/3 file PASS.
- Audit ứng dụng: 3 LOGIN_FAILED của audit-test – 15:45:23.005, 15:45:52.602, 15:46:03.087 (giờ VN) – đều FAILURE/HTTP 401; correlation_id rút gọn `eacb295d`, `d6214c3e`, `60132607`. Không có LOGIN_SUCCESS của audit-test trong bản trích.
- Audit WAF: 31 records (28 HTTP 200, 3 HTTP 401); `unique_id` WAF khớp `correlation_id` ứng dụng 3/3.
- Đây là MATCH giữa WAF và ứng dụng, **không phải** MATCH với request ID phía trình duyệt (trình duyệt không lưu X-Request-Id).
- Hoà đồng ý đề xuất Khiêm xem xét đóng BUG-HD-012 trong phạm vi evidence hiện có.

Giới hạn bổ sung: Khánh chưa kiểm tra độc lập JSONL gốc (dựa trên kết quả Hoà kiểm gói của Chính); gói evidence gốc giữ ngoài repo.

## Phạm vi tài khoản (Hoà/Chính đối chiếu 04/12)
- DB lab có 8 tài khoản: id 1–7 đã rotation 28/11 (6 seed + audit-test), không có ADMIN_RESET_PASSWORD tương ứng; id 10 tạo 02/12, sau khi deploy v0.6-final.
- 7 event ADMIN_RESET_PASSWORD thuộc id 8 (3, BEFORE trên rc1) và id 9 (4, AFTER trên final); cả hai đã không còn trong DB. id 8 = tài khoản test X lượt BEFORE rc1 (`retest_list.md` mục BUG-HD-012 BEFORE); id 9 = `khanh.final.2225` (xoá 29/11 21:33).
- Mốc so sánh là thời điểm deploy v0.6-final lên lab (backend khởi động ~20:12:30 ngày 28/11), không phải giờ merge PR #57.

## Giới hạn
- Có 3 lần đăng nhập sai (không phải 1); dừng ở 3 để không chạm ngưỡng khóa 5 lần/5 phút.
- X-Request-Id phía trình duyệt không lưu được (đã tải lại trang); đối chiếu audit dựa theo tài khoản và thời gian, không ghi MATCH phía trình duyệt.
- Audit lab chỉ có dữ liệu từ 26/11 (Hoà).
- Baseline lab là snapshot sau test (08:54:23Z).
- Quyết định đóng BUG-HD-012 thuộc Khiêm.


## Baseline lab do Chính chụp (sau ca test)
File: `lab-baseline-20261204T085423Z.txt` (Chính gửi 04/12, nguyên văn). Capture `2026-12-04T08:54:23Z` (15:54:23 giờ VN), **sau** ca retest/audit-test, không phải đúng thời điểm test.
- Git HEAD trên lab: `0996a9247062f3677b5410cfa08fa921efc52c25`; worktree: `nginx/nginx-waf.conf` modified, 1 file `.tar.gz` chưa tracked.
- SHA256 `nginx/nginx-waf.conf` trên lab = `8e3b99c57f7bea9beec121f401b22f8b146d436a57a830a8ee22ffb05e76dbc5`, **trùng byte-for-byte** với file này ở main `820cdb2` (PR #102) – Khánh tự tính lại từ repo; bản `0996a92` là `1958132d…`. File sửa lúc 07:34:33 UTC (14:34 giờ VN), trước khi Chính kiểm 14:52.
- Gateway image `sha256:c95914e1…` là image OWASP ModSecurity CRS đã ghim trong `docker-compose.yml`, không đổi; thay đổi CSP nằm ở file cấu hình mount vào container. Gateway running/healthy.
- Ghi nhận: lab áp PR #102 bằng cách sửa file trong worktree trên nền HEAD `0996a92`, chưa checkout `820cdb2`; nội dung cấu hình CSP vẫn đúng bản đã merge.
- **Xác nhận của Chính (04/12 17:25):** từ 07:34 đến 08:54 UTC ngày 04/12 không deploy hoặc restart lab. Vì vậy baseline 08:54:23Z đại diện được cho bản lab lúc retest: Git HEAD `0996a92` + `nginx/nginx-waf.conf` trùng byte với main `820cdb2` (PR #102). Đây là xác nhận của người triển khai, không phải build attestation độc lập.

## Quyết định review PR109

Closed trong phạm vi evidence lab ngày 04/12 theo review PR109. Khánh kiểm mật khẩu cố định cũ: HTTP 401 ×3; Hoà/Chính báo bản trích có 3 LOGIN_FAILED, không LOGIN_SUCCESS và WAF unique_id khớp application correlation_id 3/3 trong 08:44–08:48 UTC. Không có X-Request-Id trình duyệt; reviewer đã kiểm CSV trong gói: checksum 3/3 và WAF↔app MATCH 3/3; chưa mở JSONL gốc. Theo kiểm kê Hoà/Chính: id 1–7 đã rotation dựa trên DB, chưa có Audit Event rotation tương ứng; id 8/9 đã xoá, id 10 tạo sau final. Audit lịch sử chỉ từ 26/11; baseline 08:54:23Z là snapshot sau test. Không mở rộng thành security sign-off, persistence hoặc toàn bộ lịch sử tài khoản.

Giữ SEC02/04 PARTIAL, R-01 OPEN, retention 30 ngày/rotation NOT VERIFIED, FP-2/OBS-1 Open và SEC-DEMO-02 NOT RUN/No-Go; chưa security sign-off toàn bộ.


## Kiểm trực tiếp gói CSV ngày 04/12

Khiêm đã mở gói nhận sau PR109: checksum nội bộ 3/3 khớp; application CSV có 3 LOGIN_FAILED/FAILURE/401, 0 LOGIN_SUCCESS trong bản trích; WAF CSV có31 dòng (28×200,3×401). Đối chiếu đầy đủ ID/method/URI/status khớp3/3, không phải ID trình duyệt. Gói chỉ có hai CSV và README/SHA256SUMS, không có JSONL gốc hoặc DB snapshot. Giữ Closed scoped lab và các giới hạn khác. Xem [biên nhận kiểm gói](REVIEW_CSV_PACKAGE_20261204.md).

# T7-02 – Security acceptance SEC-TC-HD-01 (Khánh, SE193903)

Phạm vi task (sheet Tuần 7, cập nhật 03/12: bỏ yêu cầu PPT): demo SEC-TC-HD-01, 06 §4 SEC-DEMO-01, phần Access Control trong 07 §5. Kèm retest WAF-10 theo đề nghị của Chính.

## Môi trường
- Lab nhóm (VM `helpdesk-security-lab`, truy cập `https://<IP-VM>:8443` qua Tailscale), WAF On.
- Build: main `0996a9247062f3677b5410cfa08fa921efc52c25` (gồm PR #79), Chính deploy khoảng 17:15 ngày 02/12/2026; image backend `4772056addcc`, frontend `f9b54b16c1ef`.
- Ngày test: 03/12/2026, 12:46–13:05 (UTC+7). Trình duyệt Brave + DevTools Network.

## 1. WAF-10 – thông báo khi tìm kiếm bị WAF chặn (retest sau PR #79)
| Giờ | Request | Status | X-Request-Id | Kết quả |
|---|---|---|---|---|
| 12:46:11 | `GET /tickets?search=<script>alert(1)</script>` | 403 | `2b4a80ea4fe5f1894284892a56f8bab5` | Hiện toast "Yêu cầu bị lớp bảo vệ từ chối…"; không alert |
| 12:53:05 | `GET /tickets?search=VPN` | 200 | `8a6aff52053596caf0b18dbb514db73b` | Tìm kiếm thường lọc đúng |

**PASS.** So với 30/11 (v0.6-final): khi đó tìm kiếm bị chặn không có thông báo. Danh sách cũ vẫn giữ khi bị chặn (chấp nhận, vì đã có thông báo).
EV: `EV-HD-28_WAF-10_search_403_toast_20261203.png`, `EV-HD-28_WAF-10_search_403_request_id_20261203.png`, `EV-HD-28_WAF-10_search_normal_20261203.png`, `EV-HD-28_WAF-10_search_normal_request_id_20261203.png`.

## 2. SEC-DEMO-01 – tập dượt IDOR (SEC-TC-HD-01, IA-HD01/02)
Employee A (`employee@helpdesk.local`) mở trực tiếp URL ticket `HD-2026-0008` của Employee B (`employee2@helpdesk.local`).

| Giờ | Request | Status | X-Request-Id | Kết quả |
|---|---|---|---|---|
| 12:57:55 | `GET /tickets/HD-2026-0008` (A → ticket B) | 404 | `b9dd0a8b9fb3e3683b91e3f86268fd46` | UI "Không tìm thấy ticket hoặc bạn không có quyền xem ticket này"; không lộ dữ liệu B |
| 12:59 | như trên, mở lại để chụp status | 404 | không lưu | như trên |
| 13:00:38 | `GET /tickets/HD-2026-0001` (ticket của A, đối chứng) | 200 | `17bb35512a6ac8c3a939a7520ab73b56` | Chủ ticket xem bình thường |
| 13:05 | Admin → Nhật ký hệ thống | – | – | 3 dòng "Từ chối quyền truy cập (VIEW_TICKET) – Ticket HD-2026-0008 – Nguyễn Văn An – Thất bại" lúc 12:57, 12:57, 12:59 |

**PASS (tập dượt).** Object-level authorization trả 404 (không lộ ticket tồn tại), audit ghi AUTHZ_DENIED/VIEW_TICKET đúng actor và đối tượng, chủ ticket không bị chặn nhầm.
EV: `EV-HD-21_SEC-DEMO-01_idor_404_20261203.png`, `EV-HD-21_SEC-DEMO-01_idor_request_id_20261203.png`, `EV-HD-21_SEC-DEMO-01_control_200_20261203.png`, `EV-HD-21_SEC-DEMO-01_audit_authz_denied_20261203.png`.

Lưu ý:
- 3 lần từ chối trong khoảng 2 phút đủ ngưỡng R2 (3 AUTHZ_DENIED/5 phút). Đây là tập dượt có kiểm soát; đã báo Hoà để ghi chú alert (nếu có) là do test, không phải sự cố.
- Trong buổi demo chính thức chỉ thử 1 lần, hoặc báo trước sẽ có cảnh báo R2.
- Log chi tiết: `requests_20261203.txt`. Ảnh đã cắt bỏ thanh địa chỉ, Console và mục General có IP.

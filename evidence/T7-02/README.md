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

**PASS (tập dượt trong phạm vi UI/API đã ghi).** Object-level authorization trả 404 (không lộ ticket tồn tại); UI Nhật ký hệ thống hiển thị 3 dòng từ chối VIEW_TICKET đúng actor/đối tượng, phù hợp đường ghi AUTHZ_DENIED trong TicketService. Chủ ticket có đối chứng200. Tại review PR86, chưa có nguồn đối chiếu correlation/R2. **Cập nhật tối03/12: Hoà/Chính đã đối chiếu và cung cấp bản tóm tắt ở§3; người review chưa mở JSONL gốc. Chỉ ghi nhận phạm vi một request, không nghiệm thu correlation toàn bộ.**
EV: `EV-HD-21_SEC-DEMO-01_idor_404_20261203.png`, `EV-HD-21_SEC-DEMO-01_idor_request_id_20261203.png`, `EV-HD-21_SEC-DEMO-01_control_200_20261203.png`, `EV-HD-21_SEC-DEMO-01_audit_authz_denied_20261203.png`.

Lưu ý:
- Ảnh UI có3 dòng từ chối trong khoảng2 phút; không suy ra3 HTTP requests riêng biệt. Source monitor có ngưỡng R2 mặc định3 sự kiện ticket-denial/5 phút theo actor. §3 ghi nhận Hoà/Chính xác nhận R2 DETECTED do test; bản tóm tắt không thay việc đối chiếu độc lập tham số runtime, baseline/dedup hoặc toàn bộ input Security Audit stream.
- Trước buổi demo, xác nhận build, tài khoản/dữ liệu thử và baseline với Chính/Hoà. Chỉ thực hiện1 lượt truy cập chéo đã thống nhất và1 đối chứng chủ sở hữu; không cố lặp yêu cầu để tạo cảnh báo. Hoà xác nhận trạng thái R2 theo log thực tế.
- Log chi tiết: `requests_20261203.txt`. Ảnh đã cắt bỏ thanh địa chỉ, Console và mục General có IP.

## 3. Audit correlation và Alert R2 (Hoà/Chính, tối 03/12)
Nguồn: Chính trích Audit JSONL/Alert từ runtime lab lúc 13:06:51 UTC ngày 03/12 (chỉ đọc, không chạy lại test); Hoà đối chiếu. Runtime SHA `0996a9247062f3677b5410cfa08fa921efc52c25`. Chi tiết: `audit_r2_20261203.txt` (bản tóm tắt Hoà gửi, không phải nguyên dòng JSONL; đã bỏ email/IP/token/user id).

| Kiểm tra | Dữ liệu | Kết quả |
|---|---|---|
| Audit correlation | X-Request-Id `b9dd0a8b9fb3e3683b91e3f86268fd46` (12:57:55) ↔ audit `2026-12-03T05:57:55.73Z`, AUTHZ_DENIED, VIEW_TICKET, role EMPLOYEE, HTTP 404, outcome DENIED, `correlation_id` trùng | **MATCH 1/1** |
| Alert R2 | `R2_UNAUTHORIZED_TICKET_ACCESS`, MEDIUM, `detected_at` `2026-12-03T05:59:23Z` (12:59:23 giờ VN), `event_count` 3, status DETECTED | **DETECTED** |

**Kết luận theo đối chiếu Hoà/Chính:** audit correlation MATCH/PASS 1/1 và R2 DETECTED trong phạm vi lượt tập dượt SEC-DEMO-01. Người review đối chiếu được request ID/thời gian/status với ảnh và log HTTP gốc đã review ởPR86; các trường audit/alert dựa trên bản tóm tắt chủ kỹ thuật cung cấp, chưa phải một lượt review độc lập JSONL gốc.

Giới hạn:
- Correlation phía client chỉ xác minh 1 request (12:57:55). Lần mở lại khoảng 12:59 không lưu request ID nên không đối chiếu được với log trình duyệt. Bổ sung 04/12 ở §3.1.
- Alert không mang request ID; R2 chỉ đối chiếu theo rule, thời điểm và 3 sự kiện AUTHZ_DENIED liên quan.
- Đây là controlled test của Khánh thuộc T7-02, không phải sự cố bảo mật thực tế.
- Không mở rộng thành nghiệm thu IA-HD04/05: SEC-TC-HD-02/04 vẫn PARTIAL, R-01 vẫn OPEN, BUG-HD-012 vẫn High/Open.
- Dữ liệu này mô tả lượt lúc12:57–12:59; mốc trích20:06:51 do Chính ghi nhận. Không dùng làm bằng chứng runtime ổn định sau sự kiện restart20:07 hoặc cấp Go cho SEC-DEMO-02/T7-03. Lượt chính SEC-DEMO-02 vẫn No-Go/NOT RUN theo thông báo của Hoà, chờ baseline mới và xác nhận preflight riêng.

### 3.1. Bổ sung 04/12 – đủ 3 sự kiện audit
Nguồn: Chính tra audit trên lab ngày 04/12 cho ticket HD-2026-0008 (chỉ đọc, đã che IP); Hoà đối chiếu khi có log nguồn. Chi tiết: `audit_r2_20261203.txt` mục 3.

| Giờ VN (UTC) | Event | correlation_id | Đối chiếu phía Khánh |
|---|---|---|---|
| 12:57:41 (05:57:41Z) | AUTHZ_DENIED, VIEW_TICKET, HTTP 404, actor 1 (Employee) | `3e5ebecf62b0fab1a16fe46917042394` | Lần mở đầu; Network chưa lưu ID |
| 12:57:55 (05:57:55Z) | như trên | `b9dd0a8b9fb3e3683b91e3f86268fd46` | **Khớp** X-Request-Id đã chụp (MATCH 1/1 ở §3) |
| 12:59:23 (05:59:23Z) | như trên | `724bdd1deed0e91c621c883925308cd5` | Lần mở lại để chụp status 404; Network không lưu ID |

Nhận xét:
- Tóm tắt phía server báo 3 sự kiện với 3 `correlation_id` khác nhau, phù hợp 3 giao dịch. Hai dòng lúc12:57 cách nhau14 giây, phù hợp lời thuật thao tác mở rồi tải lại. Reviewer chưa mở JSONL gốc; chỉ1/3 có ID trình duyệt đối chứng, không nâng thành3/3 HTTP/audit correlation đã kiểm độc lập.
- Theo code main (`TicketService.getTicketDetail`, chỉ được gọi từ `GET /api/v1/tickets/{id}`), mỗi request ghi đúng 1 dòng VIEW_TICKET. Lab chạy bản build production nên không có hiện tượng React StrictMode gọi API 2 lần như trên dev.
- Sự kiện thứ 3 lúc 05:59:23Z trùng `detected_at` của alert R2 (§3): R2 bật đúng khi đạt sự kiện thứ 3 trong cửa sổ 5 phút.

Giới hạn bổ sung:
- Correlation với request ID phía trình duyệt vẫn chỉ 1/3 (12:57:55). Hai `correlation_id` còn lại lấy từ audit, chưa có log trình duyệt đối chứng.
- Chưa có access log gateway03/12 trong gói đối chiếu. Chính báo mốc log29/11 lúc09:50; mốc này không chứng minh ngày03/12 đã mất log hoặc log chỉ kết thúc ở29/11. Retention30 ngày, rotation và archive coverage chưa xác minh (PR105); giữ SEC-TC-HD-04 PARTIAL/R-01 OPEN.

## Giới hạn review ngày03/12

Request path trong bảng được rút gọn sau API prefix `/api/v1`; URL trang chi tiết là route frontend `/tickets/...`. Request ID403/200 search và404 IDOR có ảnh response header tương ứng; request ID của đối chứng chủ sở hữu200 theo log Khánh ghi, ảnh Network xác nhận status200. Build/image do người triển khai/người chạy ghi nhận, không phải build attestation độc lập. Không có lượt VM hoặc demo mới do reviewer chạy.

Ảnh header API search200 và IDOR404 vẫn cho thấy2 dòng X-Content-Type-Options:nosniff; header403 search chỉ1 dòng. Giữ finding header lặp Open theo route/status; kết quả1 dòng ởGET `/` Chính đã báo không đại diện mọi endpoint. Finding này không phủ nhận retest UX WAF-10, không tự đổi BUG-HD-011 HSTS hoặc các trạng thái TLS/SEC02/04/R01/BUG012.

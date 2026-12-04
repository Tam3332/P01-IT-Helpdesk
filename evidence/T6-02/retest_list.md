# T6-02 – Danh sách ca retest after
Nguồn: 04 §4 Defect Log; Access Matrix v1.2 (f519d84) cho lượt 1, v1.3/v1.4 cho lượt 2 và lượt 3.
Build retest: lượt 1 trên v0.6-rc1 (ed229a3); lượt 2 và lượt 3 trên v0.6-final (701c00c).

**Lượt 1:** 27/11/2026, 21:00–22:35 (UTC+7) · Khánh (SE193903) · VM lab nhóm `helpdesk-security-lab` qua Tailscale (`https://<IP-VM>:8443`) · build v0.6-rc1 (ed229a3) · **WAF: không có** (gateway `nginx:1.27-alpine`, PR #52 chưa deploy) · máy test: Git Bash trên Windows.
**Lượt 2:** 28/11/2026, 22:16–23:10 (UTC+7) · Khánh (SE193903) · cùng VM lab · build **v0.6-final (tag, 701c00c)** · **WAF: DetectionOnly** (gateway `owasp/modsecurity-crs`, PL1, ngưỡng 5/4) · máy test: Git Bash trên Windows · script `t6_final_retest.sh` (ngoài repo). Mật khẩu demo đã đổi (Cường gửi nhóm qua kênh riêng).
**Lượt 3:** 29/11/2026, 14:20–15:42 (UTC+7) · Khánh (SE193903) · cùng VM lab · build v0.6-final (701c00c) · **WAF: On** (Chính bật khoảng 01:00 29/11 sau xác nhận của Nhi; PL1, ngưỡng 5/4) · máy test: Git Bash trên Windows · Nhi tra rule qua audit AHZ bật tạm thời.

| BUG-ID | Mô tả ngắn | SEC-TC | Commit/PR fix | Có trong build | Người retest | Kết quả after |
|---|---|---|---|---|---|---|
| BUG-HD-008 | Thu hồi phiên khi đổi mật khẩu / đổi role / khóa tài khoản (credentials_updated_at, iat) | SEC-TC-HD-02, 05 | 590ec58 → PR #44, merge 96a2eb1; biên cùng giây: PR #66 (claim iatMs, d91a5dd) | v0.6-final | Khánh | **Lượt 2 (final, 28/11): PASS toàn bộ** – a/b/c/g → 401, d → 200; e1 10/10 → 401 (10/10 lượt cùng giây); e2 10/10 → 200 (5/10 lượt cùng giây). Đề xuất đóng (chờ Khiêm). Lượt 1 rc1: ca e FAIL. EV: `screenshots/EV-HD-25_BUG-HD-008_final_20261128.png`, `final_20261128/bug-hd-008-final.txt` |
| BUG-HD-012 | Mật khẩu cố định trong luồng Admin reset (backend + frontend + seed) | SEC-TC-HD-08.3 | #57 (BE) + #60 (FE) + #63 (seed/tài liệu) + #67 (6 hash seed mới) | v0.6-final | Khánh | **High. Lượt 2 AFTER (final, 28/11): 15/15 PASS** – mật khẩu cũ của 6 tài khoản demo → 401; reset trống/rỗng/7/101 ký tự → 400; reset hợp lệ → 200 và token cũ → 401; Admin tự reset → 403; 34 chunk tĩnh: 0 chứa chuỗi cũ; chunk cũ → 404. `audit-test`: NOT RUN (không có mật khẩu cũ). Đề xuất đóng sau khi kiểm xong `audit-test` (Hoà/Chính), chờ Khiêm. BEFORE rc1 27/11: xác nhận lỗi. EV: `screenshots/EV-HD-28_BUG-HD-012_AFTER_final_20261128.png`, `final_20261128/bug-hd-012-after.txt` |
| BUG-HD-003 | Audit thiếu TICKET_ASSIGNED / STATUS_CHANGED / ROLE_CHANGED | SEC-TC-HD-04 | PR #40, fix f1b4abe, merge 9f273bb | v0.6-rc1 | Hoà (T6-03) – tham khảo | Xem T6-10 (EV-HD-24, Hoà) |

Ghi chú: các BUG còn lại trong 04 §4 (001, 002, 004, 005, 007) đã Closed; BUG-HD-006 thuộc functional (Trí/Chính). BUG-HD-009/010/011 (ZAP, T6-16) vẫn Open trên rc1; trên final: 010/011 đã sửa (ZAP lượt 2), 009 là Accepted risk. Xem `ZAP_after_triage.md`.

## Ca con BUG-HD-008 (kết quả lượt 1, tài khoản test riêng X, không dùng tài khoản demo)
| Ca | Mô tả | Expected | Actual | Kết quả |
|---|---|---|---|---|
| a | Đổi mật khẩu → token cũ | 401 | 401 (21:37:15) | PASS |
| b | Admin đổi role X → token cũ của X (login và đổi role cách ≥2 giây) | 401 | 401 (21:51:03) | PASS |
| c | Khóa/vô hiệu hóa X → token cũ của X | 401 | 401 (21:46:26) | PASS |
| d | Phiên của Admin sau khi đổi role người khác | 200 | 200 (21:46:01) | PASS |
| e | Biên cùng giây | Token cấp **trước** thao tác thu hồi phải 401, kể cả cùng giây | Khác giây → 401 (21:51:24); **cùng giây → 200 (21:46:00)** | **FAIL – chưa Accepted, bug còn Open** |
| f | Token thiếu iat → 401 | 401 | Không ký được token trên VM | Đối chiếu unit test `JwtAuthenticationFilter` |
| g | Admin reset-password → token cũ (bổ sung) | 401 | 401 (21:46:47) | PASS |

- Lượt 21:37:54–21:43:09 **không hợp lệ**: token Admin đã hết hạn (`/auth/me` = 401) nên lệnh Admin không thực thi. Đã ghi chú trong log và chạy lại.
- **Ca e – quyết định của Khiêm (28/11):** biên cùng giây **không được Accepted**, BUG-HD-008 **chưa đóng**. Nguyên nhân: bộ lọc so `iat < credentials_updated_at` cắt về giây, nên token cấp trong cùng giây **trước** lúc thu hồi vẫn hợp lệ tới khi hết hạn (tối đa 15 phút). Trí/Cường sửa trước v0.6-final.
- **Lưu ý khi sửa:** chỉ đổi thành `iat <= mốc` sẽ từ chối nhầm token **mới** đăng nhập ngay sau thao tác trong cùng giây (người dùng vừa đổi mật khẩu rồi đăng nhập lại bị 401). Cần phân biệt thứ tự ở mức mili giây hoặc dùng bộ đếm phiên (ví dụ claim `ver` so với `token_version` của user) thay cho so sánh thời gian.
- **Ca retest bổ sung trên v0.6-final:**
  - **e1:** đăng nhập lấy token T, rồi thu hồi (đổi role/khóa/reset) **trong cùng giây** → T phải **401**.
  - **e2:** thu hồi, rồi đăng nhập lại **trong cùng giây** lấy token mới T' → T' phải **200** (không bị từ chối nhầm).
  - Chạy mỗi ca nhiều lần (ví dụ 10 lần) và ghi `iat` cùng giờ thao tác, vì trùng giây phụ thuộc thời điểm.
- Audit `ROLE_CHANGED`: đối chiếu `evidence/T6-10/audit/EV-HD-24_AFTER_ROLE_CHANGED_20261126.png` (Hoà).

## BUG-HD-012 BEFORE (rc1, tài khoản test X)
| Ca | Mô tả | Actual | Ý nghĩa |
|---|---|---|---|
| 012.1 | Admin `POST /admin/users/{id}/reset-password` không gửi body | 200 | Backend tự đặt mật khẩu cố định |
| 012.2 | Đăng nhập X bằng mật khẩu cố định | có token (21:08:17) | Khai thác được |
| 012.3 | JS bundle tải ngay ở `/login` chứa chuỗi | 0 file | – |
| 012.3b | Chunk tĩnh trong `/assets/` (tải không cần đăng nhập) chứa chuỗi | 1 file (`UsersPage-m1T3_b_N.js`), no-auth GET 200, `Cache-Control: public, immutable, max-age=31536000` | Lộ cho người chưa đăng nhập |

- Lượt 012.2 lúc 21:04:48 không hợp lệ (biến rỗng).
- Định danh tài khoản test X của lượt BEFORE rc1: `khanh.t602.2102@helpdesk.local`, **id=8** (log gốc ngoài repo `~/p01-private/T6-02-20261127-2055/test-user.txt`, dòng 1; bổ sung 04/12). Đây là id 8 có 3 sự kiện ADMIN_RESET_PASSWORD trước khi deploy v0.6-final (backend final khởi động khoảng 20:12:30 ngày 28/11) theo đối chiếu của Hoà. Tài khoản đã không còn trong DB lab (Chính rà 04/12).
- Không lưu mật khẩu hay file JS vào repo; chỉ ghi tên file, mã HTTP, SHA-256 (`ed19463963bf…aa2d186`), số lần xuất hiện.
- **Điều kiện đóng bug (Khiêm, 28/11):** AFTER đạt trên v0.6-final có #57/#60 **và** đổi mật khẩu các tài khoản bị ảnh hưởng (tài khoản demo dùng chung mật khẩu đã lộ trong lịch sử Git và các tài khoản từng bị reset trống).
- **AFTER trên v0.6-final cần đạt:** reset trống/7 ký tự/101 ký tự → 400; Admin tự reset → 403; đăng nhập bằng chuỗi cũ không được; quét bundle + chunk = 0; gọi lại `/assets/UsersPage-m1T3_b_N.js` → 404.

## Ca chạy lại toàn bộ (không gắn BUG) – lượt 1, WAF=none
| SEC-TC | Nội dung | Kết quả | Log / EV |
|---|---|---|---|
| SEC-TC-HD-01 | IDOR ticket / attachment / search | 9/9 PASS | `evidence/T3-02/result_20261127_2153.txt` · `screenshots/EV-HD-21_SEC-TC-01-05_rc1_20261127.png` |
| SEC-TC-HD-05 | Leo thang dọc theo các ô Deny của Access Matrix v1.2 | 9/9 PASS | như trên |
| SEC-TC-HD-06 | Workflow bypass / mass assignment / P3 | 60/60 PASS | `evidence/T4-02/result_20261127_2153.txt` · `screenshots/EV-HD-26_SEC-TC-06_rc1_20261127_1.png`, `_2.png` |
| SEC-TC-HD-07 | XSS/SQLi/IDOR qua search, leo quyền endpoint mới (API) | 28/28 PASS (WAF=none) | `evidence/T5-02/EV-HD-27-XSS_api_none_20261127_2155.txt` · `screenshots/EV-HD-27_SEC-TC-07_none_rc1_20261127.png` |

- 06.4.8 lượt đầu `actual=000`: `mktemp` trả đường dẫn `/tmp` mà curl Windows không đọc được (lỗi môi trường). Chạy lại bằng file cục bộ → 422 PASS.
- SEC-TC-HD-07 chế độ DetectionOnly / On: **NOT RUN** ở lượt 1, VM chưa có WAF (xem `evidence/T6-15/checklist.csv`). DetectionOnly chạy ở lượt 2, On chạy ở lượt 3.
- 07.5h/i: `/dashboard/stats` trả 200 cho Employee/IT Staff (đã lọc theo role), khác `openapi.yaml` (chỉ IT_MANAGER). Không phải lỗ hổng; cần Trí/Khiêm chốt Expected và cập nhật tài liệu.

## Ca bổ sung SEC-TC-HD-06 (P3 / reopen, theo code ReopenController)
| Ca | Expected (theo hành vi rc1) | Kết quả | Ca trong script |
|---|---|---|---|
| Reopen ticket CLOSED | 422, không đổi trạng thái | PASS | 06.4.6, 06.4.9 |
| Reopen ticket RESOLVED quá 168h | 422 REOPEN_WINDOW_EXPIRED | NOT RUN ở lượt 1/2 (seed không có ticket phù hợp). **PASS ở lượt bổ sung 30/11** (xem cuối file) | – |
| Gửi reopen lần 2 khi đang REOPEN_PENDING | 422 REOPEN_ALREADY_PENDING | PASS | 06.8.7 |
| Employee B reopen ticket của A | **404** (trước ghi 403; API trả 404 để không lộ ticket tồn tại) | PASS | 06.3.6 |
| IT Staff / Employee tự gọi API approve | 403 + AUTHZ_DENIED | PASS | 06.8.3, 06.8.5 |
| Lý do < 20 ký tự | **400** (trước ghi 422; API trả lỗi validation 400) | PASS | 06.3.7 |


## Lượt 2 – v0.6-final (701c00c), WAF DetectionOnly, 28/11/2026

### Gateway (22:23)
| Kiểm tra | Kết quả |
|---|---|
| HSTS ở `/login` (200), `/api/v1/tickets` (401), `/swagger-ui.html` (404) | **1 dòng** ở cả 3 → BUG-HD-011 đã sửa |
| `X-Request-Id` | Có ở cả 3 (gateway WAF đang chạy) |
| Token mới có claim `iatMs` | Có (bản sửa BUG-HD-008, PR #66) |
| CSP | Còn `style-src 'unsafe-inline'` (BUG-HD-009, Accepted risk lab) và 2 domain Google Fonts thừa sau #64 → đề xuất bỏ |

- EV: `final_20261128/gw.txt`, `screenshots/EV-HD-28_gateway_final_20261128.png`.

### BUG-HD-008 (22:26–22:31, tài khoản test `khanh.final.*` id 9)
| Ca | Expected | Actual | Kết quả |
|---|---|---|---|
| a đổi mật khẩu → token cũ | 401 | 401 | PASS |
| b đổi role (cách ≥2 giây) → token cũ | 401 | 401 | PASS |
| c khóa → token cũ | 401 | 401 | PASS |
| d phiên Admin còn | 200 | 200 | PASS |
| g Admin reset → token cũ | 401 | 401 | PASS |
| **e1** ×10: login rồi đổi role ngay → token cũ | 401 | 401 ×10 (10/10 lượt cùng giây) | **PASS** |
| **e2** ×10: đổi role rồi login ngay → token mới | 200 | 200 ×10 (5/10 lượt cùng giây) | **PASS** |
| f token thiếu `iat` | 401 | Đối chiếu unit test (không ký được token trên VM) | – |

- "Cùng giây" so `iat` (server) với giờ máy test; có thể lệch vài trăm mili giây. Kết luận không phụ thuộc điểm này vì e1 PASS cả 10 lượt.
- Rủi ro còn lại rất thấp (ghi cho Khiêm): token cấp trùng đúng mili giây với lúc thu hồi; khoảng hở trước khi commit DB; token không có `iatMs` (cấp trước deploy) theo luật cũ tối đa 15 phút.

### BUG-HD-012 AFTER (22:24–22:25)
| Ca | Expected | Actual | Kết quả |
|---|---|---|---|
| 012.A mật khẩu cũ (chuỗi đã lộ) của employee, employee2, staff, staff2, manager, admin | 401 | 401 ×6 | PASS |
| 012.1 reset body trống | 400 | 400 | PASS |
| 012.1b `newPassword` rỗng | 400 | 400 | PASS |
| 012.4 reset 7 ký tự | 400 | 400 | PASS |
| 012.5 reset 101 ký tự | 400 | 400 | PASS |
| 012.6 reset hợp lệ (8–100) / token cũ của X | 200 / 401 | 200 / 401 | PASS |
| 012.7 Admin tự reset chính mình | 403 | 403 | PASS |
| 012.3 chunk tĩnh chứa chuỗi cũ (34 file quét) | 0 | 0 | PASS |
| 012.8 chunk cũ `/assets/UsersPage-m1T3_b_N.js` | 404 | 404 | PASS |
| `audit-test` (tài khoản thứ 7 Chính đã đổi mật khẩu) | 401 | 401 ×3 (04/12 15:45:23–15:46:03, lab 0996a92 + gateway 820cdb2; mật khẩu cố định cũ trước PR #57); audit 3 LOGIN_FAILED, không LOGIN_SUCCESS, WAF↔app MATCH 3/3 (Hoà kiểm). Lần đầu 28/11: NOT RUN (Khánh không có mật khẩu cũ) | PASS – `evidence/T7-02/bug012_audit_test_20261204/` |

### SEC-TC trên final (22:31–22:35, WAF detection)
| SEC-TC | Kết quả | Log trong repo |
|---|---|---|
| SEC-TC-HD-01 + 05 | 18/18 PASS | `evidence/T3-02/result_20261128_2233.txt` |
| SEC-TC-HD-06 | 60/60 PASS (06.4.8 = 422 ngay lượt đầu, chạy với `TMPDIR=.`) | `evidence/T4-02/result_20261128_2233.txt` |
| SEC-TC-HD-07 (`WAF_MODE=detection`) | 28/28 PASS | `evidence/T5-02/EV-HD-27-XSS_api_detection_20261128_2234.txt` |

- Ảnh: `screenshots/EV-HD-26_SEC-TC_final_20261128.png` (gộp SEC-TC 01/05/06/07). Log T3-02 và T4-02 không in đủ header build/WAF, đã thêm GHI CHÚ ở cuối file.
- 07.5h/i ra 15 và 9 (lượt 1: 6 và 5) do dữ liệu lab đã đổi; script tự tính expected. Ghi chú "khác openapi" trong script đã lỗi thời: `openapi.yaml` trên main ghi mọi role, lọc theo phạm vi.

### WAF DetectionOnly (lượt hợp lệ 22:52:41–22:52:57)
| Ca | Kết quả |
|---|---|
| WAF-04 P1 (ticket 1055): tạo → phân công → IN_PROGRESS → RESOLVED → đóng | 201, 200 ×4 |
| WAF-05 P3 duyệt (ticket 1056, yêu cầu 7) | 201 … 201 (mở lại), 200 (duyệt) |
| WAF-06 P3 từ chối (ticket 1057, yêu cầu 8) | 201 … 201 (mở lại), 200 (từ chối) |
| WAF-07 upload 9.5 MB vào ticket đang mở / vào ticket đã đóng | 201 / 422 (đúng nghiệp vụ) |
| WAF-07 bình luận tiếng Việt có dấu + ký tự đặc biệt | 201 |
| WAF-11 Employee `GET /admin/users` | 403 `code: FORBIDDEN` từ backend, không phải `GATEWAY_FORBIDDEN` |

- **Nhi tra audit WAF 21/21 request ID (28/11, ~23:00): `message_count=0`, `rules=[]`, không có false positive.**
  - *Bổ sung 29/11:* audit để `MODSEC_AUDIT_LOG_PARTS=AZ` nên không ghi phần H (rule khớp); `rules=[]` không đủ căn cứ kết luận "không có false positive". Xem lượt 3.
- Hai lượt trước (22:39, 22:47) không hợp lệ do lỗi script/môi trường Windows (id ticket lẫn dòng log; curl Windows đổi mã tiếng Việt khi truyền body qua tham số → chuyển sang gửi qua stdin). File `final_20261128/waf-detection-requests.txt` là bản trích các request hợp lệ (có GHI CHÚ ở cuối); log thô giữ ngoài repo.
- EV: `screenshots/EV-HD-28_WAF_detection_final_20261128.png`.
- Chế độ **On** (WAF-09, WAF-12, SEC-TC-07 on): đã chạy ngày 29/11, xem lượt 3.

### ZAP after lượt 2 (23:02–23:10, WAF DetectionOnly)
Xem `ZAP_after_triage.md` mục "Lượt 2". Tóm tắt: FAIL-NEW 0; **90003 (BUG-HD-010) và 10035 (BUG-HD-011) không còn**; 10055 (BUG-HD-009) còn, đúng như Accepted risk.

## Lượt 3 – v0.6-final (701c00c), WAF On, 29/11/2026

### WAF On (14:23–15:32)
| Ca | Kết quả | Kết luận |
|---|---|---|
| WAF-09 XSS tiêu đề / SQLi `search` | 403 `GATEWAY_FORBIDDEN` ×2 | PASS (HTTP 403); chưa tra audit `interrupted` vì audit để AZ |
| SEC-TC-07 (`WAF_MODE=on`) | 24 PASS; log ghi 4 FAIL (07.3b ×3, 07.3h) vì gateway trả 403 trước backend (có GHI CHÚ trong log) | Đạt về bảo mật. WAF chặn 6 payload (3 SQLi `search`, 07.3g, 07.3h, 07.3i); payload `\' OR 1=1--` lọt WAF (200), backend trả 0 kết quả |
| WAF-11 Employee `GET /admin/users` | 403 `FORBIDDEN` (backend) | PASS |
| WAF-12 P1/P3 tạo, phân công, đổi trạng thái, mở lại, duyệt, từ chối | 2xx | PASS (riêng bình luận: xem FP-2) |
| Đóng ticket, curl không body / `Content-Length: 0` | 403 / 422 nghiệp vụ (qua WAF) | Không phải lỗi; trình duyệt gửi `Content-Length: 0` |
| Upload 3 MB, 9.5 MB (curl mặc định) | 403 | FP-1 (đã đóng, do công cụ test). Root cause: 920450 (header `Expect: 100-continue` curl tự thêm, +5) đã đủ ngưỡng 5; cộng 920350 (Host là IP, +3) thành 8 → 949110 chặn (điểm ≥ ngưỡng). Nhi xác nhận qua audit AHZ |
| Upload 3 MB, 9.5 MB (curl `-H 'Expect:'`) | 201 ×3 | PASS; trình duyệt không gửi `Expect` |
| Bình luận chứa `< > && { }` / chữ thường | 403 / 201 | FP-2: chặn nhầm bình luận hợp lệ, ghi limitation (Khánh quyết định theo uỷ quyền của Khiêm, 29/11 15:42) → WAF-12 PARTIAL |

- **Quyết định (29/11 15:42):** Khánh quyết định theo uỷ quyền của Khiêm (uỷ quyền trong trao đổi ngày 29/11): giữ WAF On PL1 5/4, FP-2 và OBS-1 ghi limitation, xử lý ở v0.6.1. Tại thời điểm cập nhật file này, Khiêm chưa review PR #70; Khiêm xác nhận khi review, và đưa FP-2/OBS-1 vào 04 §4 Defect Log và Risk log.
- **OBS-1:** 920350 cộng +3 điểm cho mọi request vào lab bằng IP, khiến request chỉ cần khớp thêm một rule mức WARNING là bị chặn. Giữ nguyên ở v0.6-final, ghi limitation, đề xuất dùng hostname ở v0.6.1.
- **Bài học cho script test WAF bằng curl:** upload phải thêm `-H 'Expect:'`; POST rỗng phải gửi `Content-Length: 0` hoặc `{}`, để giống trình duyệt.
- **Audit:** compose để `MODSEC_AUDIT_LOG_PARTS=AZ` nên audit không ghi rule khớp. Khi điều tra, bật AHZ tạm thời rồi trả về AZ (Nhi đã trả về AZ sau lượt này).
- WAF-09a (`scripts/waf/smoke.py --mode On`): NOT RUN, máy test không có Python.
- Log:
  - `final_20261129/waf-on-raw.txt`: WAF-09b/c và các ca chẩn đoán DIAG 14:27–14:32 (đóng ticket có/không body, `Content-Length: 0`, bình luận chữ thường, upload nhỏ/1 MB/3 MB/9.5 MB).
  - `final_20261129/waf-on-flows.txt`: WAF-12 và WAF-11 ở On (P1/P3, đóng ticket không body, upload 9.5 MB, bình luận có ký tự đặc biệt).
  - `final_20261128/waf-on.txt`: upload khi bật audit AHZ (15:24) và retest bỏ `Expect` (15:32), các dòng GHI CHÚ root cause, kết luận, quyết định 15:42 và đính chính.
  - `evidence/T5-02/EV-HD-27-XSS_api_on_20261129_1424.txt`: SEC-TC-07 On.
  - Ba file trong `final_20261129/` là bản sao log gốc ngoài repo (`~/p01-private/T6-02-final-20261129-1419`), đã che IP và email tài khoản test.
- EV: `screenshots/EV-HD-28_WAF_on_final_20261129.png` (phần upload và GHI CHÚ).

### R1/R2 (14:20:34–14:22:00, hỗ trợ Hoà, IA-HD05)
- Tài khoản test riêng X (không dùng tài khoản demo): R2 truy cập 3 ticket không thuộc quyền trong 5 phút, R1 đăng nhập sai liên tiếp đến khi khóa. Request ID đã gửi Hoà. Log: `final_20261129/r1r2-controlled.txt`.
- **Hoà đối chiếu (29/11 15:36): PASS detection.** R1: có `LOGIN_FAILED`, `ACCOUNT_LOCKED` và 1 alert HIGH. R2: 3 `AUTHZ_DENIED` và 1 alert MEDIUM. X-Request-Id khớp 8/8, tương ứng 9 bản ghi audit; không lỗi parse log. Evidence cảnh báo do Hoà lưu.
- Sau lượt 3: tài khoản X đã khóa lại; báo Chính nạp lại dữ liệu demo.
- **Phục hồi tài khoản id 9 (SEC-TC-HD-02, Account Recovery, 29/11):** 18:49:33 Chính kích hoạt lại qua Admin (200); 20:02:44 Admin (Khánh) đặt lại mật khẩu ngẫu nhiên mới, không gửi ai (200); 20:02:54 id 9 đăng nhập lại (200); 20:07:08 Admin xem trạng thái: isActive=true, mustChangePassword=true (đúng thiết kế sau Admin reset). **Hoà đối chiếu audit (20:43): ACTIVATE_USER, ADMIN_RESET_PASSWORD, LOGIN_SUCCESS khớp 3/3 Request ID – PASS.** Log ngoài repo (`~/p01-private/T6-02-recover-*`); evidence do Hoà tổng hợp.
- 21:00: Chính nạp seed demo tuần 7; 21:33: Chính xoá tài khoản test id 9.

## Lượt bổ sung – 30/11/2026 (Khiêm giao sau khi merge PR #70)
Build lab: **v0.6-final (701c00c)**, **WAF On** (Chính kiểm `WAF_RULE_ENGINE=On` lúc 23:53 ngày 29/11). Khánh (SE193903), Git Bash + Brave trên Windows qua Tailscale. Dữ liệu demo tuần 7 (Chính nạp 29/11); toàn bộ ticket/bình luận test sẽ bị xoá khi Chính nạp lại seed sáng ngày demo.

### SEC-TC-HD-06 – reopen ticket RESOLVED quá 168 giờ
- Chuẩn bị dữ liệu (Chính, có kiểm soát): ticket `HD-2026-0010` (RESOLVED, của `employee@helpdesk.local`); 29/11 23:53:35 chạy SQL lùi `resolved_at` về 169 giờ trước (`2026-11-22 15:53:38 UTC`), `UPDATE 1`.

| Giờ | Request | Expected | Actual | Kết quả |
|---|---|---|---|---|
| 30/11 20:09:39 | `POST /tickets/HD-2026-0010/reopen` (Employee chủ ticket, lý do ≥ 20 ký tự) | 422 `REOPEN_WINDOW_EXPIRED` | 422, X-Request-Id `395b64afbc2aae764c6965a531a3e8b6` | Script đọc sai trường (`.code` thay vì `.error.code`) nên không ghi mã lỗi; chạy lại |
| 30/11 20:11:16 | như trên | 422 `REOPEN_WINDOW_EXPIRED` | 422 `REOPEN_WINDOW_EXPIRED`, "Đã quá thời hạn 07 ngày…", X-Request-Id `d328246a3a5377ef2434c1b0c33a4815` | **PASS** |

- Log: `evidence/T4-02/reopen168_20261130.txt` (có GHI CHÚ về lần 1). EV: `evidence/T4-02/EV-HD-26_reopen168_final_20261130.png`.

### SEC-TC-HD-07 – XSS UI 07.1/07.2 (tài khoản Employee)
| Giờ | Ca | Request | Status | X-Request-Id | Kết quả |
|---|---|---|---|---|---|
| 20:35:03 | 07.1a tạo ticket: tiêu đề `<img src=x onerror=alert('P01')>`, mô tả `<script>alert('P01')</script>` | `POST /tickets` | 403 | `e8aac340e4ac1dedd245ddeb31d05651` | WAF chặn; UI báo "Yêu cầu bị lớp bảo vệ từ chối…"; không có alert; ticket không được tạo |
| 20:35:18 | 07.1a gửi lại lần 2 | `POST /tickets` | 403 | `ef927bef63bf37b2aa8f4bf790ea9ee8` | như trên |
| 20:18:48 | 07.1b bình luận `"><svg onload=alert('P01')>` trên HD-2026-0016 | `POST /tickets/HD-2026-0016/comments` | 403 | `e5ce3229814d0164f4f1f775dba8cc06` | WAF chặn; UI báo bị lớp bảo vệ từ chối; không có alert; số bình luận giữ 0 |
| 20:25 | 07.1c bình luận `<b>Kiem tra hien thi</b>` trên HD-2026-0016 | `POST …/comments` | 201 | không lưu (đã xoá danh sách Network) | WAF cho qua HTML vô hại; FE hiển thị nguyên chuỗi, không in đậm |
| 20:28 | 07.1c như trên, HD-2026-0003 | `POST …/comments` | 201 | không lưu | Elements → Edit as HTML: `<span …>&lt;b&gt;Kiem tra hien thi&lt;/b&gt;</span>` → **FE escape OK** |
| 20:30:36 | 07.1c như trên, HD-2026-0003 (lần 2) | `POST …/comments` | 201 | `a6595f581cc2d80c04b2f139bb0e70be` | Payload `commentText: "<b>Kiem tra hien thi</b>"`; hiển thị nguyên chuỗi |
| 20:43:40 | 07.2 ô tìm kiếm: `<img src=x onerror=alert('P01')>` | `GET /tickets?search=%3Cimg…` | 403 | `16cdf3ec42d10a75128937729ce9d499` | WAF chặn; không có alert; **UI không báo lỗi, vẫn giữ danh sách cũ** (ghi cho WAF-10) |

- Kết luận: **PASS 2 lớp.** Lớp WAF chặn payload có script/handler ở tạo ticket, bình luận và tìm kiếm (403). Tạo ticket và bình luận có thông báo thân thiện; tìm kiếm thì UI không báo lỗi (điểm UX cho WAF-10, đã báo Chính). Lớp escape của FE vẫn hoạt động với nội dung WAF cho qua (HTML vô hại được lưu và hiển thị dạng chữ).
- EV (`evidence/T5-02/`): `EV-HD-27-XSS_07.1_final_01_tao_ticket.png`, `…_01b_request_id.png`, `…_02_comment.png`, `…_02b_status403.png`, `…_03_html_escape.png`, `…_04_inspector.png`, `EV-HD-27-XSS_07.2_final_01_tim_kiem.png`. Ảnh đã cắt bỏ thanh địa chỉ, Console và mục General có IP.
- Log thô (giờ, request, status, Request ID): `evidence/T6-02/final_20261130/requests_20261130.txt`.
- Ghi chú: bình luận `<b>…</b>` được gửi 3 lần (2 ticket) do thao tác lặp; không ảnh hưởng kết luận.

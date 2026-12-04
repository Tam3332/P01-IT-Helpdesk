# Kết quả kiểm thử API các ca biên & điều kiện lẻ trên VM lab (04/12/2026)

- **Thời điểm chạy:** `2026-12-04 15:08` (`TC-HD-05.06` Admin API) và `2026-12-04 15:17 – 15:19` (`48/48` ca biên API) (`UTC+7`)
- **Môi trường đích:** VM lab `https://<IP-VM>:8443/api/v1` (qua Nginx + WAF)
- **Build kiểm thử:** Ứng dụng nhánh `main` bản B **`0996a92`** (`v0.6.1` + PR #79); **gateway sau PR #102** (PR #102 thu hẹp CSP BUG-HD-009 merge lúc `14:52`).
- **Kết quả:** **42 / 48 ca trong script + `TC-HD-05.06` khớp hành vi HTTP kỳ vọng (26 ca thuần HTTP khớp toàn phần + 17 ca khớp phần HTTP, giữ audit/DB/FE từ dev); 6 ca còn lại có lệch kỳ vọng/WAF hoặc là ca thuần audit nên giữ `PASS (dev)` trong `04 §2` (ghi chú đối chiếu bên dưới).**
- **Dữ liệu test tạo trên lab:**
  - Script tạo 2 ticket tiêu đề `[Edge] Mass assignment test`: **`HD-2026-0022`** (lượt chạy thử lần 1 lúc `15:14`) và **`HD-2026-0023`** (lượt chạy chính thức lúc `15:17`), kèm tệp đính kèm và bình luận kiểm thử trên ticket đó.
  - Tài khoản `employee2@helpdesk.local` (tắt tạm ở `TC-HD-01.05`) và danh mục test (tắt tạm ở `TC-HD-03.03`) đều đã được script khôi phục trạng thái hoạt động (`active = true`) ngay sau khi kiểm xong.
- **Lưu ý phạm vi:** Lượt chạy xác minh hành vi HTTP/API trên VM lab; với 17 ca có kỳ vọng kiểm tra `audit_events.jsonl`, CSDL hoặc FE (`04.01, 04.03, 04.04, 04.06, 04.07, 04.09, 05.04, 05.06, 06.02, 07.06, 08.03, 10.01, 10.08, 10.11, 10.13, 15.04, 15.05`), phần audit/DB/FE giữ kết quả đã kiểm trên dev (chưa mở raw log VM).
- **6 ca giữ nguyên `PASS (dev)` sau đối chiếu lab 04/12:**
  - `TC-HD-04.02`: `../../evil.png` bị WAF VM chặn `HTTP 403` trước backend (Expected `04 §2`: `201` + làm sạch tên `"evil.png"`).
  - `TC-HD-04.10`: Ca thuần `audit_events.jsonl` (`FILE_UPLOAD_REJECTED`/`FILE_UPLOADED`); script mới chạy HTTP upload, chưa đọc audit log VM.
  - `TC-HD-06.03`: Script gửi `staff1` kèm `priority=LOW` (khác `HIGH` ban đầu) nên nhận `200`, chưa tái lập đúng điều kiện cùng nhân sự + cùng priority (`422 ASSIGNEE_UNCHANGED`).
  - `TC-HD-06.04`: `(a)` `empAsAssignee=422` khớp; `(b)` `assigneeId=999999` lab trả `422` thay vì `404 USER_NOT_FOUND`.
  - `TC-HD-07.04`: `mgr` `NEW->RESOLVED` trả `422` khớp; `NEW->CLOSED` script dùng `emp1` nên bị chặn quyền `403` trước state machine.
  - `TC-HD-13.05`: `%` và `_` trả `200` khớp; `' OR 1=1 --` bị WAF VM chặn `HTTP 403` (Expected `04 §2`: `200` không lỗi SQL).
- **Phạm vi không chạy trong script (3 ca):** `TC-HD-01.09` (tránh khóa tài khoản demo 15 phút), `TC-HD-09.02` (thử UPDATE/DELETE trực tiếp bảng PostgreSQL), `TC-HD-10.05` (lùi `resolved_at` 8 ngày trong DB — đã có kiểm thử riêng của Khánh ngày 30/11 ở PR #78).

| Mã ca | Kết quả | Chi tiết thực tế quan sát được |
| --- | :---: | --- |
| `TC-HD-05.06` | **PASS** | `Admin login=200, GET /tickets?size=5 -> 200 (19 ticket), GET /tickets/19 -> 200 (15:08)` |
| `TC-HD-01.03` | **PASS** | `HTTP 401, code=INVALID_CREDENTIALS` |
| `TC-HD-01.05` | **PASS** | `dis=200, rightPw=403 (ACCOUNT_DISABLED), wrongPw=401 (đã mở lại active=true)` |
| `TC-HD-03.02` | **PASS** | `HTTP 400, code=CATEGORY_NOT_FOUND` |
| `TC-HD-03.03` | **PASS** | `off=200, create=400 (đã bật lại active=true)` |
| `TC-HD-03.06` | **PASS** | `HTTP 201, status=NEW, priority=LOW, reqName=Nguyễn Văn An` |
| `TC-HD-04.01` | **PASS** | `png=201, pdf=201` |
| `TC-HD-04.02` | **WAF 403 (giữ dev)** | `../../evil.png -> HTTP 403 (WAF chặn trước backend; Expected 04 §2 là 201 + tên đã làm sạch), storedName=` |
| `TC-HD-04.03` | **PASS** | `fake.jpg=400, a.exe=400` |
| `TC-HD-04.04` | **PASS** | `10.5MB=400, empty=400` |
| `TC-HD-04.05` | **PASS** | `validCmt=201, badCmt=404` |
| `TC-HD-04.06` | **PASS** | `6th attachment -> HTTP 400` |
| `TC-HD-04.07` | **PASS** | `unassignedStaff=404, admin=403` |
| `TC-HD-04.08` | **PASS** | `upload on CLOSED -> HTTP 422` |
| `TC-HD-04.09` | **PASS** | `empDL=200 (bytesMatch=True), adminDL=403` |
| `TC-HD-04.10` | **HTTP-only (giữ dev)** | `chỉ lặp bộ upload HTTP bị từ chối (fake.jpg=400, a.exe=400, empty=400, 10.5MB=400); chưa mở audit_events.jsonl trên VM` |
| `TC-HD-05.04` | **PASS** | `staff1 GET unassigned NEW ticket -> HTTP 404` |
| `TC-HD-05.05` | **PASS** | `Manager GET /tickets -> HTTP 200` |
| `TC-HD-05.07` | **PASS** | `page=-1&size=0 -> HTTP 200, pageSize=20` |
| `TC-HD-05.08` | **PASS** | `emp1 GET own ticket -> HTTP 200` |
| `TC-HD-06.02` | **PASS** | `reassign to staff2 -> HTTP 200, assigneeId=4` |
| `TC-HD-06.03` | **Lệch đk (giữ dev)** | `keep staff1 & priority=LOW (khác HIGH ban đầu) -> HTTP 200; chưa test cùng nhân sự + cùng priority (422 ASSIGNEE_UNCHANGED)` |
| `TC-HD-06.04` | **Lệch mã (giữ dev)** | `empAsAssignee=422 (khớp); assigneeId=999999 -> HTTP 422 (Expected 04 §2 là 404 USER_NOT_FOUND)` |
| `TC-HD-07.04` | **Lệch role (giữ dev)** | `mgr NEW->RESOLVED=422 (khớp); emp1 NEW->CLOSED=403 (chặn quyền trước state machine)` |
| `TC-HD-07.05` | **PASS** | `PATCH status on CLOSED -> HTTP 422` |
| `TC-HD-07.06` | **PASS** | `unassigned staff1 PATCH status -> HTTP 404` |
| `TC-HD-08.01` | **PASS** | `ws=400, 2001=400, 2000=201` |
| `TC-HD-08.02` | **PASS** | `empInternal=201/False, staffInternal=201/True` |
| `TC-HD-08.03` | **PASS** | `mgr=201, unassignedStaff=404, admin=403` |
| `TC-HD-09.03` | **PASS** | `emp2=404, unassignedStaff=404` |
| `TC-HD-10.01` | **PASS** | `staff=403, mgr=403, admin=403` |
| `TC-HD-10.03` | **PASS** | `reopen 999999 -> HTTP 404` |
| `TC-HD-10.04` | **PASS** | `reopen CLOSED -> HTTP 422` |
| `TC-HD-10.08` | **PASS** | `emp2 reopen emp1 ticket -> HTTP 404` |
| `TC-HD-10.09` | **PASS** | `mgr=200, abc=400, emp=403, adm=403` |
| `TC-HD-10.10` | **PASS** | `empApprove=403, 999999=404, emptyReject=400` |
| `TC-HD-10.11` | **PASS** | `approve(newAssignee=staff1)=200, staff1 IN_PROGRESS=200` |
| `TC-HD-10.13` | **PASS** | `reject -> HTTP 200, status=REJECTED` |
| `TC-HD-10.14` | **PASS** | `re-reject REJECTED -> HTTP 422` |
| `TC-HD-13.02` | **PASS** | `staff1 list=200, count=11, allMine=True` |
| `TC-HD-13.03` | **PASS** | `combined 3-filter -> HTTP 200, total=2` |
| `TC-HD-13.04` | **PASS** | `0019=200, HD-2026-0019=200` |
| `TC-HD-13.05` | **WAF 403 (giữ dev)** | `pct=200, _=200 (khớp); payload sqli=' OR 1=1 -- -> HTTP 403 (WAF chặn trước backend; Expected 04 §2 là 200)` |
| `TC-HD-13.06` | **PASS** | `500->100, 50->50, 0->20` |
| `TC-HD-13.07` | **PASS** | `validRange=200, invalidRange=400` |
| `TC-HD-15.03` | **PASS** | `feedback on non-closed -> HTTP 422` |
| `TC-HD-15.04` | **PASS** | `emp2 feedback -> HTTP 404` |
| `TC-HD-15.05` | **PASS** | `admin feedback -> HTTP 403` |
| `TC-HD-15.06` | **PASS** | `stars0=400, stars6=400, len501=400` |

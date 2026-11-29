# T6-10 — Audit & Monitoring Evidence



**Owner:** Huỳnh Minh Hòa — IA  

**Ngày cập nhật:** 29/11/2026 (nội dung gốc ngày 26/11/2026)

**Task:** T6-10, kế thừa T5-03 và T5-10  

**Test cases:** SEC-TC-HD-02, SEC-TC-HD-04  

**Evidence:** EV-HD-22, EV-HD-24  

**Môi trường:** VM lab nhóm v0.5-mvp và v0.6.



## 1. Kết quả kiểm chứng



| Hạng mục | Build | Status |
|---|---|---|
| Monitoring R1 live | v0.5 | PASS |
| Monitoring R2 live | v0.5 | PASS |
| TICKET_ASSIGNED | v0.6 | PASS |
| TICKET_STATUS_CHANGED | v0.6 | PASS |
| REOPEN_REQUESTED | v0.6 | PASS |
| REOPEN_APPROVED | v0.5 | PASS |
| REOPEN_REJECTED | v0.6 | PASS |
| TICKET_CLOSED | v0.6 | PASS |
| ROLE_CHANGED | v0.6 | PASS |



## 2. Evidence



- `audit/`: Audit Log thực tế của vòng đời ticket và thay đổi vai trò.

- `monitoring/`: Kết quả cảnh báo R1/R2 live trên v0.5.

- `screenshots/`: Kết quả giao diện, JWT expiry và kiểm tra dữ liệu nhạy cảm trong Audit Log.



## 3. Commit / PR liên quan



- PR #22: Audit và kiểm thử JWT tuần 4.

- PR #27: Monitoring sidecar trên VM.

- PR #28 — merge 07c71af: Monitoring v2, 39/39 unit tests PASS.

- PR #40 — merge 9f273bb: Thống nhất ROLE_CHANGED và ACCOUNT_LOCKED.



## 4. Kết luận



Đã xác minh 4/4 Audit Event tồn đọng của T5-03/T5-10. Tài khoản kiểm thử đã được khôi phục về vai trò EMPLOYEE.



Kết quả được phân biệt theo từng build. Không sử dụng evidence v0.6 để đánh PASS ngược cho v0.5.



Các ca retest còn thiếu, Monitoring live trên v0.6 và hoàn thiện tài liệu tiếp tục theo T6-03/T6-10. Chưa kết luận PASS toàn bộ SEC-TC-HD-02/04.

## 5. Evidence REOPEN_APPROVED trên v0.5

- Ngày kiểm chứng: 24/11/2026.
- Ticket: HD-2026-0005.
- Event: REOPEN_APPROVED.
- Before: REOPEN_PENDING.
- After: REOPENED.
- HTTP status: 200.
- Kết quả kiểm chứng trước đó: PASS.

### Evidence tham chiếu từ T6-12

- [Manager nhận yêu cầu mở lại](../T6-12/EV-HD-10_p3_01_ticket_cho_duyet_mo_lai_manager.png)
- [Manager xem xét yêu cầu](../T6-12/EV-HD-10_p3_02_manager_xem_xet_yeu_cau_mo_lai.png)
- [Manager phê duyệt thành công](../T6-12/EV-HD-10_p3_03_manager_phe_duyet_thanh_cong.png)
- [Ticket chuyển trạng thái REOPENED](../T6-12/EV-HD-10_p3_04_staff_ticket_chuyen_trang_thai_mo_lai_reopened.png)

Audit Event đã được kiểm chứng trên v0.5 ngày 24/11/2026.
Build v0.5 đã ngừng hoạt động, chưa truy xuất lại JSONL gốc.
Các ảnh T6-12 được dẫn chiếu để bổ trợ bằng chứng.
Tại thời điểm 26/11/2026, chưa retest REOPEN_APPROVED trên v0.6. Kết quả retest trên v0.6-final được cập nhật tại mục 6.

## 6. Evidence kiểm chứng v0.6-final — 28–29/11/2026

- Build: v0.6-final.
- Source commit: 701c00c9d5b6103fb014b17dc4441c92ccf4e454.
- Phạm vi: T6-03, T6-10, EV-HD-22 và EV-HD-24.
- Test cases: SEC-TC-HD-02, SEC-TC-HD-04.

### 6.1. Kết quả kiểm chứng bổ sung

| Hạng mục | Kết quả |
|---|---|
| Runtime và volume mounts | PASS |
| Monitoring sidecar live | PASS |
| Audit Event Coverage trên final | 9 bản ghi nghiệp vụ |
| REOPEN_APPROVED trên final | PASS |
| R1 live detection | PASS |
| R2 live detection | PASS |
| Account Recovery | PASS trong phạm vi khôi phục và đăng nhập |
| Request ID correlation | 15/15 request IDs, 16 audit records |
| Audit JSONL đã che dữ liệu | 23 records, JSON_VALID=YES |
| Alert JSONL | 2 records, JSON_VALID=YES |
| Evidence inventory | 27 PNG, 2 JSONL, 1 README |

### 6.2. Evidence package

- [README kiểm chứng v0.6-final](final/README.md)
- [Runtime evidence](final/runtime/)
- [Audit evidence](final/audit/)
- [Monitoring evidence](final/monitoring/)
- [Redacted Audit Events](final/samples/audit_events_redacted.jsonl)
- [Redacted Alerts](final/samples/alerts_redacted.jsonl)

### 6.3. PR và tài liệu liên quan

- PR #55: Audit và Monitoring evidence trước final.
- PR #69: Deployment v0.6-final.
- PR #70: Evidence retest final và Access Matrix v1.4.
- PR #71: WAF On, backup/restore và hạn chế triển khai.
- PR #72: Bổ sung nhãn REOPEN_REJECTED cho phiên bản sau final.
- PR #73: Cập nhật hạn chế WAF On sau retest.

### 6.4. Kết luận và hạn chế

- SEC-TC-HD-02: PARTIAL.
- SEC-TC-HD-04: PARTIAL.
- R-01: OPEN, chờ IA Lead review và phê duyệt.
- Monitoring R1/R2 live đã được xác minh.
- Retention, log rotation, non-root runtime và các điều kiện kiểm thử còn thiếu chưa được xác nhận đầy đủ.
- Account Recovery không đồng nghĩa với hoàn thành toàn bộ kiểm thử forced password change hoặc JWT lifecycle.
- Việc kiểm kê ảnh đã hoàn thành; rà soát thông tin nhạy cảm trước khi công bố vẫn thuộc trách nhiệm của người bàn giao.
- Không thay thế hoặc đánh PASS ngược các kết quả của build trước.

Chi tiết kết quả, phạm vi kiểm chứng và các hạn chế được trình bày trong [Final Evidence README](final/README.md).

Evidence được chuẩn bị để phục vụ review T6-03/T6-10. Trạng thái nghiệm thu cuối cùng thuộc quyết định của IA Lead và nhóm.
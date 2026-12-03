# T7-03 – review evidence bàn giao SEC-DEMO-02

- Ngày evidence: 03/12/2026 (UTC+7).
- Trạng thái review: bản dự thảo, đối chiếu offline trên gói bàn giao; chưa có phê duyệt của Khiêm.
- Gói nguồn: `SEC-DEMO02.zip`, chứa `SEC-DEMO02-handover-20261203.tar.gz`.
- SHA256 ZIP: `349527691057f493893eb7838a0b7ebf3395fbb84acf7472d1e76f344600edd3`.
- SHA256 TAR.GZ: `9b70a6e76b48304ff27b11d2479143752dffb4d8d9bd090e7785421eabf303bf`.
- Local base commit theo kết quả Git của Hoà: `dc92fda` (PR92). Git SHA trên lab tại lúc thu thập: `0996a9247062f3677b5410cfa08fa921efc52c25`. Không coi hai SHA là một.

## 1. Tính toàn vẹn

| Kiểm tra | Kết quả |
|---|---|
| ZIP CRC và đọc TAR.GZ | Thành công |
| Tổng file bên trong TAR.GZ | 50 |
| MANIFEST.txt | 47/47 tên và kích thước khớp |
| SHA256SUMS.txt ở gốc | 48/48 khớp |
| report/SHA256SUMS.txt | 34/41 khớp; 6 khác hash; 1 file vắng mặt |

File hash phụ có dấu hiệu là danh sách từ giai đoạn thu thập trước; chưa xác minh nguyên nhân của từng sai khác. Không thay đổi gói nguồn. Danh sách gốc không bao phủ chính nó và danh sách hash phụ. Hash khớp không chứng minh tính xác thực của nguồn.

Sáu file lệch hash phụ: `docker/docker-journal-current-boot.txt`, `docker/docker-ps-all.txt`, `docker/docker-ps-final.txt`, `docker/modsecurity-config-summary.txt`, `host/previous-boot-filtered.txt`, `tls/tls-certificate-metadata.txt`. File vắng mặt: `report/final-readonly-collection.txt` (việc loại bỏ file này được ghi trong LIMITATIONS.md).

## 2. Runtime và No-Go

- `host/final-host-identity.txt`: host boot khoảng 13:06 UTC; journal boot trước kết thúc 09:36:13 UTC. Nguyên nhân reboot UNRESOLVED.
- `docker/runtime-observation-start.txt` và `docker/runtime-observation-end.txt`: 13:52:34–14:08:04 UTC (20:52:34–21:08:04 VN), 15 phút 30 giây. Hai snapshot giống nhau; cả 5 container running, thời điểm StartedAt không đổi, RestartCount=0, OOMKilled=false. Không chứng minh giám sát liên tục hay thời điểm health đạt ban đầu.
- `docker/container-runtime-health.txt`: 4 container healthy; monitoring không có healthcheck cấu hình.
- `docker/docker-service-final.txt`: daemon active/running. Không suy ra nguyên nhân reboot từ chỉ số restart.
- Chưa tìm thấy output xác nhận nginx-t thành công hoặc smoke HTTPS/API độc lập trong gói.
- Ba file thu thập trống không chứng minh không có sự kiện: `docker/docker-events-20261203.jsonl`, `docker/docker-events-errors.txt`, `docker/modsecurity-override-inspection.txt`.
- Có metadata image, mount, TLS, WAF và log, nhưng chưa đủ để xác nhận mọi điều kiện Go hoặc phiên bản chạy khớp hoàn toàn với source.

## 3. Application Audit và Monitoring

- `report/audit-alert-baseline.txt`: 2.004 audit records, 9 alerts tại thời điểm thu thập cuối, sau khi phiên demo đã gián đoạn. Không phải baseline mới được phê duyệt trước live demo.
- `audit/recent-login-events-redacted.jsonl`: 10 JSON hợp lệ. Hai bản ghi cuối ngày 03/12 là LOGIN_FAILED và LOGIN_SUCCESS của cùng actor. Đây là sự kiện chuẩn bị, không phải kết quả kịch bản chính.
- `alerts/alerts-redacted.jsonl`: 9 JSON hợp lệ; 3 R1 lịch sử, 6 R2, gồm một R2 ngày 03/12 lúc 05:59:23 UTC liên quan lượt T7-02 theo bàn giao của nhóm. Không có alert mới chứng minh R1 của SEC-DEMO-02 tuần 7.
- Không có đủ dữ liệu audit T7-02 để đối chiếu lại request ID độc lập từ gói này. Dẫn chiếu PR91/92 cho phần T7-02, không gộp thành kết quả live T7-03.
- Không xác minh recovery, persistence hoặc cleanup trong phiên này.

## 4. WAF – minh chứng bổ trợ

`docker/waf-audit.jsonl`: 11.728 JSON hợp lệ; 52 giao dịch interrupted đều có HTTP 403; 2/52 có messages, 50/52 không có messages. Số liệu này là dữ liệu WAF lịch sử, không phải Application Audit hoặc kết quả của SEC-DEMO-02. Không quy toàn bộ 403/429 cho WAF. RelevantOnly không phải nhật ký mọi request.

## 5. Rà soát trước chia sẻ

Rà soát tự động không phát hiện chuỗi IPv4, email, JWT, Bearer token dạng thông dụng hoặc private key PEM theo mẫu đã kiểm tra. Không phải bảo đảm đã loại hết bí mật. Gói có URI WAF, metadata chứng thư, nhật ký host, mã nguồn monitoring và định danh môi trường; cần review thủ công và phân quyền trước khi chia sẻ. Không đưa nguyên gói/raw logs vào GitHub. Giữ bản nguồn riêng; nếu tạo bản trích mới, lập manifest/hash mới và ghi quan hệ với file nguồn.

## 6. Kết luận và bàn giao

- SEC-DEMO-02 tuần 7: NOT RUN (lượt kiểm thử chính chưa thực hiện); NO-GO.
- R1, lockout, automatic recovery: NOT VERIFIED trong phiên tuần 7; cleanup NOT RUN theo bàn giao.
- Fallback: [PR74 – evidence tuần 6](https://github.com/Tam3332/P01-IT-Helpdesk/pull/74), chưa kiểm tra lại toàn bộ PR trong lượt review này. Không trình bày thành kết quả tuần 7.
- Procedure: [PR82](https://github.com/Tam3332/P01-IT-Helpdesk/pull/82). Handoff T7-02: [PR91](https://github.com/Tam3332/P01-IT-Helpdesk/pull/91) và [PR92](https://github.com/Tam3332/P01-IT-Helpdesk/pull/92), theo thông tin nhóm và Git local đã cung cấp.
- Giữ T7-03 In progress, SEC-TC-HD-02/04 PARTIAL, R-01 OPEN và BUG-HD-012 High/Open.
- Gửi bản review và các minh chứng được chọn lọc cho Khiêm review; chưa có quyết định nghiệm thu mới.

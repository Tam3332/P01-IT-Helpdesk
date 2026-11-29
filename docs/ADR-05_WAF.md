# ADR-05 — WAF tại gateway P01

Ngày cập nhật: 26/11/2026. Người phụ trách: Nguyễn Trọng Khiêm · SE192700.
Trạng thái: **Draft của phần hoàn thiện T6-15; chờ review và nghiệm thu runtime**.

## Căn cứ và quyết định

[PR #38](https://github.com/Tam3332/P01-IT-Helpdesk/pull/38) đã merge tại `38a5a29400feeb4ba164b85448e920e140a19a5b`. Cấu hình gốc dùng DetectionOnly, pin digest image, TLS 1.2/1.3, header bảo mật, rate limit, giới hạn 11m, volume audit riêng. Tag v0.6-rc1 `ed229a3e1362333416822b2866ae7597a15ce917` có trước WAF; không đổi nội dung tag để gọi đó là build WAF. Nguồn: [docker-compose.yml](https://github.com/Tam3332/P01-IT-Helpdesk/blob/38a5a29400feeb4ba164b85448e920e140a19a5b/docker-compose.yml), [nginx/nginx-waf.conf](https://github.com/Tam3332/P01-IT-Helpdesk/blob/38a5a29400feeb4ba164b85448e920e140a19a5b/nginx/nginx-waf.conf).

Bản hoàn thiện giữ cấu hình đã merge và ghi tường minh ngưỡng inbound 5/outbound 4 qua biến môi trường. Đây là **đề xuất lab PL1**, chưa thay chữ ký duyệt SecRS §7. Giá trị mặc định được đối chiếu với [biến chính thức của CRS Docker](https://github.com/coreruleset/modsecurity-crs-docker#readme); image pinned vẫn cần kiểm tra giá trị render thực tế.

Gateway trả JSON lỗi 403 thân thiện bằng handler nội bộ chỉ kết thúc phản hồi. Giữ `proxy_intercept_errors off` để lỗi từ upstream đi qua; không đồng nhất 403 RBAC của backend với WAF. `GATEWAY_FORBIDDEN` là mã giao diện, **không đủ chứng minh WAF đã chặn** nếu thiếu audit cùng request. Thiết kế dựa trên [Nginx error_page](https://nginx.org/en/docs/http/ngx_http_core_module.html#error_page) và [proxy_intercept_errors](https://nginx.org/en/docs/http/ngx_http_proxy_module.html#proxy_intercept_errors); tương tác ModSecurity trên image thật chưa kiểm chứng.

## Triển khai và điều kiện đổi chế độ

1. Nhi review patch sau PR #38 và ngoại lệ control WAF của T6-08; Chính ghi SHA, digest, project/volumes, cấu hình và giờ triển khai. Không dùng thư mục week4 lịch sử làm nơi thử patch mới.
2. Bắt đầu DetectionOnly; kiểm P1, P3 approve/reject, upload gần giới hạn, nội dung có ký tự hợp lệ và JSON. Ghi cảnh báo nhầm theo request ID; chưa có evidence thì chưa tạo exclusion.
3. Chỉ đổi On theo scope, lịch, ngưỡng và người chạy được duyệt; nghiệm thu SEC-TC-HD-07 ở cả hai chế độ, regression luồng hợp lệ và UI 403. Hồ sơ này không cấp quyền chạy quét.
4. Nếu chưa xử lý được false positive trước mốc nhóm chốt, giữ DetectionOnly và ghi chấp nhận rủi ro trong 02 §8; không tuyên bố đã bật chặn.

## Audit và R3

Giữ RelevantOnly/Serial/JSON, parts AZ, volume `waf_audit_logs`, đường dẫn `/var/log/modsecurity/audit/waf-audit.jsonl`. AZ là lựa chọn giảm dữ liệu, **chưa chứng minh log runtime sạch hoặc đủ trường rule ID cho R3**. Không tăng parts lấy Authorization, Cookie, body đăng nhập để đủ parser. Hoà/Nhi phải chốt trường tối thiểu, mapping và mẫu đã che. `WAF_BLOCKED` là event chuẩn hóa cần được bên Monitoring xác nhận, không mặc định có trong log native. Xem `evidence/T6-15/AUDIT_HANDOFF.md`.

## Giới hạn và rollback

Đã có nginx -t trên Ubuntu cá nhân ở hai chế độ sau khi dùng TLS staging đúng UID; 857 rule nạp thành công. Lượt đầu FAIL do key root:root0600. Chưa có startup/HTTPS/audit privacy/tài nguyên/UI trên VM nhóm cho patch mới. Xem evidence/T6-15/EV-HD-28_WAF/ubuntu-personal-20261126/README.md và TLS_DEPLOYMENT_NOTE.md; không chuyển kết quả cá nhân thành nghiệm thu nhóm. Frontend hiện phát sự kiện forbidden với mọi 403 rồi đọc message; hành vi màn hình cần kiểm riêng ([src/frontend/src/services/apiClient.js](https://github.com/Tam3332/P01-IT-Helpdesk/blob/38a5a29400feeb4ba164b85448e920e140a19a5b/src/frontend/src/services/apiClient.js#L15-L22), [src/frontend/src/services/apiClient.js](https://github.com/Tam3332/P01-IT-Helpdesk/blob/38a5a29400feeb4ba164b85448e920e140a19a5b/src/frontend/src/services/apiClient.js#L37-L50)). Không đổi frontend ngoài phạm vi patch này.

Rollback do Chính/Nhi chọn theo project và volume triển khai thực tế: quay lại cấu hình gateway được lưu trước thay đổi hoặc giữ DetectionOnly theo quyết định rủi ro. Không `down -v`, không xóa volume hay đổi DB/tag để xử lý gateway. Đo CPU/RAM trên VM nhóm; số 64 MiB PoC cá nhân không thay số đo nhóm.

## Xác nhận còn chờ

Nhi review: Chưa có. Khánh xác nhận ngưỡng/lịch/scope: Chưa có. Chính deploy manifest: Chưa có. Hoà R3/schema: Chưa có. Trí đưa ADR vào SDD §9, WAF vào §8: Chưa có. SecRS §7, 04 §3 và EV-HD-28_WAF: chờ bằng chứng và người duyệt, chưa ghi Approved/Done.

## Bổ sung chuẩn bị bàn giao cho Chính ngày 26 tháng 11 năm 2026

Follow-up dựa main c61ccb2124a8e77529db815a21e72d00d2380cda. Cấu hình cho phép WAF_TLS_DIR để dùng bản sao TLS riêng đúng UID/GID của image, giữ key cũ cho rollback. Access log JSON chỉ gồm thời gian, request ID, source IP, method, status và upstream status; bỏ query, body, User-Agent/header. Gateway gắn X-Request-Id trên mọi phản hồi và trả JSON403 có cùng ID; chặn Actuator404 cùng API docs. Privacy vẫn phải rà cả error log và stdout/stderr của ModSecurity, vì audit AZ không bảo đảm các kênh này sạch.

scripts/lab-check.sh mặc định kiểm cổng container WAF8443; baseline cũ dùng GATEWAY_CONTAINER_PORT=443. scripts/waf/preflight.py đọc stack, phát hiện sai project/compose files, kiểm SHA sạch và chính sách; snapshot riêng pin image cũ, env, network/volume và config để Chính rollback. scripts/waf/smoke.py là 11 GET-only probe, không thay nghiệm thu P1/P3/upload/UI. Kết quả tooling mới được kiểm riêng trong PREDEPLOY_VERIFICATION.md; ảnh syntax cũ chỉ thuộc config cũ.

Hướng dẫn triển khai và rollback: evidence/T6-15/DEPLOY_CHINH.md. Bản này tiếp tục Draft/chờ Nhi review và VM nhóm; chưa ký SecRS Approved, chưa xác nhận R3 live. Nếu scanner User-Agent chưa đủ anomaly score để bị chặn, giữ kết quả thật và quyết định policy hẹp hoặc risk, không tự hạ threshold. Các bản tài liệu 02/03/04 cập nhật trạng thái chuẩn bị, giữ nguyên dữ kiện Before và các finding đang mở.


## Đối chiếu runtime ngày 29 tháng 11 năm 2026

Các đoạn ngày26/11 ở trên là lịch sử chuẩn bị. Final701c00c đã deploy; WAF On PL1 ngưỡng5/4, auditAZ theo Chính/Nhi và PR70; nginx-t PASS857 rules. Khánh đã retest DetectionOnly/On; upload bỏ Expect201×3. FP-2 comment403 và OBS-1 IP Host cộng3 giữ Open limitation theo review PR #70. Chưa tạo exclusion hoặc thay threshold trong gói này.

Giữ checklist của Khánh tại PR70: WAF09 còn audit interrupted, WAF12 PARTIAL; privacy/R3/UI403/CPU-RAM/rollback và smoke On cần owner bổ sung. Snapshot không chứng minh rollback đã chạy; data restore PASS không thay nghiệm thu WAF. AuditAZ không có phầnH nên không kết luận “21/21 không false positive”.

Nguồn hiện hành: evidence/T6-02/retest_list.md tại headd42c186 và evidence/T6-01/REVIEW_FINAL_20261129.md trong gói này. Bản tổng hợp theo review PR #70; ADR/SecRS chưa tự chuyển Approved, T6-15 vẫn In progress. Không chạy VM hoặc thay audit parts/chính sách trong lượt cập nhật.


## Bổ sung sau review PR #70 ngày 29/11/2026

Khiêm xác nhận khi review PR #70 ngày 29/11: giữ WAF On PL1 5/4 trên lab nội bộ final 701c00c. FP-2/OBS-1 còn Open limitation, không phải Fixed hoặc nghiệm thu WAF toàn bộ. Nhi phân tích rule/exclusion hẹp và hostname, Chính triển khai theo review, Khánh retest bình luận hợp lệ cùng XSS/SQLi. Hạn xử lý v0.6.1 hoặc 06/12/2026, mốc nào trước; quyết định hết hiệu lực sớm khi đổi SHA/cấu hình/phạm vi lab. Không đổi rule/threshold trong lượt cập nhật này.

Bổ sung commit cuối PR #70 d42c186: Chính kích hoạt tài khoản test id 9, Khánh reset ngẫu nhiên và đăng nhập 200; Hoà báo đối chiếu ACTIVATE_USER/ADMIN_RESET_PASSWORD/LOGIN_SUCCESS khớp 3/3 request ID (20:43, 29/11). Log gốc do Hoà lưu ngoài repo; mục account recovery này không thay kiểm audit-test của BUG-HD-012. Chính nạp seed demo tuần 7 lúc 21:00; xoá id 9 còn chờ xác nhận. Số liệu R-07 là snapshot trước thay đổi dữ liệu này.

Khiêm đã đối chiếu trực tiếp video R-07 (112,133 giây) trên final 701c00c: backup DB/uploads/audit exit 0, checksum 3/3; clone cô lập Network none/không publish port; restore exit 0; before/after khớp 12 bảng, 8 users, 22 tickets, 7 attachments; integrity uploads 12/12 và audit 2/2 entries PASS; main healthy/HTTPS200, cleanup clone/3 volume/restore.env hoàn tất. SHA256 video 0C82F5BCD5C6F674F8156165F3327E9BC87C4A2216EE53217C2681E99E40E4C1. Chưa mở trực tiếp ZIP/dump/archive; chưa đo RPO/RTO/full application DR hoặc xác minh toàn bộ owner/ACL (restore dùng --no-owner --no-privileges).

# T6 15 bàn giao triển khai WAF

Nguyễn Trọng Khiêm · SE192700 · 26/11/2026.

Phần cấu hình và tài liệu được chuẩn bị trên main `c61ccb2124a8e77529db815a21e72d00d2380cda` để Nhi review và Chính deploy. Bắt đầu tại [hướng dẫn cho Chính](DEPLOY_CHINH.md). Gói này chưa phải biên bản nghiệm thu VM nhóm.

- [ADR 05](../../docs/ADR-05_WAF.md)
- [15 ca nghiệm thu](checklist.csv) và [kịch bản từng ca](TEST_GUIDE.md)
- [Audit bàn giao Hoà](AUDIT_HANDOFF.md), [bảng exclusion](exclusions.csv)
- [TLS](TLS_DEPLOYMENT_NOTE.md), [hướng dẫn rollback](DEPLOY_CHINH.md#rollback)
- [Ảnh Ubuntu cá nhân đã có](EV-HD-28_WAF/ubuntu-personal-20261126/README.md)

Ảnh và nginx-t ngày 26/11 thuộc bản cấu hình trước khi thêm access-log metadata, X-Request-Id và chặn Actuator trong gói mới. Giữ để tham khảo; Chính phải chạy nginx-t và HTTP trên đúng SHA sẽ deploy. Kết quả kiểm tra mới được ghi trong `PREDEPLOY_VERIFICATION.md` khi đóng gói.

## Bổ sung sau review ngày 26/11

Access log thêm `$uri` để xác định route, không ghi query; vẫn cần rà PII trong path. `lab-check.sh` bắt buộc DEMO_PASSWORD, không còn mật khẩu fallback. Nhập bằng `read -r -s -p` trong Bash, export rồi chạy script bằng sh; unset sau khi dùng. Cú pháp read -s/-p không dùng với sh/dash. DEPLOY_NOTES và DEPLOY_CHINH đã cập nhật cùng yêu cầu.

Đã chạy lại 15/15 kiểm tra tooling bằng fixtures/stubs và sh -n sau sửa. Bộ 37 source/14 tooling ở trên là kết quả lịch sử của 2ca3143, không phải số kiểm tra mới. Bản cấu hình mới chưa chạy nginx -t/HTTP hoặc VM nhóm. DOCX và Excel được tách khỏi PR #52 sang PR tài liệu riêng để Trí review; Nhi/Chính vẫn phải chọn đúng SHA cuối cùng và kiểm TLS/runtime trước triển khai. BUG-HD-012 về credential trong ứng dụng được theo dõi ở PR tài liệu, chưa được sửa bằng thay đổi lab-check này.

## Trạng thái đối chiếu ngày 28 tháng 11 năm 2026

PR #52 đã merge vào main tại 11df1cf; head trước merge 77046f2 sau khi xử lý conflict tài liệu với #56. rc1 ed229a3 được Khánh retest trong #61 vẫn là WAF none. Chưa có manifest/nginx-t/HTTP cho WAF trên VM nhóm được cung cấp trong lượt cập nhật hồ sơ này; giữ 15 ca VM ở trạng thái đã có, không tự đánh PASS.

Finding Gitleaks tại test_tools.py:127 của commit 2ca3143 là fixture privacy scanner; chỉ finding đó được phân loại false positive. Không allowlist cả thư mục tests hoặc kết luận Gitleaks toàn repo PASS. Nhi cần ghi ref/range thực tế: commit này không nằm trong ancestry rc1 ed229a3. Căn cứ và giới hạn tại [quyết định IA 28/11](../T6-01/REVIEW_DECISIONS_20261128.md#5-finding-gitleaks-trong-fixture-waf).

BUG012 BE/FE đã có bản sửa trên main qua #57/#60; credential seed/VM và AFTER final vẫn mở, không dùng thay đổi lab-check để đóng. Các đoạn ngày 26/11 ở trên là lịch sử chuẩn bị.


## Đối chiếu runtime ngày 29 tháng 11 năm 2026

Các đoạn ngày26/11 ở trên là lịch sử chuẩn bị. Final701c00c đã deploy; WAF On PL1 ngưỡng5/4, auditAZ theo Chính/Nhi và PR70; nginx-t PASS857 rules. Khánh đã retest DetectionOnly/On; upload bỏ Expect201×3. FP-2 comment403 và OBS-1 IP Host cộng3 giữ Open limitation theo review PR #70. Chưa tạo exclusion hoặc thay threshold trong gói này.

Giữ checklist của Khánh tại PR70: WAF09 còn audit interrupted, WAF12 PARTIAL; privacy/R3/UI403/CPU-RAM/rollback và smoke On cần owner bổ sung. Snapshot không chứng minh rollback đã chạy; data restore PASS không thay nghiệm thu WAF. AuditAZ không có phầnH nên không kết luận “21/21 không false positive”.

Nguồn hiện hành: evidence/T6-02/retest_list.md tại headd42c186 và evidence/T6-01/REVIEW_FINAL_20261129.md trong gói này. Bản tổng hợp theo review PR #70; ADR/SecRS chưa tự chuyển Approved, T6-15 vẫn In progress. Không chạy VM hoặc thay audit parts/chính sách trong lượt cập nhật.


## Bổ sung sau review PR #70 ngày 29/11/2026

Khiêm xác nhận khi review PR #70 ngày 29/11: giữ WAF On PL1 5/4 trên lab nội bộ final 701c00c. FP-2/OBS-1 còn Open limitation, không phải Fixed hoặc nghiệm thu WAF toàn bộ. Nhi phân tích rule/exclusion hẹp và hostname, Chính triển khai theo review, Khánh retest bình luận hợp lệ cùng XSS/SQLi. Hạn xử lý v0.6.1 hoặc 06/12/2026, mốc nào trước; quyết định hết hiệu lực sớm khi đổi SHA/cấu hình/phạm vi lab. Không đổi rule/threshold trong lượt cập nhật này.

Bổ sung commit cuối PR #70 d42c186: Chính kích hoạt tài khoản test id 9, Khánh reset ngẫu nhiên và đăng nhập 200; Hoà báo đối chiếu ACTIVATE_USER/ADMIN_RESET_PASSWORD/LOGIN_SUCCESS khớp 3/3 request ID (20:43, 29/11). Log gốc do Hoà lưu ngoài repo; mục account recovery này không thay kiểm audit-test của BUG-HD-012. Chính nạp seed demo tuần 7 lúc 21:00; xoá id 9 còn chờ xác nhận. Số liệu R-07 là snapshot trước thay đổi dữ liệu này.

Khiêm đã đối chiếu trực tiếp video R-07 (112,133 giây) trên final 701c00c: backup DB/uploads/audit exit 0, checksum 3/3; clone cô lập Network none/không publish port; restore exit 0; before/after khớp 12 bảng, 8 users, 22 tickets, 7 attachments; integrity uploads 12/12 và audit 2/2 entries PASS; main healthy/HTTPS200, cleanup clone/3 volume/restore.env hoàn tất. SHA256 video 0C82F5BCD5C6F674F8156165F3327E9BC87C4A2216EE53217C2681E99E40E4C1. Chưa mở trực tiếp ZIP/dump/archive; chưa đo RPO/RTO/full application DR hoặc xác minh toàn bộ owner/ACL (restore dùng --no-owner --no-privileges).

# Đối chiếu final ngày 30 tháng 11 năm 2026

**Nguồn cập nhật 30/11:** PR #76 đã merge e2af90f, đủ 6 ZIP đã mở và đối chiếu manifest. Gitleaks finding được triage false positive canary, giữ scan exit 1/CI chưa xác nhận; Trivy 270 HIGH/16 CRITICAL còn tồn tại, TLS PARTIAL. Remote Kali đã có kết quả theo từng ca; BUG012 High/Open, SEC02/04 PARTIAL, R01 OPEN. Xem [review Nhi PR76](REVIEW_NHI_PR76.md).

Nguyễn Trọng Khiêm · IA Lead · T6-01, T6-08, T6-15. **Bản cập nhật theo review PR #70 ngày 29/11**. Hồ sơ cập nhật sau merge #70; chưa security sign-off toàn bộ. Không có lượt test VM mới của người tổng hợp.

## 1 Build và nguồn

- AFTER ứng dụng: `v0.6-final`, commit `701c00c9d5b6103fb014b17dc4441c92ccf4e454`. BEFORE `35c573d` và rc1 `ed229a3` giữ nguyên.
- Gateway: `owasp/modsecurity-crs@sha256:c95914e1855c41791e6745c2a63864a218f99e04948b64d8b31cb7b29b1ba5b3`.
- [PR #70](https://github.com/Tam3332/P01-IT-Helpdesk/pull/70), head `d42c186f20304745ebbb72adf313e0ed027dd751`, đã review và merge 50eeeba ngày 29/11. Đã đọc [danh sách retest](https://github.com/Tam3332/P01-IT-Helpdesk/blob/d42c186f20304745ebbb72adf313e0ed027dd751/evidence/T6-02/retest_list.md), log BUG008/012/gateway/ZAP và [checklist WAF](https://github.com/Tam3332/P01-IT-Helpdesk/blob/d42c186f20304745ebbb72adf313e0ed027dd751/evidence/T6-15/checklist.csv). Giữ log gốc và phần Access Matrix, SEC Actual, Evidence Index của Khánh.
- Main đối chiếu `ab1d8eb186e10345c60ad8782a6fab14f9ed4c82`; #69/#71/#72/#73 đã merge. #72 dành v0.6.1, không tự coi đã có trong final đang chạy. `git merge-tree` ghép #70 với main không thấy xung đột tại thời điểm kiểm; PR #70 đã merge 50eeeba.
- PR #68 được cập nhật để tích hợp hồ sơ và tiến độ sau review #70; thay bản báo cáo chờ retest ngày 28/11.
- Tin Nhi được Khiêm chuyển ngày 29/11 xác nhận kiểm evidence backup độc lập và cung cấp kết quả TLS/scan. Người tổng hợp đã xem trực tiếp video R-07; chưa mở ZIP/dump/archive hoặc report TLS/Trivy/Gitleaks; các phần đó được ghi là kết quả Nhi báo, chờ PR dẫn nguồn.

## 2 BUG và kết luận review

| Mục | AFTER final | Kết luận sau review ngày 29/11 |
|---|---|---|
| BUG-HD-008 | [Log](https://github.com/Tam3332/P01-IT-Helpdesk/blob/d42c186f20304745ebbb72adf313e0ed027dd751/evidence/T6-02/final_20261128/bug-hd-008-final.txt): a/b/c/g trả 401, d trả 200; e1 token cũ 10/10 trả 401, e2 token mới 10/10 trả 200 (5 lượt ghi cùng giây) | Closed ngày 29/11 trong phạm vi đã kiểm. Ca f thiếu iat chỉ đối chiếu unit; token legacy không có iatMs theo luật cũ tối đa 15 phút. Giờ máy test có thể lệch VM |
| BUG-HD-009 Medium | Header final còn `style-src 'unsafe-inline'`; ZAP10055 còn | Giữ Accepted risk do Khiêm duyệt 28/11, riêng lab final 701c00c. Chưa Fixed, chưa chứng minh XSS; không mở rộng sang WAF/TLS/scan |
| BUG-HD-010 Medium | #64 self-host; [ZAP summary](https://github.com/Tam3332/P01-IT-Helpdesk/blob/d42c186f20304745ebbb72adf313e0ed027dd751/evidence/T6-02/final_20261128/zap-summary.txt) không còn cảnh báo 90003 trong 5 lượt | Closed ngày 29/11 trong phạm vi đã kiểm. Google Fonts allowlist còn trong CSP là backlog; không chứng minh vẫn tải font Google |
| BUG-HD-011 Low | #66 tắt HSTS backend; [gw.txt](https://github.com/Tam3332/P01-IT-Helpdesk/blob/d42c186f20304745ebbb72adf313e0ed027dd751/evidence/T6-02/final_20261128/gw.txt) có 1 dòng HSTS ở 200/401/404; ZAP10035 hết | Closed ngày 29/11 trong phạm vi đã kiểm. Chưa có header 403 trong bộ đối chiếu |
| BUG-HD-012 High | #57/#60/#67 đã deploy; Chính báo rotation 7 tài khoản (6 seed và audit-test); [AFTER](https://github.com/Tam3332/P01-IT-Helpdesk/blob/d42c186f20304745ebbb72adf313e0ed027dd751/evidence/T6-02/final_20261128/bug-hd-012-after.txt) 15/15 PASS, 34 chunk không chứa chuỗi cũ, chunk cũ 404 | Open, không Accepted. audit-test NOT RUN; Hoà/Chính kiểm riêng. Đối chiếu tài khoản từng reset trống ngoài danh sách nếu có |

Accepted risk BUG009 hết hiệu lực khi đổi SHA/CSP/phạm vi, mở ngoài lab hoặc triển khai v0.6.1; nếu tiếp tục phải duyệt lại. Đây không phải security sign-off của GVHD. Quyết định đóng 008/010/011 theo review PR #70, giới hạn ở evidence đã kiểm.

## 3 WAF và hạn chế

WAF DetectionOnly ngày 28/11, chuyển **On khoảng 01:00 ngày 29/11** theo Chính/Nhi; PL1, inbound 5/outbound 4, audit AZ. Khánh retest On từ 14:20 đến 15:42. Việc chuyển mode vận hành không tự đổi tag ứng dụng.

- Upload FP-1 đã có kết quả mới hơn câu “chờ Khánh” trong tin Nhi: bỏ `Expect: 100-continue` thì **201 ×3**; PR70 ghi trình duyệt không bị ảnh hưởng. Rule 920450 cộng 5 đã đủ ngưỡng 5; numeric IP Host thêm 920350 cộng 3, tổng 8 dẫn tới 949110. Khánh phân loại do công cụ test; chưa thay rule hoặc threshold.
- **FP-2:** bình luận hợp lệ chứa `< > && { }` bị 403, chữ thường trả 201. WAF-12 PARTIAL. Đề xuất Nhi/Chính phân tích rule và exclusion hẹp theo endpoint/field; Khánh retest nội dung hợp lệ cùng payload XSS/SQLi. Chưa triển khai exclusion hoặc tắt rule rộng.
- **OBS-1:** numeric IP Host cộng 3 điểm, không có nghĩa mọi request bằng IP đều bị chặn. Đề xuất hostname phù hợp TLS ở v0.6.1, chưa áp dụng.
- Khiêm xác nhận khi review PR #70 ngày 29/11: giữ WAF On PL1 5/4 trên lab nội bộ final 701c00c. FP-2/OBS-1 còn Open limitation, không phải Fixed hoặc nghiệm thu WAF toàn bộ. Nhi phân tích rule/exclusion hẹp và hostname, Chính triển khai theo review, Khánh retest bình luận hợp lệ cùng XSS/SQLi. Hạn xử lý v0.6.1 hoặc 06/12/2026, mốc nào trước; quyết định hết hiệu lực sớm khi đổi SHA/cấu hình/phạm vi lab. Không đổi rule/threshold trong lượt cập nhật này.
- SEC07 On có 24 PASS và 4 assertion FAIL do gateway trả 403 trước backend. Giữ output gốc; không tự đổi thành 28/28 PASS. Một payload SQLi qua WAF trả 200 nhưng backend trả 0 kết quả, chưa chứng minh SQLi thành công.
- Audit AZ không có phần H; `rules=[]` không chứng minh không có false positive. Nhi từng bật AHZ tạm để điều tra rồi trả AZ. WAF09 còn audit interrupted chưa xác minh. Không tự tạo WAF_BLOCKED chỉ từ HTTP403.
- Checklist còn WAF01/02/03/08/10/13/14 NOT RUN. Một số đã có ghi chú deploy nên cần owner đối chiếu nguồn để bổ sung, không mặc định là chưa từng thực hiện. Privacy/R3/UI403/CPU-RAM/rollback và smoke On chưa đủ nghiệm thu; 11 GET DetectionOnly không thay toàn bộ 15 ca WAF. Data restore PASS không thay kiểm rollback gateway.

## 4 Doc05 và hardening

| Phần | Kết quả và nguồn | Giới hạn |
|---|---|---|
| §3 deployment | Final 701c00c, image pinned; nginx-t PASS, 857 rules; HTTPS200 và 4 container chính healthy theo Chính/Nhi | Không suy ra mọi control network/rate limit đều PASS từ healthy |
| §3 TLS | Nhi báo TLS1.2/1.3 enabled, SSLv2/v3 và TLS1.0/1.1 disabled | PARTIAL PASS vì CBC/static RSA và self-signed trong lab; chờ report, chưa duyệt ngoại lệ cipher |
| §5 data restore | Chính chạy R-07, Nhi xác nhận kiểm evidence độc lập: checksum3/3; DB restore PASS; 12/12 bảng, 8/8 users, 22/22 tickets, 7/7 attachments; uploads12/12 và audit2/2 entries khớp | PASS trong phạm vi dữ liệu; chưa đo RPO/RTO hoặc full application DR. Người tổng hợp đã xem trực tiếp video R-07; chưa mở ZIP/dump/archive |
| §8 security scan | Nhi báo Trivy270 HIGH/16 CRITICAL và 1 Gitleaks finding chưa triage | Chờ report/ref/image/digest/ngày quét. Không đếm thành 286 BUG độc lập hoặc ghi hardening PASS |

Nhi nêu `EV-Backup-Restore-v06-final-R07.zip` và [video backup/restore](https://drive.google.com/file/d/1wnGX6bpCdQNzx0cgAY73qUxjxZ0ovNGe/view). ZIP chưa có vị trí được xác minh trong gói. Nhi bổ sung PR/link/manifest. Finding Gitleaks còn lại không tự coi là fixture test_tools.py:127 đã biết nếu chưa khớp rule/path/commit/fingerprint.

PR70 ghi Hoà đối chiếu R1/R2 final 29/11 lúc 15:36 đạt detection: 8 request ID khớp 9 bản ghi audit và alert đúng. Chờ bộ log/alert nguồn của Hoà; monitoring UID0, retention/rotation, privacy/R3 và ca audit còn thiếu giữ theo dõi. Không đóng toàn bộ R-01 từ kết quả này.

## 5 Bàn giao và tích hợp

1. Khiêm đã review/approve PR #70 và chốt Closed008/010/011 theo phạm vi; BUG012 High/Open. FP-2/OBS-1 giữ Open limitation có owner/thời hạn.
2. PR #70 đã merge 50eeeba, giữ phần Access Matrix và SEC Actual/Evidence Index của Khánh. Hồ sơ cập nhật trên main đã tích hợp #70.
3. Bản tổng hợp nâng 02v1.15, 03v2.4, 04v2.10, 05v0.5, 08v2.3 Draft. Giữ Access Matrix xlsx, SEC01/05/06/07, Evidence Index và bảng functional của Khánh/Trí; bổ sung kết quả SEC03/08 do Nhi báo.
4. Hoà/Chính kiểm audit-test. Nhi gửi PR evidence TLS/scan/R-07 và đề xuất xử lý FP-2. Khánh review phần tổng hợp và giữ rõ các ca chưa chạy theo scope. Không gửi credential hoặc raw log chưa che.
5. T6-01/T6-08/T6-15 giữ In progress, T6-16 Before giữ Done. Tiến độ Excel/Sheet và nội dung Drive cập nhật theo hồ sơ này. Biên bản/GV sign-off và nộp04/05 chưa có nguồn xác nhận mới.

Không chạy VM/Ubuntu/scan mới; không đổi code, rule, threshold, seed, DB, tag hoặc lịch sử Git. Quyết định đóng BUG008/010/011 và phạm vi giữ WAF On dẫn review #70; các mục khác còn mở như đã ghi.


## 6 Bằng chứng bổ sung sau review

Khiêm đã đối chiếu trực tiếp video R-07 (112,133 giây) trên final 701c00c: backup DB/uploads/audit exit 0, checksum 3/3; clone cô lập Network none/không publish port; restore exit 0; before/after khớp 12 bảng, 8 users, 22 tickets, 7 attachments; integrity uploads 12/12 và audit 2/2 entries PASS; main healthy/HTTPS200, cleanup clone/3 volume/restore.env hoàn tất. SHA256 video 0C82F5BCD5C6F674F8156165F3327E9BC87C4A2216EE53217C2681E99E40E4C1. Chưa mở trực tiếp ZIP/dump/archive; chưa đo RPO/RTO/full application DR hoặc xác minh toàn bộ owner/ACL (restore dùng --no-owner --no-privileges).

Bổ sung commit cuối PR #70 d42c186: Chính kích hoạt tài khoản test id 9, Khánh reset ngẫu nhiên và đăng nhập 200; Hoà báo đối chiếu ACTIVATE_USER/ADMIN_RESET_PASSWORD/LOGIN_SUCCESS khớp 3/3 request ID (20:43, 29/11). Log gốc do Hoà lưu ngoài repo; mục account recovery này không thay kiểm audit-test của BUG-HD-012. Chính nạp seed demo tuần 7 lúc 21:00; xoá id 9 còn chờ xác nhận. Số liệu R-07 là snapshot trước thay đổi dữ liệu này.

PR #70 đã review đầy đủ 27 file: 45 operation Access Matrix khớp bảng 02 §5 (hai khác biệt xuống dòng), 7 ảnh đã xem, không thấy token/mật khẩu/IP lab trong thay đổi. Không sửa log nguồn. Không có check CI được cấu hình cho head này; kiểm nội dung thay cho kiểm runtime mới.

Nguồn Nhi trên Google Docs 02 ngày 29/11: SEC03 PASS WITH LIMITATIONS (local), SEC08 PARTIAL; non-root 3/5, quyền .env/TLS/headers/scan còn mở. Đã tìm tên ba ZIP trên Drive nhưng chỉ tìm thấy tham chiếu trong Doc02, chưa có file ZIP nguồn để mở. TLS/scan vẫn ghi theo Nhi, không giả nhận đã đọc report.


Nguồn Nhi mới trên Drive Doc05: `.env` 0664 chưa đạt 0600, `X-Content-Type-Options` còn lặp, non-root 3/5 (frontend master/monitoring còn root); chưa kiểm Kali remote, Docker qua UFW hoặc DB least privilege. Các mục này Open, khác phạm vi BUG-HD-011 HSTS đã đóng. ZIP/report nguồn chưa được mở độc lập.


## Bổ sung sau review PR #74

PR #74 đã được Khiêm review và merge c1d210a; evidence kiểm chứng trên v0.6-final 701c00c ngày 28–29/11. Đã đọc 27 ảnh, 23 audit records và 2 alert records trong gói trích mẫu đã che dữ liệu. Correlation có 15/15 request ID khớp 16 audit records: R1/R2 8/9, recovery 3/3, nghiệp vụ 4/4. Chín bản ghi nghiệp vụ final gồm SLA_BREACHED, COMMENT_ADDED, FILE_UPLOAD_REJECTED, REOPEN_APPROVED và FILE_UPLOADED. R1/R2 detection và phục hồi tài khoản test id 9 PASS trong phạm vi gói; SEC-TC-HD-02/04 vẫn PARTIAL, R-01 OPEN. Mẫu có 22 alias, REQ-018 dùng chung cho LOGIN_FAILED và ACCOUNT_LOCKED; alert không có request ID, đối chiếu qua timestamp/event/rule. Không coi mẫu đã che là raw log đầy đủ. Retention 30 ngày, daily rotation, non-root (monitor UID 0), R3, phê duyệt ngưỡng R2, persistence/JWT lifecycle/lockout expiry và forced password change còn thiếu. Recovery id 9 không thay audit-test của BUG-HD-012, vẫn High/Open. Checkout SHA và backend image ID được chứng minh riêng, chưa xác minh image-to-source manifest. Nguồn: evidence/T6-10/final/README.md và PR #74; log/ảnh gốc được giữ nguyên. Các ghi chú trước đây chờ nguồn Hoà cần đọc cùng bản bổ sung này; chưa chốt security sign-off toàn bộ.

[Nguồn PR #74](https://github.com/Tam3332/P01-IT-Helpdesk/pull/74), [gói evidence đã review](https://github.com/Tam3332/P01-IT-Helpdesk/blob/72691d79cc7867884d0dfe319f93901b5e244f15/evidence/T6-10/final/README.md).

## Bổ sung nguồn Nhi sau review PR 76 — 30/11/2026

PR #76 đã review và merge e2af90f; nguồn runtime vẫn v0.6-final 701c00c. Người tổng hợp đã mở đủ 6 ZIP, kiểm CRC và manifest của các file kèm theo; giữ nguyên byte ZIP nguồn. Bổ sung này thay trạng thái chờ ZIP/TLS/scan/remote Nhi ở các snapshot cũ, không thay kết quả của Hoà hoặc Khánh và không phải lượt chạy VM mới.

§3 / SEC08: nginx -t PASS, 857 rules; gateway digest c95914e1855c41791e6745c2a63864a218f99e04948b64d8b31cb7b29b1ba5b3. TLS 1.2/1.3 enabled, SSL2/3 và TLS1.0/1.1 disabled; TLS PARTIAL vì CBC/static RSA và chứng chỉ self-signed. WAF On, PL1, inbound/outbound 5/4, audit AZ. .env 0664, X-Content-Type-Options lặp và non-root 3/5 còn hạn chế. Remote thấy SSH22 và HTTPS8443 qua Tailscale; không chứng minh SSH chỉ truy cập từ VirtualBox host, cũng không chứng minh mở Internet công cộng. curl -k không xác minh trust chứng chỉ.

Scan final: đối chiếu 4 JSON/image ID, Trivy có 270 HIGH/16 CRITICAL package findings (15 CVE CRITICAL khác nhau); 15 finding CRITICAL có FixedVersion nghĩa là có bản sửa upstream, chưa phải đã sửa trên lab. rc1 cùng snapshot DB có 204 HIGH/18 CRITICAL; gateway tăng 66 HIGH/giảm 2 CRITICAL. DB 27/11 đã quá NextUpdate khi scan final, nên đây là so sánh có kiểm soát, không phải scan với DB mới nhất. Baseline v0.5 external chưa mở độc lập. Không ghi hardening PASS toàn bộ.

Gitleaks v8.30.1: scan 189 commits, exit 1, một generic-api-key tại scripts/waf/tests/test_tools.py:127, commit 2ca3143a8134ff5e370ea898432c87322eb9e5fc. Đã đối chiếu source đúng commit: canary giả lập của PrivacyTests.test_markers_are_reported_without_values, kiểm tra marker không lọt ra báo cáo; test sẵn có chạy lại PASS 1/1. Reviewer triage false positive thủ công. Giữ nguyên scan exit 1/report nguồn; chưa có scan mới hoặc CI xác nhận allowlist. Phân loại này không đóng BUG-HD-012 High/Open còn thiếu audit-test.

§5: R-07 backup/restore dữ liệu PASS trong phạm vi video đã xem và ZIP mới đối chiếu: 12 bảng, 8 users, 22 tickets, 7 attachments; integrity uploads 12/12 và audit 2/2 entries. Manifest evidence kèm theo 6/6 khớp. Ba raw backup database.dump/uploads.tar.gz/audit.tar.gz không nằm trong ZIP công khai; checksum 3/3 là kết quả log/video, chưa tự băm raw backup. Chưa đo RPO/RTO, full application DR, toàn bộ row equality hoặc owner/ACL.

§8 / SEC03: đã có local và Remote Kali cho các ca upload/download được ghi trong gói; valid PNG201, các ca invalid/oversize/limit bị từ chối, owner200/hash khớp, truy cập chéo404. SEC03 PASS WITH LIMITATIONS: chưa bao phủ TTL/revocation/concurrency/malware; traversal bị WAF403 không xác minh backend normalization. Remote audit chính 12 records, oversized riêng 1 record, tổng 13; không cộng lặp. GET/upload401 của token được nguồn mô tả hết hạn chỉ xác minh HTTP401; chưa chứng minh độc lập nguyên nhân expiry hoặc toàn bộ JWT lifecycle.

FP-1: Expect920450 cộng5, numeric Host920350 cộng3, tổng8 dẫn949110; bỏ Expect có 201×3 và correlation tương ứng. FP-2 commentText và OBS-1 vẫn Open limitation; Nhi phân tích exclusion hẹp theo endpoint/field và hostname hợp TLS, Chính triển khai sau review, Khánh retest bình luận hợp lệ cùng XSS/SQLi. Giữ hạn v0.6.1 hoặc 06/12/2026, mốc nào trước; không tự gia hạn do chỉ có tag mới. Không tắt rule toàn cục hoặc nới threshold. SEC02/04 PARTIAL, R-01 OPEN và các thiếu sót retention/rotation/non-root/R3/JWT/lockout của Hoà giữ nguyên; chưa security sign-off.

[PR #76](https://github.com/Tam3332/P01-IT-Helpdesk/pull/76), head đã review `ce356c9b3bfa0a345b098cb87ded0be5cf645d57`, merge `e2af90feee78207be3ceb0cad8878d543b10b801`. Các câu chờ nguồn Nhi ở phần lịch sử được cập nhật bởi mục này; không đổi raw evidence/test status lịch sử.


## Cập nhật Khánh vàT7-01 ngày01/12/2026

01/12: PR78 đã review/merge c0b8b7e, reopen>168h và XSS UI có kết quả30/11. WAF-10 PARTIAL; PR79 merge c07972f, chưa deploy/retestlab. Báo cáo/Acceptance/điều kiện ký tại evidence/T7-01/README.md. Không đổi BUG012High/Open,SEC02/04PARTIAL,R01OPEN,TLS/Trivy/FP2/OBS1.

Nguồn: [PR78](https://github.com/Tam3332/P01-IT-Helpdesk/pull/78), [PR79](https://github.com/Tam3332/P01-IT-Helpdesk/pull/79). Các câu XSS UI/reopen168h chưa chạy ở snapshot cũ được cập nhật bởi mục này. Giữ log/assertion lịch sử.

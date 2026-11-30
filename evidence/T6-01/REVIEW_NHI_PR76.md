# Review nguồn Nhi PR #76 — 30/11/2026

PR #76 đã review và merge e2af90f; nguồn runtime vẫn v0.6-final 701c00c. Người tổng hợp đã mở đủ 6 ZIP, kiểm CRC và manifest của các file kèm theo; giữ nguyên byte ZIP nguồn. Bổ sung này thay trạng thái chờ ZIP/TLS/scan/remote Nhi ở các snapshot cũ, không thay kết quả của Hoà hoặc Khánh và không phải lượt chạy VM mới.

§3 / SEC08: nginx -t PASS, 857 rules; gateway digest c95914e1855c41791e6745c2a63864a218f99e04948b64d8b31cb7b29b1ba5b3. TLS 1.2/1.3 enabled, SSL2/3 và TLS1.0/1.1 disabled; TLS PARTIAL vì CBC/static RSA và chứng chỉ self-signed. WAF On, PL1, inbound/outbound 5/4, audit AZ. .env 0664, X-Content-Type-Options lặp và non-root 3/5 còn hạn chế. Remote thấy SSH22 và HTTPS8443 qua Tailscale; không chứng minh SSH chỉ truy cập từ VirtualBox host, cũng không chứng minh mở Internet công cộng. curl -k không xác minh trust chứng chỉ.

Scan final: đối chiếu 4 JSON/image ID, Trivy có 270 HIGH/16 CRITICAL package findings (15 CVE CRITICAL khác nhau); 15 finding CRITICAL có FixedVersion nghĩa là có bản sửa upstream, chưa phải đã sửa trên lab. rc1 cùng snapshot DB có 204 HIGH/18 CRITICAL; gateway tăng 66 HIGH/giảm 2 CRITICAL. DB 27/11 đã quá NextUpdate khi scan final, nên đây là so sánh có kiểm soát, không phải scan với DB mới nhất. Baseline v0.5 external chưa mở độc lập. Không ghi hardening PASS toàn bộ.

Gitleaks v8.30.1: scan 189 commits, exit 1, một generic-api-key tại scripts/waf/tests/test_tools.py:127, commit 2ca3143a8134ff5e370ea898432c87322eb9e5fc. Đã đối chiếu source đúng commit: canary giả lập của PrivacyTests.test_markers_are_reported_without_values, kiểm tra marker không lọt ra báo cáo; test sẵn có chạy lại PASS 1/1. Reviewer triage false positive thủ công. Giữ nguyên scan exit 1/report nguồn; chưa có scan mới hoặc CI xác nhận allowlist. Phân loại này không đóng BUG-HD-012 High/Open còn thiếu audit-test.

§5: R-07 backup/restore dữ liệu PASS trong phạm vi video đã xem và ZIP mới đối chiếu: 12 bảng, 8 users, 22 tickets, 7 attachments; integrity uploads 12/12 và audit 2/2 entries. Manifest evidence kèm theo 6/6 khớp. Ba raw backup database.dump/uploads.tar.gz/audit.tar.gz không nằm trong ZIP công khai; checksum 3/3 là kết quả log/video, chưa tự băm raw backup. Chưa đo RPO/RTO, full application DR, toàn bộ row equality hoặc owner/ACL.

§8 / SEC03: đã có local và Remote Kali cho các ca upload/download được ghi trong gói; valid PNG201, các ca invalid/oversize/limit bị từ chối, owner200/hash khớp, truy cập chéo404. SEC03 PASS WITH LIMITATIONS: chưa bao phủ TTL/revocation/concurrency/malware; traversal bị WAF403 không xác minh backend normalization. Remote audit chính 12 records, oversized riêng 1 record, tổng 13; không cộng lặp. GET/upload401 của token được nguồn mô tả hết hạn chỉ xác minh HTTP401; chưa chứng minh độc lập nguyên nhân expiry hoặc toàn bộ JWT lifecycle.

FP-1: Expect920450 cộng5, numeric Host920350 cộng3, tổng8 dẫn949110; bỏ Expect có 201×3 và correlation tương ứng. FP-2 commentText và OBS-1 vẫn Open limitation; Nhi phân tích exclusion hẹp theo endpoint/field và hostname hợp TLS, Chính triển khai sau review, Khánh retest bình luận hợp lệ cùng XSS/SQLi. Giữ hạn v0.6.1 hoặc 06/12/2026, mốc nào trước; không tự gia hạn do chỉ có tag mới. Không tắt rule toàn cục hoặc nới threshold. SEC02/04 PARTIAL, R-01 OPEN và các thiếu sót retention/rotation/non-root/R3/JWT/lockout của Hoà giữ nguyên; chưa security sign-off.

## Traceability và toàn vẹn

[PR #76](https://github.com/Tam3332/P01-IT-Helpdesk/pull/76) · head `ce356c9b3bfa0a345b098cb87ded0be5cf645d57` · merge `e2af90feee78207be3ceb0cad8878d543b10b801`. Sáu ZIP giữ byte nguồn; không sửa code/config/DOCX trong PR76. Reviewer chỉ làm rõ ba Markdown. Các file shared đã che token/password, không phát hiện private key hoặc token thực theo kiểm tra đã thực hiện; literal IP topology VirtualBox/Docker còn trong log, không khẳng định không còn mọi IP.

| ZIP | CRC / manifest included | SHA256 |
|---|---|---|
| [EV-HD-23_after_v06_final.zip](https://github.com/Tam3332/P01-IT-Helpdesk/blob/ce356c9b3bfa0a345b098cb87ded0be5cf645d57/evidence/EV-HD-23_after_v06_final.zip) | PASS 73/73 | `5b1b1eccf4b1e08cf9ae2e3b0694a274d8225c0d0e8e10213440f2964eef33a8` |
| [EV-HD-28_after_v06_final.zip](https://github.com/Tam3332/P01-IT-Helpdesk/blob/ce356c9b3bfa0a345b098cb87ded0be5cf645d57/evidence/EV-HD-28_after_v06_final.zip) | PASS 52/52; Trivy22/22 | `0f9bcf6605ddd88ec4f795c11268e0954f06b64a7c7aa9c1117f97204b50f495` |
| [EV-HD-28_after_v06_rc1_public.zip](https://github.com/Tam3332/P01-IT-Helpdesk/blob/ce356c9b3bfa0a345b098cb87ded0be5cf645d57/evidence/EV-HD-28_after_v06_rc1_public.zip) | PASS 29/29; Trivy5/5 | `6e5b74fbef47b535fdb2e71995f6bb874f3d10b5b27648e701fd3071f787225b` |
| [EV-Remote-v06-final.zip](https://github.com/Tam3332/P01-IT-Helpdesk/blob/ce356c9b3bfa0a345b098cb87ded0be5cf645d57/evidence/EV-Remote-v06-final.zip) | PASS 32/32 | `27481b32e1cadad185585971878009835f1747687b29d8177022c16fd3043362` |
| [EV-WAF-Upload-v06-final.zip](https://github.com/Tam3332/P01-IT-Helpdesk/blob/ce356c9b3bfa0a345b098cb87ded0be5cf645d57/evidence/EV-WAF-Upload-v06-final.zip) | PASS 11/11 | `14b44db2b09277a812759bfc233dfc831bf3a3de32b80311b2c5dc4761bc61d7` |
| [EV-Backup-Restore-v06-final-R07.zip](https://github.com/Tam3332/P01-IT-Helpdesk/blob/ce356c9b3bfa0a345b098cb87ded0be5cf645d57/evidence/EV-Backup-Restore-v06-final-R07.zip) | PASS 6/6; 3 raw backup external | `95f1c515dcaa2d86219b9e027cdfedb7ea65cc621e2b9f8eadcaee83bc1c4f79` |

## Phạm vi retest và bàn giao

Remote primary audit12 + oversized riêng1 =13; source login/401 chỉ chứng minh status401, chưa độc lập chứng minh token expiry. WAF config rollback AZ không thay gateway rollback acceptance. So sánh Trivy v0.5 phụ thuộc external P01-security-evidence.zip chưa mở; rc1/final cùng DB giúp so sánh số lượng, không chứng minh hardening là nguyên nhân mọi thay đổi. Không scan lại VM hoặc tạo bằng chứng runtime mới.

T6-04/T6-11 và T6-01/T6-08/T6-15 tiếp tục In progress; không tự đóng từ việc đủ ZIP. T6-16 Before Done giữ nguyên. Hoà giữ SEC02/04 PARTIAL, R01 OPEN; BUG012 audit-test còn thiếu. Các thay đổi native Docs của Hoà ngày30/11 được giữ; bản08 lấy từ Drive mới nhất trước khi thêm receipt.

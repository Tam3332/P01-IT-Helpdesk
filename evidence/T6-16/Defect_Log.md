# Finding Before và trạng thái final ngày 30 tháng 11 năm 2026

**Bản gộp hiện hành04/12:** Đã gộp nguồn Hoà sauPR93 và tiến độSheet74/88Done vào04/06/07/08/Excel. WAF-10PASSscoped03/12, audit/R2mộtrequest theoPR91; SEC-DEMO-02NOTRUN/No-Go. Xem[bản tổng hợp](../T7-01/README.md). Giữcácfinding/trạngtháinghiệmthucònmở.


**Bổ sung audit/R2 PR91 ngày03/12:** Hoà/Chính xác nhậnMATCH1/1 vàR2DETECTED tronglượtSEC-DEMO-01; reviewerđãđối chiếutóm tắt/ảnhHTTP,chưamởJSONLgốc. SEC-DEMO-02No-Go/NOTRUNsau sự kiện20:07 theoHoà,không dùngPR91cấpGo. Xem[biênnhậnbàngiao](../T7-01/REVIEW_PR91_HANDOFF_20261203.md).


**Cập nhật hiện hành03/12:** FP-2/OBS-1 vẫnOpen; ngoại lệ cũ đã hết hiệu lực khi chạm tagv0.6.1 ngày29/11, chưa gia hạn/chấp nhận mới cho bảnB0996a92. Các đoạn ngày29/11 bên dưới là lịch sử, không phải thời hạn còn hiệu lực. Xem [biên nhận thời hạn](../T6-16/FP2_OBS1_DEADLINE_20261203.md).


**Nguồn cập nhật 30/11:** PR #76 đã merge e2af90f, đủ 6 ZIP đã mở và đối chiếu manifest. Gitleaks finding được triage false positive canary, giữ scan exit 1/CI chưa xác nhận; Trivy 270 HIGH/16 CRITICAL còn tồn tại, TLS PARTIAL. Remote Kali đã có kết quả theo từng ca; BUG012 High/Open, SEC02/04 PARTIAL, R01 OPEN. Xem [review Nhi PR76](../T6-01/REVIEW_NHI_PR76.md).

Nguyễn Trọng Khiêm · IA Lead. **Bản cập nhật theo review PR #70 ngày 29/11**; nguồn final PR70 `d42c186f20304745ebbb72adf313e0ed027dd751`. Giữ nguyên CSV/log VA Before26/11 của T6-16; không có lượt test VM mới trong cập nhật này.

| BUG | Severity | Owner | Trạng thái đề xuất | AFTER và điều kiện còn lại |
|---|---|---|---|---|
| BUG-HD-008 | Low lịch sử | Trí/Cường; Khánh retest | Closed ngày 29/11 trong phạm vi evidence đã kiểm | Final701c00c,#66; a/b/c/g401,d200; e1 cũ10/10→401,e2 mới10/10→200; f chỉ unit, legacy có giới hạn |
| BUG-HD-009 | Medium | Chính; Nhi; Khánh; Khiêm chốt | Fixed scoped lab, 04/12/2026 | PR102/104/110: CSP style-src/font-src self, bỏ unsafe-inline và Google Fonts; retest thủ công có phạm vi, chưa chạy lại ZAP10055/toàn bộ UI. Ngoại lệ CSP cũ chấm dứt khi đổi cấu hình; không gia hạn FP-2/OBS-1. |
| BUG-HD-010 | Medium | Cường/Chính; Nhi; Khánh | Closed ngày 29/11 trong phạm vi evidence đã kiểm | #64 self-host; ZAP90003 không còn cảnh báo trong5 lượt; Google CSP allowlist là backlog |
| BUG-HD-011 | Low | Trí/Chính/Nhi; Khánh | Closed ngày 29/11 trong phạm vi evidence đã kiểm | #66; HSTS1 dòng ở200/401/404; ZAP10035 hết; chưa có403 trong bộ đối chiếu |
| BUG-HD-012 | High (lịch sử) | Cường/Chính; Hoà; Khánh; Khiêm chốt | Closed scoped lab, 04/12/2026 | PR109: AFTER15/15 + audit-test401×3; WAF↔app MATCH3/3 theo Hoà/Chính; kiểm kê id1–7/id8–9/id10 có giới hạn nguồn. Không security sign-off. |

## WAF và hardening cần theo dõi

| Mã theo dõi | Phát hiện | Trạng thái và việc tiếp theo |
|---|---|---|
| FP-1 upload | curl Expect920450 cộng5, IP Host920350 cộng3, tổng8 dẫn949110 | Khánh retest bỏ Expect201×3, phân loại do công cụ test; không còn chờ retest upload, chưa sửa rule |
| FP-2 commentText | On chặn bình luận hợp lệ `< > && { }` trả403, chữ thường201 | Open limitation; ngoại lệ cũ đã hết hiệu lực ở mốc tag29/11; chưa gia hạn/chấp nhận mới choB0996a92. PR89 chỉ duyệt điều tra độc lập; Nhi/Chính đề xuất sửa hẹp, Khánh retest sau triển khai được duyệt. |
| OBS-1 | Numeric IP Host thêm3 điểm, không tự chặn mọi request | Open limitation; ngoại lệ cũ hết hiệu lực ở tag29/11, chưa gia hạn. Giữ920350/ngưỡng5/4; Nhi/Chính đề xuất hostname/TLS, Khánh retest; không dùng ngoại lệBUG009. |
| TLS-PARTIAL | Raw sslscan local/remote PR76 xác nhận CBC/static RSA, self-signed; TLS1.2/1.3 enabled | PARTIAL; nguồn đã đối chiếu, chờ xử lý cipher/trust, chưa Accepted |
| SCAN-TRIAGED | PR76: Trivy270 HIGH/16 CRITICAL package findings, 15 distinct critical CVE; Gitleaks1 canary | Gitleaks manual false positive, raw exit1/CI chưa xác nhận; Trivy vẫn Open, có FixedVersion không phải đã fix |

AuditAZ không có phầnH, `rules=[]` không chứng minh không có false positive. Privacy/R3/tài nguyên/rollback/UI403 và smoke On chưa đủ bộ nghiệm thu. Không coi HTTP403 đơn lẻ là WAF_BLOCKED. Theo PR70, Nhi đã trả AHZ tạm thời về AZ; gói này không thay audit parts.

## Nguồn và giới hạn

Đọc [đối chiếu final](../T6-01/REVIEW_FINAL_20261129.md), [báo cáo Before/After](../T6-01/Before_After_Vulnerability_Report.md) và [PR70](https://github.com/Tam3332/P01-IT-Helpdesk/pull/70). Log BUG008/012/gateway/ZAP và checklist được đọc trực tiếp ở head70. Tin Nhi về backup/TLS/scan giữ là xác nhận của Nhi; người tổng hợp đã xem trực tiếp video R-07; chưa mở ZIP và report TLS/scan. Giữ lịch sử BEFORE; quyết định mới dẫn review PR #70, không coi là security sign-off toàn bộ.

T6-16 Before giữ Done; AFTER theo T6-01/T6-02. Bản 04§4–5 và02§8–9 cập nhật theo review #70; giữ02§5,04§3/§6 của Khánh. T6-01/T6-08/T6-15 còn In progress, chưa security sign-off.

## Backlog v0.6.1

BL-v061-01: mã ticket fallback epoch sau xóa dữ liệu (Functional/Low theo Chính), đề xuất Trí/Cường xử lý và Khánh retest gap/concurrency. BL-v061-02: thu hẹp Google Fonts allowlist trong CSP sau self-host, đề xuất Chính/Nhi và Khánh retest. Không tự gán BUG-ID hoặc Approved/Accepted mới; owner/hạn lịch cần nhóm xác nhận.


## Bổ sung sau review PR #70 ngày 29/11/2026

Khiêm xác nhận khi review PR #70 ngày 29/11: giữ WAF On PL1 5/4 trên lab nội bộ final 701c00c. FP-2/OBS-1 còn Open limitation, không phải Fixed hoặc nghiệm thu WAF toàn bộ. Nhi phân tích rule/exclusion hẹp và hostname, Chính triển khai theo review, Khánh retest bình luận hợp lệ cùng XSS/SQLi. Hạn xử lý v0.6.1 hoặc 06/12/2026, mốc nào trước; quyết định hết hiệu lực sớm khi đổi SHA/cấu hình/phạm vi lab. Không đổi rule/threshold trong lượt cập nhật này.

Bổ sung commit cuối PR #70 d42c186: Chính kích hoạt tài khoản test id 9, Khánh reset ngẫu nhiên và đăng nhập 200; Hoà báo đối chiếu ACTIVATE_USER/ADMIN_RESET_PASSWORD/LOGIN_SUCCESS khớp 3/3 request ID (20:43, 29/11). Log gốc do Hoà lưu ngoài repo; mục account recovery này không thay kiểm audit-test của BUG-HD-012. Chính nạp seed demo tuần 7 lúc 21:00; xoá id 9 còn chờ xác nhận. Số liệu R-07 là snapshot trước thay đổi dữ liệu này.

Khiêm đã đối chiếu trực tiếp video R-07 (112,133 giây) trên final 701c00c: backup DB/uploads/audit exit 0, checksum 3/3; clone cô lập Network none/không publish port; restore exit 0; before/after khớp 12 bảng, 8 users, 22 tickets, 7 attachments; integrity uploads 12/12 và audit 2/2 entries PASS; main healthy/HTTPS200, cleanup clone/3 volume/restore.env hoàn tất. SHA256 video 0C82F5BCD5C6F674F8156165F3327E9BC87C4A2216EE53217C2681E99E40E4C1. Chưa mở trực tiếp ZIP/dump/archive; chưa đo RPO/RTO/full application DR hoặc xác minh toàn bộ owner/ACL (restore dùng --no-owner --no-privileges).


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

## Cập nhật BUG-HD-009 trên bản B ngày 03/12/2026

BUG-HD-009 Medium: dòng 07 §8 của nhóm được đọc ngày 03/12 đã ghi Accepted risk riêng lab SHA 0996a92, từ 03/12 đến 23:59 ngày 06/12/2026 giờ Việt Nam; chưa Fixed. Đây là phạm vi mới trong hồ sơ hiện hành, không kế thừa ngoại lệ 28/11 của 701c00c. Hết hiệu lực sớm khi đổi SHA/CSP/phạm vi hoặc đưa ngoài lab. Chính xử lý, Nhi review, Khánh retest trước hạn. Nguồn quyết định là dòng 07 §8 hiện hành; không tạo chữ ký hay coi đây là security sign-off. Không bao gồm FP-2/OBS-1, TLS/Trivy hoặc các finding khác.

Nguồn runtime là tin Chính ngày 03/12 sau reboot khoảng 11:49: source 0996a92; db/backend/frontend/gateway healthy; header GET / trả 200, HSTS max-age=31536000, X-Content-Type-Options nosniff một dòng, X-Frame-Options DENY, Referrer-Policy strict-origin-when-cross-origin. CSP còn style-src 'unsafe-inline' và allowlist Google Fonts, khớp cấu hình source. Chưa tự chạy VM hoặc đối chiếu raw header file trong lượt review này.

Smoke B-ON-0212 được Chính báo chạy 17:16 giờ Việt Nam ngày 02/12: 11 probe GET, 0 lỗi, không xác minh TLS. Tách riêng với kiểm header sau reboot ngày 03/12; chưa nhận smoke-on.json trong dữ liệu cung cấp. Chưa thay kết quả WAF-10 hoặc nghiệm thu TLS bằng smoke này.

Đã hoàn tất đối chiếu cấu hình, xem [review bản B](../T6-01/REVIEW_BUILD_B_20261203.md). T6-16 Before giữ Done; phạm vi Accepted risk bản B đối chiếu dòng 07 §8 hiện hành, không coi finding đã Fixed.

## Tình trạng hạn FP-2/OBS-1 ngày03/12/2026

Ngoại lệ cũ đã hết hiệu lực; hai finding vẫnOpen, chưa chấp nhận hoặc gia hạn mới cho bảnB0996a92. PR89 chỉ duyệt kế hoạch điều tra độc lập; cả19caseNOTRUN. Theo [biên nhận thời hạn](../T6-16/FP2_OBS1_DEADLINE_20261203.md), giữREG-R03 trong bộ retest, không đóng finding hoặc ghi securitysign-off từ việc duyệt kế hoạch. 07§8/Acceptance đã cập nhật, phiên bản07v0.8Draft03/12.

## Bổ sung PR91 và trạng thái demo ngày03/12/2026

PR91: Hoà/Chính xác nhận audit correlation MATCH1/1 cho requestb9dd0a8b9fb3e3683b91e3f86268fd46 (12:57:55VN), AUTHZ_DENIED/VIEW_TICKET,EMPLOYEE,404,DENIED,correlation_id cùngrequest, audit05:57:55.73Z. R2_UNAUTHORIZED_TICKET_ACCESS MEDIUM/DETECTED lúc05:59:23Z(12:59:23VN),event_count3 theo bản tóm tắt Hoà cung cấp. Khiêm đã đối chiếu requestID/thời gian/status với ảnh/logHTTP PR86; bản tóm tắt và ảnh đã được review quaPR91, mergeaa7cf0f.

Chỉ ghi nhận một request theo đối chiếu Hoà/Chính; người tổng hợp chưa mởJSONLgốc. Không suy ra baHTTPrequests độc lập hoặc tất cảrequests đãmatch. Alert không córequestID, chỉ liên hệ theo rule/thời gian/nhóm sự kiện chủ kỹ thuật xác nhận; runtime options/window/actor grouping/baseline/dedup chưa được review độc lập từloggốc. GiữSEC02/04PARTIAL,R01OPEN,BUG012High/Open,FP2/OBS1Open/ngoại lệ cũ hết hiệu lực,TLS/Trivy theo trạng thái hiện hành. Không cộng vào106assertions hoặc60/60 lịch sử, không coi là securitysign-off.

SEC-DEMO-02/T7-03 hiệnNo-Go/maintestNOTRUN theo thông báoHoà: Chính phát hiện5container khởi động lại20:07VN ngày03/12, chưa xác định nguyên nhân;SHA/image không đổi theoChính, chưa cómanifest/logsau sựkiện được reviewer xác minh. Dữ liệuPR91 thuộc lượt12:57–12:59, báo trích20:06:51; không chứng minh ổn định/recovery/persistence sau restart và không cấpGo choT7-03. Tách evidence này khỏiSEC-DEMO-02.

07v0.9/06v0.5Draft03/12. Ngoại lệFP2/OBS1cũhếthiệulực/chưagia hạn theoPR90 không đổi; BUG009giữphạmviriêng.

## Evidence FP-2 isolated nhận ngày 04/12/2026

Đã kiểm ZIP Nhi gửi: checksum 3/3 khớp; 12/12 request khớp giữa CSV và JSON tóm tắt, gồm 4×403 và 8×201. Theo tóm tắt của Nhi, 942230 match `ARGS:json.commentText` ở D01/D02; DNS score5, numeric score8 có thêm920350; 949110 chặn theo ngưỡng. Đổi Host sang DNS không giải quyết block trong kết quả được báo.

Giới hạn: JSON là bản tóm tắt, không phải transaction audit native; chưa có payload/fixture, timestamp và manifest image/config để kiểm chứng nguyên nhân độc lập. Tám score của ca201 là null, không ghi thành0. Chưa có bản sửa/exclusion, triển khai hay regression sau sửa. FP-2 ghi **root cause reported — OPEN**, OBS-1 **OPEN**; ngoại lệ cũ hết hiệu lực, không gia hạn. Giữ On/PL1/5/4; SEC02/04 PARTIAL, R-01 OPEN, BUG012 High/Open. Xem [biên nhận review](../T7-FP2-OBS1/REVIEW_ISOLATED_20261204.md) và [gói nguồn](../T7-FP2-OBS1/isolated-20261204/).

## Quyết định và bằng chứng bổ sung chiều 04/12/2026

BUG-HD-009 **Fixed trong phạm vi lab**, theo PR102 và evidence PR104 đã review. CSP trên trang, API và response 403 có style-src/font-src 'self', bỏ unsafe-inline và Google Fonts. Font trả 200; các màn đã kiểm của ba vai trò không hiện lỗi qua bộ lọc CSP. Chưa chạy lại ZAP10055 hoặc toàn bộ UI/IT Staff, không suy ra hardening PASS. Baseline Chính chụp 15:54 sau test: HEAD/app lab 0996a92, nginx-waf.conf modified có SHA256 `8e3b99c57f7bea9beec121f401b22f8b146d436a57a830a8ee22ffb05e76dbc5`, khớp file tại 820cdb2. Không ghi lab đã checkout 820cdb2. Ngoại lệ CSP cũ kết thúc khi đổi cấu hình, không gia hạn FP-2/OBS-1.

BUG-HD-012 giữ **High/Open**. HTTP audit-test ngày 04/12 **đã chạy**, Console có 401 ×3 theo Khánh; không còn ghi toàn bộ ca NOT RUN. Chờ Hoà đối chiếu LOGIN_FAILED và không có LOGIN_SUCCESS theo tài khoản, khung 08:44–08:48 UTC và phạm vi ảnh hưởng. Không lưu ID client; ảnh không tự xác minh payload/tài khoản, nên audit correlation chưa đạt.

FP-2: PR103 Draft đã bổ sung fixture 6/6, package 14/14 và 12/12 ID giữa trích transaction đã che với CSV. Reviewer chưa mở raw JSONL riêng; historical effective config/access log còn thiếu. Chưa có cấu hình candidate, kiểm cú pháp/thực thi hoặc regression. FP-2/OBS-1 **Open**, 13 ca nghiệm thu NOT RUN, giữ On/PL1/5/4. PR105 giữ retention 30 ngày/rotation chưa xác minh; không suy log 03/12 đã mất từ mốc 29/11. SEC02/04 PARTIAL, R-01 OPEN, SEC-DEMO-02 NOT RUN/No-Go, chưa security sign-off. Xem [biên nhận tổng hợp](../T7-01/REVIEW_FINAL_AFTERNOON_20261204.md).

## Quyết định sau review PR109 ngày 04/12/2026

**BUG-HD-012: Closed trong phạm vi evidence lab; mức độ lịch sử High.** Closed trong phạm vi evidence lab ngày 04/12 theo review PR109. Khánh kiểm mật khẩu cố định cũ: HTTP 401 ×3; Hoà/Chính báo bản trích có 3 LOGIN_FAILED, không LOGIN_SUCCESS và WAF unique_id khớp application correlation_id 3/3 trong 08:44–08:48 UTC. Không có X-Request-Id trình duyệt; reviewer đã kiểm CSV trong gói: checksum 3/3 và WAF↔app MATCH 3/3; chưa mở JSONL gốc. Theo kiểm kê Hoà/Chính: id 1–7 đã rotation dựa trên DB, chưa có Audit Event rotation tương ứng; id 8/9 đã xoá, id 10 tạo sau final. Audit lịch sử chỉ từ 26/11; baseline 08:54:23Z là snapshot sau test. Không mở rộng thành security sign-off, persistence hoặc toàn bộ lịch sử tài khoản.

PR109; evidence/T7-02/bug012_audit_test_20261204/README.md và requests_20261204.txt; evidence/T6-02/retest_list.md. Hoà báo đã kiểm SHA256 gói và checksum 3/3 file; Khiêm review bản tóm tắt, không tự nhận đã kiểm checksum gói gốc.

Giữ SEC02/04 PARTIAL, R-01 OPEN, retention 30 ngày/rotation NOT VERIFIED, FP-2/OBS-1 Open và SEC-DEMO-02 NOT RUN/No-Go; chưa security sign-off toàn bộ.

Quyết định này thay trạng thái High/Open trước đó của đúng BUG012 trong phạm vi đã nêu. Không biến 3 giao dịch audit thành 3 ca chức năng hoặc thêm vào 106 assertions lịch sử. Kết quả IDOR AUTHZ_DENIED/R2 của SEC-DEMO-01 vẫn là nguồn riêng, không nhập với LOGIN_FAILED của ca này. Không đổi số liệu chức năng 43/17/20/31 hoặc trạng thái Done của task.

Nguồn quyết định: [PR109](https://github.com/Tam3332/P01-IT-Helpdesk/pull/109), [evidence audit-test](../T7-02/bug012_audit_test_20261204/README.md). Các đoạn High/Open/NOT RUN có ngày trước đây là lịch sử, đọc cùng quyết định mới này.


## Kiểm trực tiếp gói CSV ngày 04/12

Khiêm đã mở gói nhận sau PR109: checksum nội bộ 3/3 khớp; application CSV có 3 LOGIN_FAILED/FAILURE/401, 0 LOGIN_SUCCESS trong bản trích; WAF CSV có31 dòng (28×200,3×401). Đối chiếu đầy đủ ID/method/URI/status khớp3/3, không phải ID trình duyệt. Gói chỉ có hai CSV và README/SHA256SUMS, không có JSONL gốc hoặc DB snapshot. Giữ Closed scoped lab và các giới hạn khác. Xem [biên nhận kiểm gói](../T7-02/bug012_audit_test_20261204/REVIEW_CSV_PACKAGE_20261204.md).

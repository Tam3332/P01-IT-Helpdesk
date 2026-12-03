# T7-01 Final Report và điều kiện nghiệm thu

Người chủ trì: Nguyễn Trọng Khiêm. Cập nhật01/12/2026. Trạng thái **In progress**, chưa security sign-off/nghiệm thu toàn bộ.

## Phạm vi được giao

07§1 Executive summary,§5 Security results,§7 Work distribution,§9 Handover approval và Acceptance;02§9sign-off;08§3/§5. 09 chỉ giữ tham khảo, không yêu cầu tạo/gộp/nộp PPT theo cập nhật03/12. Nguồn phân công: [Sheet Tuần7, T7-01](https://docs.google.com/spreadsheets/d/18NX_o1GiopEFlLNYtmjXm7pl4dlEY1cn7u21AKC8k7U/edit#gid=295030615&range=A2:R2).

## Báo cáo

P01 giải quyết tiếp nhận và xử lý yêu cầu IT theo bốn vai trò Employee, IT Staff, IT Manager và Admin. Nhóm triển khai quản lý ticket, phân công, SLA, đóng và mở lại phiếu, tệp đính kèm và giám sát bảo mật. Báo cáo này chốt nguồn đã có đến 01/12/2026; giai đoạn tuần 7 đang thực hiện, chưa xác nhận đã hoàn tất toàn bộ bảy tuần.

Bản lab được kiểm là v0.6-final, commit 701c00c9d5b6103fb014b17dc4441c92ccf4e454, WAF On PL1 với ngưỡng 5/4. Khánh bổ sung ca reopen quá 168 giờ và XSS UI ngày30/11 qua PR78. PR79 sửa thông báo tìm kiếm đã merge vào main, chưa có bằng chứng deploy/retest trên lab.

Kết quả hỗ trợ bàn giao nội bộ theo từng phạm vi: các bộ kiểm quyền và nghiệp vụ đã có evidence, BUG008/010/011 đã đóng trong phạm vi retest, R07 khôi phục dữ liệu PASS có giới hạn. BUG012 vẫn High/Open, SEC02/04 và TLS/SEC08 còn PARTIAL, Trivy còn270 HIGH/16 CRITICAL package findings. Nhóm chưa đủ điều kiện security sign-off hoặc nghiệm thu toàn bộ. Bảng Acceptance ở§9 tách kết quả đã đạt và điều kiện còn thiếu.

## Kết quả bảo mật

Threat model theo SecRS§3–6 và SDD§7–8: bảo vệ tài khoản/token, quyền sở hữu ticket, dữ liệu tệp và audit. Biên tin cậy nằm giữa trình duyệt, gateway TLS/WAF, API thực thi RBAC/ownership và DB/uploads/audit. WAF là lớp bổ sung; API tiếp tục kiểm quyền và trạng thái nghiệp vụ.

SEC01/05/06 trên final DetectionOnly: lần lượt9/9,9/9,60/60 assertions. SEC07 API28/28 ở DetectionOnly; khi On, script giữ24 PASS/4 assertion bị gateway403 trước backend. Không cộng kết quả khác chế độ thành số ca duy nhất. Reopen quá168giờ được kiểm riêng30/11:422 REOPEN_WINDOW_EXPIRED, request ID d328246a3a5377ef2434c1b0c33a4815.

XSS UI30/11 trên final On: tạo ticket, bình luận và search payload bị403, người chạy không thấy alert. HTML vô hại201 hiển thị nguyên chuỗi, inspector có &lt;b&gt;. Kết luận PASS trong các luồng đã kiểm. Search403 chưa hiện thông báo trên final cũ, WAF-10 PARTIAL; PR79 đã merge nhưng chờ deploy và retest. Không suy ra backend xử lý an toàn mọi payload đã bị WAF chặn.

PR74 cung cấp R1/R2 detection và audit/alert mẫu đã review. SEC02/04 vẫn PARTIAL, R01 OPEN do retention/rotation/non-root, R3 và các ca JWT/lockout/forced-change còn thiếu. Recovery id9 không thay audit-test của BUG012. PR78 ghi Chính đã xoá tài khoản test id9 ngày29/11 21:33.

PR76: đủ6ZIP/manifest đã đối chiếu. SEC03 PASS WITH LIMITATIONS cho các ca upload/download local và Remote Kali đã chạy. TLS PARTIAL do CBC/staticRSA và self-signed. Trivy270 HIGH/16 CRITICAL package findings,15 CVE critical khác nhau, chưa khắc phục; FixedVersion nghĩa là có bản sửa upstream. Gitleaks1canary được triage false positive thủ công theo source/test; scan gốc exit1 và CI chưa xác nhận. So sánh rc1/final dùng snapshot DB cũ, baselinev05external chưa mở.

R07 data restore PASS có giới hạn:12bảng,8users,22tickets,7attachments; uploads12/12 và audit2/2 entries. Chưa đo RPO/RTO hoặc full application DR, ba raw backup không nằm trong ZIP công khai. FP2/OBS1 Open limitation, giữ On/PL1/5/4/AZ và thời hạn cũ. BUG009 Accepted risk chỉ cho phạm vi lab final701c00c theo quyết định28/11, cần rà hiệu lực trước ký do đã tồn tại tagv0.6.1.

## Acceptance

| Tiêu chí | Evidence | Trạng thái | Reviewer/owner |
|---|---|---|---|
| SEC01/05 và workflow SEC06 | PR70; PR78; evidence/T4-02/ | PASS trong phạm vi đã kiểm,60/60 + ca168h riêng | Khánh chạy; Khiêm review PR70/78 |
| SEC07 API/XSS UI | PR70; PR78; evidence/T5-02/ | PASS scoped; On giữ4assertion403 trong log | Khánh chạy; Khiêm review |
| BUG008/010/011 | PR70; evidence/T6-02/retest_list.md | Closed scoped29/11 | Khánh retest; Khiêm chốt review70 |
| BUG012 credential/audit-test | evidence/T6-16/Defect_Log.md; PR70/74 | High/Open; audit-test còn thiếu, chặn sign-off | Cường/Chính và Hoà bổ sung; Khánh retest |
| SEC02/04 và R01 | PR74; evidence/T6-10/final/README.md | PARTIAL/Open; còn retention/rotation/R3/JWT/lockout | Hoà/Nhi/Chính bổ sung; Khiêm nghiệm thu |
| SEC03 upload/download | PR76; EV-HD-23_after_v06_final.zip; EV-Remote-v06-final.zip | PASS WITH LIMITATIONS; TTL/revocation/concurrency chưa kiểm | Nhi chạy; Khiêm review76 |
| SEC08/TLS/Trivy | PR76; evidence/T1-04/EV-HD-28-summary.md | PARTIAL/Open;270HIGH/16CRITICAL chưa sửa | Nhi/Chính xử lý; Khiêm review |
| Gitleaks privacy-test canary | PR76; source2ca3143 test_tools.py:127 | Manual FP; raw exit1, CI chưa xác nhận | Khiêm triage; chưa có CI mới |
| WAF regression FP2/OBS1 | PR70/76; evidence/T6-15/checklist.csv | Open limitation, hạn cũ cần rà với tagv0.6.1 | Nhi đề xuất; Chính deploy; Khánh retest |
| WAF-10 search error feedback | PR78/79; REVIEW_78_79.md | PARTIAL; mã merge c07972f, chờ lab deploy/retest | Chính triển khai; Khánh retest |
| R07 backup/restore | PR76; EV-Backup-Restore-v06-final-R07.zip | Data restore PASS có giới hạn, RPO/RTO/fullDR chưa kiểm | Chính chạy; Nhi kiểm độc lập; Khiêm đối chiếu |
| BUG009 ngoại lệ CSP | 07§8 hiện hành03/12; REVIEW_BUILD_B_20261203.md | Accepted risk riêng lab B0996a92 từ03/12 đến23:59 06/12/2026 giờ Việt Nam; chưa Fixed; hết hiệu lực khi đổiSHA/CSP/phạm vi hoặc mở ngoài lab | Chính xử lý; Nhi review; Khánh retest |
| FR/demo SE và nộp06/07; không yêu cầu PPT | 01/04; phần07§2/3/4/6; deliverables nhóm | Chưa tổng hợp/nghiệm thu trong T7-01 | Trí chủ trì SE; nhóm/GVHD/bên nhận xác nhận |
| Biên bản Review1/2, phạm vi GVHD, bàn giao | 08§5; T6-08 transfer register | Chưa đủ xác nhận, chưa có chữ ký nghiệm thu | Khiêm/Trí và GVHD/bên nhận |

## Điều kiện ký

Chưa security sign-off toàn bộ. Khiêm đã review nguồn PR70/74/76/78 và mã PR79; đây là xác nhận phạm vi review hồ sơ, chưa phải chữ ký nghiệm thu hoặc xác nhận của GVHD/bên nhận.

Điều kiện chặn: BUG012 High/Open còn audit-test; SEC02/04 PARTIAL và R01 OPEN; TLS/SEC08 PARTIAL, Trivy chưa xử lý; FP2/OBS1 Open; WAF-10 chờ deploy/retest PR79. RPO/RTO/fullDR chưa kiểm không được gộp với data restore PASS. Không tự chấp nhận rủi ro cho các mục này.

BUG009 giữ quyết định lịch sử28/11 cho lab final701c00c. Tagv0.6.1 f71e3a3 đã tồn tại29/11 nhưng chưa có nguồn xác nhận triển khai hoặc quyết định hiệu lực ngoại lệ cho bản mới. Trước ký, Khiêm/Trí cần ghi rõ mốc và phạm vi áp dụng. Không tự kéo dài hạn FP2/OBS1 hoặc chuyển Accepted risk sang bản có PR79.

Khi đủ evidence: owner gửi SHA/image/môi trường/giờ chạy và log gốc đã che dữ liệu, Khánh retest, Khiêm/Trí đối chiếu Acceptance07§9, ghi reviewer/ngày/quyết định từng mục, bên nhận/GVHD xác nhận phạm vi và biên bản. T7-01 tiếp tục In progress trong khi chờ những điều kiện này.

## Bản tài liệu

02 v1.18 Draft / 01-12-2026, 04 v2.13 Draft / 01-12-2026, 07 v0.2 Draft / 01-12-2026, 08 v2.6 Draft / 01-12-2026, 09 v0.2 Draft / 01-12-2026. Giữ03v2.6/05v0.7;06 và các phần SE07§2/3/4/6 do owner tiếp tục. Nội dung07§8 đang có trên Drive được giữ, chỉ cập nhật dòngWAF-10 cho đúng trạng thái79đãmerge.

Nội dung slide6/11/12 đã soạn trong09_Final_Presentation_Outline.docx được giữ làm tham khảo. Theo chỉ đạo nhóm trưởng03/12, không tiếp tục tạo/gộp/nộp PowerPoint; không coi thiếu deck là mục còn chờ.

## Việc còn phụ thuộc

1. Chính deployfrontend cóPR79, gửi SHA/image/time/evidence. Khánh retest WAF-10.
2. Hoà/Chính bổ sung audit-test BUG012. Nhi tiếp tục FP2/OBS1 và hardening; Hoà hoàn thiện các thiếu sót SEC02/04/R01.
3. Khiêm/Trí rà hiệu lực mốcv0.6.1 trước ký ngoại lệ, hoàn thiện biên bản/phạm viGVHD và xác nhận bên nhận. Không tự gia hạn đến06/12.
4. Trí/nhóm gộp các phần SE,06 và07, kiểm tra chéo trước nộp; không yêu cầu deck PPT. Không ký hoặc ghi tên người khác vào ô đã phê duyệt.



## Cập nhật02/12/2026

02/12: main vẫn0996a92 sauPR80. PR79 đã merge c07972f, chưa thấy evidence mới xác nhận deploy/retestlab nên WAF-10 còn PARTIAL. PR81 của Cường Open, headb5a2bdc: tác giả báo dev165/165 trênmain0996a92 ngày01/12, chưa merge và chưa phải kết quả chạy trênlab; không dùng để thay bộassertions hoặc sign-off đang có. Không merge PR81 trong lượt review procedure này.

T7-03 In progress: đã có nội dung06§4,07§5 và09slide7, procedure được review có điều kiện. Live demo tuần7 NOT RUN/chưa có evidence mới xác nhận. Giữ SEC-TC-HD-02/04 PARTIAL, R-01 OPEN, BUG-HD-012 High/Open; procedure và Account Recovery không thay audit-test BUG012. T7-01 vẫn In progress, chưa security sign-off.

Chi tiết: [reviewprocedureT7-03](../T7-03/PROCEDURE_REVIEW_20261202.md), [cậpnhậthômnay](../T7-03/DAILY_20261202.md). Phiênbản06v0.2/07v0.3/08v2.7/09v0.3Draft,02/12. Chỉ nội dung đãsoạn, chưa cólive/sign-offmới.

## Phần Khiêm đã hoàn thành và thông tin bản B ngày 03/12/2026

03/12: Khiêm đã hoàn tất tổng hợp các nguồn PR70/74/76/78, review mã PR79, bộ hồ sơ PR80/82 và review procedure T7-03. Đã đối chiếu CSP bản B do Chính gửi với source 0996a92 và 701c00c: policy giống nhau, BUG009 chưa Fixed. Đây là phần review/tổng hợp đã xong; không đồng nghĩa toàn bộ task đã nghiệm thu.

Nguồn runtime là tin Chính ngày 03/12 sau reboot khoảng 11:49: source 0996a92; db/backend/frontend/gateway healthy; header GET / trả 200, HSTS max-age=31536000, X-Content-Type-Options nosniff một dòng, X-Frame-Options DENY, Referrer-Policy strict-origin-when-cross-origin. CSP còn style-src 'unsafe-inline' và allowlist Google Fonts, khớp cấu hình source. Chưa tự chạy VM hoặc đối chiếu raw header file trong lượt review này.

Smoke B-ON-0212 được Chính báo chạy 17:16 giờ Việt Nam ngày 02/12: 11 probe GET, 0 lỗi, không xác minh TLS. Tách riêng với kiểm header sau reboot ngày 03/12; chưa nhận smoke-on.json trong dữ liệu cung cấp. Chưa thay kết quả WAF-10 hoặc nghiệm thu TLS bằng smoke này.

BUG-HD-009 Medium: dòng 07 §8 của nhóm được đọc ngày 03/12 đã ghi Accepted risk riêng lab SHA 0996a92, từ 03/12 đến 23:59 ngày 06/12/2026 giờ Việt Nam; chưa Fixed. Đây là phạm vi mới trong hồ sơ hiện hành, không kế thừa ngoại lệ 28/11 của 701c00c. Hết hiệu lực sớm khi đổi SHA/CSP/phạm vi hoặc đưa ngoài lab. Chính xử lý, Nhi review, Khánh retest trước hạn. Nguồn quyết định là dòng 07 §8 hiện hành; không tạo chữ ký hay coi đây là security sign-off. Không bao gồm FP-2/OBS-1, TLS/Trivy hoặc các finding khác.

Xem [phần đã hoàn thành và điều kiện còn chờ](HOAN_THANH_KHIEM_20261203.md). Các câu chờ deploy PR79 ở mục lịch sử được cập nhật bởi tin Chính báo bản B đã deploy; WAF-10 vẫn chờ retest UI, không thay bằng smoke GET. Không tự ghi Done/PASS toàn bộ hoặc phê duyệt thay người dùng.

## Thay đổi phạm vi tuần7 ngày03/12/2026: bỏ PPT

03/12/2026: theo chỉ đạo nhóm trưởng do Khiêm chuyển (tin nhắn 12:43: “@All bỏ làm ppt đi”), bỏ yêu cầu tạo/gộp/nộp deck PowerPoint trong tuần 7. Tài liệu 09 và nội dung slide đã soạn được giữ làm tham khảo, không còn là đầu ra bắt buộc hay lý do giữ task chưa hoàn thành. Các đầu ra 06, 07, 02 §9, 08, demo/evidence và nghiệm thu vẫn giữ theo phạm vi từng task.

T7-01: Trí/nhóm hoàn thiện các phần SE và hồ sơ final; Hoà/Chính gửi evidence demo; hoàn tất các quyết định ngoại lệ còn lại và xác nhận nghiệm thu/bàn giao. Không chờ tạo/gộp/nộp PPT; 09 chỉ tham khảo. Không đổi trạng thái task chỉ vì bỏ PPT; chốt theo các đầu ra còn lại.

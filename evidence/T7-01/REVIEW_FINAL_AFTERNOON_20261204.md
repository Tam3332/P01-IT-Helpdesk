# Review hồ sơ chiều 04/12/2026

Reviewer: Khiêm (Tam3332). Phạm vi: tài liệu/evidence và quyết định finding. Không thực hiện VM, deploy hoặc DB trong lượt này.

## PR và nguồn đã kiểm

| Nguồn | Kết quả |
|---|---|
| PR100, head 3cadd116 | Đã mở 5 ảnh UI dev, merge 026a25b. Ảnh không tự xác minh HTTP status, SHA hoặc request ID. Hai dòng audit cùng phút không chứng minh hai lượt kiểm riêng. |
| PR102, merge 820cdb2 | Đã đối chiếu hai dòng CSP trong nginx.conf/nginx-waf.conf; không đổi quy tắc WAF. |
| PR104 | Đã đọc 19 file và mở 10 ảnh. Chỉnh hai đoạn correlation/retention ở e22965e, merge 85cd468. |
| PR105, head 185c1c6 | Merge 4f0160c. Chỉ ghi giới hạn retention theo thông tin nhóm báo, chưa xác minh độc lập. |
| PR106 | Bản 856dc14 được yêu cầu sửa. Bản 4944e6e được review lại, merge 13714ce. Nội dung ngoài phạm vi và media của hai DOCX được giữ. |
| PR103 Draft, head e7eeecc | Kiểm package 14/14, fixture 6/6, 12/12 ID giữa trích transaction/CSV. Đã COMMENT; giữ Draft, chưa merge hoặc duyệt triển khai. |

## Số liệu Trí và phần Cường

111 TC-ID trong 113 dòng, có 2 dòng trống: **43 lab HTTP, 17 chỉ HTTP lab còn audit/DB/FE giữ dev, 20 dev, 31 PASS/Pass baseline**. Nhóm 43 gồm 17 ca Newman trước CSP PR102 và 26 ca script biên sau PR102. Trong nhóm 20 dev có 14 ca chưa chạy lab và 6 ca cần làm rõ hoặc thuần audit. Không quy đổi 65 request Newman thành 65 TC; không nâng P2 E2E, full audit hoặc toàn bộ 111 ca lên PASS lab. Nguồn là báo cáo Trí; reviewer chưa mở raw Newman JSON/HTTP/audit VM.

Sáu ca giữ dev và ghi giới hạn lab: 04.02 mong 201 nhưng nhận 403; 04.10 chưa đọc audit; 06.03 khác điều kiện priority; 06.04(b) nhận 422 thay 404; 07.04 dùng sai role, nhận 403 trước state machine; 13.05 payload SQLi nhận 403 thay 200. Cần retest đúng điều kiện/đối chiếu Expected. Nhãn PASS dev không có nghĩa PASS trên lab.

04 giữ kết quả dev và link ảnh Cường PR100, tách Actual lab của Trí. 06 §2 có bảng 25 hàng, §5 có FAQ; 07 §3 đã có phần Cường trên main. Nội dung khớp Drive và 32 media của 06 trùng checksum, nên không ghi đè. 05 chỉ bổ sung §7 theo bản B, reset-password, WAF-10 và Access Matrix v1.5; giữ nguyên §6 Hoà và các mục khác. Native 05 bỏ câu fallback DetectionOnly trùng/chưa được duyệt; không thực hiện đổi mode.

## Quyết định security

BUG009 Fixed trong phạm vi lab ngày 04/12. Đã mở ảnh header trang/API/403, font và Console ba vai trò: CSP self, không unsafe-inline/Google Fonts. Chưa chạy lại ZAP hoặc toàn bộ UI. Hash file gateway `8e3b99c57f7bea9beec121f401b22f8b146d436a57a830a8ee22ffb05e76dbc5` khớp file tại 820cdb2. Capture 15:54 sau test, HEAD lab 0996a92 với file modified; image c95914e không đổi. Không ghi lab đã checkout 820cdb2.

BUG012 High/Open: HTTP audit-test đã chạy, 401 ×3 theo Khánh, phần audit/tài khoản còn chờ Hoà. Ba sự kiện AUTHZ_DENIED theo tóm tắt server, client correlation vẫn chỉ 1/3. Giữ SEC02/04 PARTIAL, R-01 OPEN, SEC-DEMO-02 NOT RUN/No-Go; chưa security sign-off.

FP-2/OBS-1 Open, ngoại lệ cũ hết hiệu lực. PR103 có trích transaction được chuẩn hóa/redact và manifest thu sau isolated run; raw log riêng, historical effective config và access log chưa được review độc lập. Đề xuất chỉ rule 942230, POST comments, ARGS:json.commentText. Chưa có cấu hình candidate/hash, xác minh ID duy nhất, kiểm cú pháp/thực thi và SQLi/XSS/negative controls. Không áp exclusion hoặc nhờ Khánh retest bản sửa chưa triển khai.

## Bản gộp và xác minh

01 v1.7, 02 v1.21, 04 v2.17, 05 v0.9, 07 v0.11 Draft. Excel chỉ cập nhật 41 ô phiên bản, giữ trạng thái task, công thức, validation và cấu trúc. 03/06/08 không đổi. Native Docs được sửa cục bộ cùng ID, có revision guard và đọc lại. Raw 01 thay byte cùng ID, kiểm MD5. Kiểm nội dung ngoài phạm vi, media, bản render Word và Excel trước khi xuất bản. Không có test lab mới từ reviewer.

# Bảng chốt trạng thái hồ sơ Final Review ngày 04/12/2026

Bản đối chiếu từ main 6993a92 sau PR81/95/96/97, bổ sung bản 01/03 Trí gửi và kết quả chủ sở hữu cập nhật trên 04 Drive ngày 04/12. Phiên bản dưới đây là bản đang có, không phải xác nhận đã nộp hoặc đã Approved toàn bộ.

Reviewed xác nhận đã rà nội dung của đúng tài liệu/phiên bản trong phạm vi ghi nhận. Security sign-off và Approved/biên bản GVHD là các quyết định riêng. Trước khi nộp, Khiêm cập nhật trạng thái từng bản theo nguồn review thực tế; không chuyển đồng loạt10file chỉ để hợp thức hóa hồ sơ.

| Mã | Phiên bản hiện hành | Trạng thái hồ sơ | Người phụ trách | Việc cần chốt |
|---|---|---|---|---|
| 00 | v0.2 / 04-12-2026 | Reviewed hướng dẫn/danh mục | Khiêm | Đã sửa GVHD, vai trò, danh mục/PPT và hướng dẫn chốt bản nộp; không thay phê duyệt hệ thống. |
| 01 | v1.7 Draft / 04-12-2026 | Draft / §9 đã đối chiếu bản sửa PR106 | Trí; Khiêm review/gộp | 111 TC-ID: 43 lab HTTP, 17 chỉ HTTP lab còn audit/DB/FE giữ dev, 20 dev, 31 baseline. Chưa full regression, P2 E2E hoặc sign-off. |
| 02 | v1.22 Draft / 04-12-2026 | Draft / cập nhật quyết định CSP có phạm vi | Khiêm + IA/SE | BUG012 Closed scoped lab sau PR109; ghi rõ nguồn chủ sở hữu và giới hạn. Giữ các kết quả/limitation khác, chưa security sign-off. |
| 03 | v2.7 Draft / 04-12-2026 | Draft / bản Trí gửi đã review | Trí + SE/IA; Khiêm gộp | Đã bỏ hai dòng mẫu §1/§2, cập nhật footer; giữ toàn bộ nội dung IA và giới hạn kiểm chứng hiện hành. |
| 04 | v2.18 Draft / 04-12-2026 | Draft / gộp Trí và ảnh Cường | Khánh + Trí/Cường; Khiêm gộp | BUG012 Closed scoped lab sau PR109; ghi rõ nguồn chủ sở hữu và giới hạn. Giữ các kết quả/limitation khác, chưa security sign-off. |
| 05 | v0.9 Draft / 04-12-2026 | Draft / §6 Hoà và §7 Cường đã gộp | Hoà §6; Cường §7; các mục khác theo owner | Giữ §6 từ PR99. §7 thêm phạm vi bản B, reset-password, WAF-10, Access Matrix v1.5. Không thực hiện fallback DetectionOnly; các mục khác tiếp tục đối chiếu theo owner. |
| 06 | v0.6 Draft / 04-12-2026 | Draft / gộp và review qua PR94 | Trí/Khánh/Hoà; Khiêm gộp | SEC-DEMO-01 tập dượt có kết quả scoped; SEC-DEMO-02 NOT RUN/No-Go. Chốt review bản nộp và trạng thái theo nguồn mới nếu có. |
| 07 | v0.12 Draft / 04-12-2026 | Draft / số liệu và quyết định 04/12 đã cập nhật | Trí + Khiêm; nhóm cung cấp nguồn | BUG012 Closed scoped lab sau PR109; ghi rõ nguồn chủ sở hữu và giới hạn. Giữ các kết quả/limitation khác, chưa security sign-off. |
| 08 | v2.11 Draft / 04-12-2026 | Draft / gộp và review qua PR94 | Khiêm + các thành viên | Giữ tiến độ theo Sheet:74/88Done tại PR94; owner cập nhật task/evidence mới trước chốt nộp. |
| 09 | v0.3 Draft / 02-12-2026 | Tham khảo, không yêu cầu PPT | Nhóm | Giữ outline/lịch sử; không coi thiếu PPT là điều kiện chặn. |

## Các nguồn đang chờ trong ngày04/12

- Trí đã gửi 01 v1.6/03 v2.7. Khiêm đã review, gộp và sửa số ca/phạm vi dev/lab cùng 04 v2.16; chờ chốt review bản nộp và ảnh retest của ba ca mới. Không còn chờ Trí sửa địa chỉ lab hoặc hai dòng mẫu.
- PR81 của Cường đã merge 9929024 trong lúc gộp ghi nhận Access Matrix v1.5: README backend và evidence surefire 165/165 dev đã vào main. Chưa dùng 165/165 dev làm kết quả lab hoặc security sign-off; Cường cập nhật trạng thái T7-06 theo phạm vi đầu ra.
- Chính dự kiến triển khai CSP khoảng16:00 theo Khánh, chưa phải kết quả đã thực hiện. Cần SHA/image, nginx-t và header thật để Khánh retest; cập nhật T6-07/T6-14/T7-07.
- Nhi báo tiến độ FP-2/OBS-1 trước15:00 nếu không kịp. Hai mục hiệnOpen, ngoại lệ cũ hết hiệu lực; không tự kéo dài hạn hoặc đổi rule/threshold. Cập nhật T6-11/T7-04.
- Hoà/Cường/Chính bổ sung audit-test BUG012 nếu chạy được và Khánh retest. Nếu chưa có kết quả,07 giữHigh/Open,NOTRUN và điều kiện chặn sign-off; cập nhật T6-03/T6-10/T7-03.
- 05 §6: đã nhận phần Hoà cập nhật ngày 04/12 trên Drive, gộp và đối chiếu PR74/91/92/93. Các mục khác tiếp tục gửi theo chủ sở hữu, đúng SHA/image/ngày chạy, tách Actual và NOT RUN.

Không có thay đổi runtime hoặc kết quả kiểm thử mới từ việc cập nhật bảng này. Các mốc15:00/16:00 là yêu cầu phối hợp04/12 theo tin Khánh, không phải thời gian đã deploy/test. Bộ hồ sơ hiện hành và giới hạn xem[evidence/T7-01/README](../evidence/T7-01/README.md).


## Bổ sung Access Matrix v1.5 ngày04/12

Access Matrix v1.5 – 04/12/2026: bổ sung đối chiếu bản B, không đổi quyền. PR #95 đã được Khiêm review và merge 9ced5e9: Sheet1 giữ nguyên 180 ô quyền, 45/45 operation khớp mapping controller trên main 7265453. Bản B 0996a92 có IDOR 404/đối chứng 200 và WAF-10 PASS scoped theo PR86; audit MATCH 1/1 theo tóm tắt Hoà/Chính đã che ở PR91, reviewer chưa mở JSONL gốc; R2 DETECTED không có request ID riêng. Không chạy lại toàn bộ SEC-TC trên bản B; giữ SEC02/04 PARTIAL, R01 OPEN, BUG012 High/Open và các finding/ngoại lệ theo 07. Nguồn: docs/P01_Access_Matrix.xlsx, sheet “Đối chiếu bản B 03-12”; evidence/T7-02/.


## Review bản 01/03 Trí gửi ngày 04/12

Bảng 04 §2 có 111 mã TC-HD duy nhất trong 113 dòng dữ liệu, gồm 2 dòng trống. Sau cập nhật của chủ sở hữu trên 04 Drive ngày 04/12, nhãn ghi 80 PASS trên dev và 31 PASS không có hậu tố môi trường. Ba ca 05.04, 05.06 và 13.03 mới được cập nhật PASS dev, chờ người tổng hợp đối chiếu ảnh retest. Không mặc định nhãn PASS là full regression lab.

Đã review bản 01 v1.6 và 03 v2.7 của Trí, sửa số đếm và các câu về phạm vi kiểm thử trước khi gộp. Bộ 165/165 là kiểm thử backend trên dev riêng (PR #81). lab-check chỉ kiểm đăng nhập, không kiểm lockout. P2 có evidence dev/v0.5 UI, chưa đủ căn cứ ghi E2E trên final. Xem [biên nhận review](../evidence/T7-01/REVIEW_TRI_01_03_20261204.md).


## Bổ sung chiều 04/12 sau PR100/102/104/105/106

Đã đối chiếu ảnh Cường và bản sửa của Trí. 06 §2/§5 và 07 §3 Cường gửi đã có trên main; nội dung khớp Drive, 32 media của 06 trùng checksum nên giữ nguyên. PR106 đã sửa và được merge với số liệu 43/17/20/31. Hai báo cáo lab là nguồn chủ sở hữu; reviewer chưa mở raw Newman JSON, HTTP hoặc audit VM.

CSP BUG009 Fixed trong phạm vi lab sau PR102/104. Lab vẫn HEAD/app 0996a92, file nginx-waf.conf modified có hash khớp file tại 820cdb2; không ghi lab đã checkout 820cdb2. Chưa chạy lại ZAP10055. Audit-test BUG012 có 401 ×3 phía trình duyệt, còn chờ Hoà đối chiếu theo tài khoản/giờ, chưa đóng bug. Ba sự kiện AUTHZ_DENIED theo tóm tắt server; chỉ 1/3 có ID client đối chứng.

PR105 ghi giới hạn retention; mốc 29/11 09:50 không chứng minh mất log 03/12. PR103 đã review package 14/14, fixture 6/6 và 12/12 ID giữa trích transaction/CSV; vẫn Draft. Chưa có cấu hình candidate, kiểm cú pháp, thực thi hoặc regression. FP-2/OBS-1 Open; SEC02/04 PARTIAL, R-01 OPEN; SEC-DEMO-02 No-Go/NOT RUN. Không đổi trạng thái Done của task từ việc gộp hồ sơ.

Chi tiết: [biên nhận review chiều 04/12](../evidence/T7-01/REVIEW_FINAL_AFTERNOON_20261204.md).


## Cập nhật sau PR109 ngày 04/12

Closed trong phạm vi evidence lab ngày 04/12 theo review PR109. Khánh kiểm mật khẩu cố định cũ: HTTP 401 ×3; Hoà/Chính báo bản trích có 3 LOGIN_FAILED, không LOGIN_SUCCESS và WAF unique_id khớp application correlation_id 3/3 trong 08:44–08:48 UTC. Không có X-Request-Id trình duyệt; reviewer chưa nhận/mở gói tar.gz hoặc JSONL gốc độc lập. Theo kiểm kê Hoà/Chính: id 1–7 đã rotation dựa trên DB, chưa có Audit Event rotation tương ứng; id 8/9 đã xoá, id 10 tạo sau final. Audit lịch sử chỉ từ 26/11; baseline 08:54:23Z là snapshot sau test. Không mở rộng thành security sign-off, persistence hoặc toàn bộ lịch sử tài khoản.

Giữ SEC02/04 PARTIAL, R-01 OPEN, retention 30 ngày/rotation NOT VERIFIED, FP-2/OBS-1 Open và SEC-DEMO-02 NOT RUN/No-Go; chưa security sign-off toàn bộ. Hồ sơ: 02 v1.22, 04 v2.18, 07 v0.12 Draft. 12 BUG-HD đã Closed/Fixed theo từng phạm vi; các finding scan và limitation vận hành vẫn mở. Các mục yêu cầu bổ sung audit-test ở ghi chú trước đây được thay bằng quyết định này; không xoá lịch sử.

# Finding Before và trạng thái đối chiếu ngày 28 tháng 11 năm 2026

Nguyễn Trọng Khiêm · IA Lead. Dữ liệu VA Before ngày 26/11 giữ nguyên trong CSV/log gốc, build v0.5-mvp 35c573d trên Ubuntu cá nhân. Bảng dưới cập nhật trạng thái xử lý sau đó, không đổi kết quả Before thành AFTER.

Cập nhật sau xác nhận deploy ngày28/11: tag v0.6-final trỏ701c00c (đã đối chiếu remote); PR #69 head97ca96d có ảnh deploy/header và ghi chú rotation 7 tài khoản. Không có lượt test VM độc lập trong review này; kết quả Chính cung cấp được ghi riêng với phần chờ Khánh retest.

| BUG_ID | Severity hiện hành | Owner | Status ngày 28/11 | Evidence / điều kiện còn lại |
|---|---|---|---|---|
| BUG-HD-008 | Low lịch sử; phần role/biên giây còn theo dõi | Trí/Cường sửa; Chính deploy; Khánh retest | Đã deploy theo Chính; chờ Khánh retest, vẫn Open/chưa Accepted/Closed | #66 có trong final 701c00c, ảnh #69 khớp SHA. Chờ e1 token cũ cùng giây 401, e2 token mới cùng giây 200 và phiên legacy thiếu iatMs; giữ BEFORE rc1 riêng |
| BUG-HD-009 | Medium | Chính cải thiện; Nhi review; Khánh retest | Accepted risk riêng lab v0.6-final; chưa Fixed | Khiêm duyệt28/11; nay gắn SHA 701c00c và CSP thực trong ảnh #69, vẫn unsafe-inline/Google allowlist. Hết hiệu lực khi đổi SHA/CSP/phạm vi hoặc đến v0.6.1 theo 02§8.2; không bao gồm WAF On |
| BUG-HD-010 | Medium | Cường/Chính; Nhi review | Fix có trong final; chờ Network/ZAP lab, chưa Closed | #64 self-host font có trong SHA 701c00c. CSP còn Google allowlist không tự chứng minh còn tải font Google; dọn policy là backlog riêng, chờ evidence final |
| BUG-HD-011 | Low | Trí sửa backend; Chính deploy; Nhi/Khánh retest | AFTER triển khai: Chính báo PASS/ảnh3 URL; chờ Khánh xác nhận đóng, chưa Closed | #66 có trong final. Ảnh #69: / → 200, tickets → 401, swagger → 404 mỗi URL một HSTS max-age=31536000; response 403 chưa có trong ảnh |
| BUG-HD-012 | High, Khiêm duyệt28/11 | Cường sửa BE/seed; Chính deploy/rotation; Nhi phối hợp; Khánh retest | Chính xác nhận rotation 7 tài khoản; chờ Khánh AFTER, giữ High/Open/không Accepted | Final701c00c có #57/#60/#67. #69 ghi6 tài khoản seed + audit-test đã đổi trên DB hiện có, giữvolume/không down-v; mật khẩu cũ401 và phiên cũ thu hồi theo Chính. Chưa có retest đầy đủ của Khánh |

Nguồn tổng hợp: [báo cáo T6-01 cập nhật sau merge](../T6-01/Before_After_Vulnerability_Report.md), [PR #66](https://github.com/Tam3332/P01-IT-Helpdesk/pull/66), [#67](https://github.com/Tam3332/P01-IT-Helpdesk/pull/67), [#61](https://github.com/Tam3332/P01-IT-Helpdesk/pull/61), [#63](https://github.com/Tam3332/P01-IT-Helpdesk/pull/63), [#64](https://github.com/Tam3332/P01-IT-Helpdesk/pull/64). [Quyết định IA 28/11](../T6-01/REVIEW_DECISIONS_20261128.md) giữ snapshot khi lập #65; trạng thái merge mới theo bảng trên.

## Điều kiện chờ sau deploy final

Chính đã cung cấp tag/SHA final 701c00c, ngày28/11, image/digest trong PR #69 và ảnh DetectionOnly 5/4; báo rotation 7 tài khoản giữvolume, mật khẩu cũ401, thu hồi phiên cũ. Cần Khánh retest đúng build và bổ sung Actual/Status/evidence; không đổi kết quả deploy/rotation do Chính xác nhận thành bộ AFTER độc lập đã PASS.

BUG008 còn yêu cầu kiểm phiên legacy thiếu iatMs. BUG012: Chính xác nhận đã rotation 7 tài khoản (6 tài khoản seed và audit-test), thay cho thông tin6tài khoản trước đó; nếu có tài khoản từng reset trống ngoài danh sách, phải đối chiếu thêm kiểm kê. Việc rotation không thay các ca reset/token/chunk final. Không ghi credential vào repo. Dữ liệu/tài khoản test cũ của Khánh đã được Chính báo dọn; Khánh chuẩn bị lại dữ liệu kiểm thử.

## Lịch sử và giới hạn

VA Before đã được duyệt xuất bản 26/11; việc xuất bản không phải chấp nhận residual risk. Giữ finding 009/010/011 theo nguồn ZAP và triage, không khẳng định XSS/CDN compromise. Quyết định Accepted risk mới chỉ áp dụng riêng BUG009 với giới hạn trên, không bao gồm 008/010/011/012 hoặc toàn hệ thống.

BUG012 ban đầu là Medium đề xuất theo đọc source ngày 26/11; evidence VM của Khánh ngày 27/11 là căn cứ nâng High. [Hồ sơ credential](BUG-HD-012_Fixed_Credential.md) giữ lịch sử review trước #67, cần đọc cùng trạng thái mới ở bảng trên. Không dùng kết quả rc1/WAF none để đánh PASS final/WAF. T6-01/T6-02 vẫn In progress; hai DOCX 02/04 để Khánh cập nhật riêng.

## Evidence triển khai đã tiếp nhận

[PR #69](https://github.com/Tam3332/P01-IT-Helpdesk/pull/69) tại `97ca96d206148c9be165501e5e04c2bd3c4bc028` còn mở khi review. Hai ảnh trạng thái/header hỗ trợ kết quả SHA, health, nginx-t, DetectionOnly 5/4 và HSTS một dòng ở ba URL. Ghi chú deploy xác nhận rotation 7; log build/preflight/smoke 11/11/lab-check exit 0 giữ ngoài repo. Hai ảnh P3 hỗ trợ UI gửi/từ chối, không đại diện toàn bộ E2E4 role. Xem [bảng nguồn và giới hạn](../T6-01/Before_After_Vulnerability_Report.md#9-evidence-deploy-final-từ-pr-69).

WAF vẫn DetectionOnly, On chưa chạy; smoke11 GET không phải toàn bộ15 ca WAF. `/actuator/health` UP là kiểm nội bộ backend, không phải endpoint public qua gateway. Monitoring Up chưa xác nhận alert/R3/retention. T6-01/T6-02 vẫn In progress, chưa sign-off mới.

## Backlog v0.6.1 (đề xuất)

Các mục dưới là backlog do Chính đề nghị, chưa phải finding VA mới, chưa cấp BUG-ID hoặc tự đánh Accepted risk. Owner/hạn lịch cần nhóm xác nhận.

| Mã tạm | Nội dung / mức độ | Căn cứ | Hướng xử lý và tiêu chí retest | Owner đề nghị / trạng thái |
|---|---|---|---|---|
| BL-v061-01 | Mã ticket fallback sang epoch 13 chữ số sau xóa dữ liệu; Functional, Low theo Chính | Chính báo trên lab final; ảnh Employee P3 trong #69 có mã dạng epoch. [TicketService.generateTicketNumber](https://github.com/Tam3332/P01-IT-Helpdesk/blob/701c00c9d5b6103fb014b17dc4441c92ccf4e454/src/backend/src/main/java/com/ojt/p01/service/TicketService.java#L779) dùng COUNT + 1, lặp 10 lần cùng candidate nếu trùng rồi fallback currentTimeMillis | Trí/Cường xác nhận contract; dùng cơ chế cấp số bền vững/atomic phù hợp. Retest sau xóa ticket/gap và tạo song song, giữ tính duy nhất và format; không tự sửa mã ticket đã cấp. Chính báo luồng cơ bản vẫn chạy, ảnh không chứng minh concurrency/uniqueness mọi trường hợp | Trí/Cường đề nghị; Khánh retest; Open backlog v0.6.1 |
| BL-v061-02 | Dọn Google Fonts allowlist khỏi CSP sau self-host; hardening debt liên quan BUG009/010 | SHA 701c00c có #64 self-host; ảnh header #69 vẫn cho phép fonts.googleapis.com/fonts.gstatic.com | Chính/Nhi rà style/font đang dùng rồi thu hẹp policy; retest Network, font tiếng Việt, luồng UI và ZAP. Không chỉ đổi style-src-attr unsafe-inline rồi coi loại bỏ mọi inline style | Chính/Nhi đề nghị; Khánh retest; Open backlog v0.6.1 |

Không sửa source, cấu hình gateway, dữ liệu VM hoặc tag final trong lần lập backlog này. Các quyết định ở 02/04/08 và snapshot review cũ cần được chủ tài liệu đối chiếu với cập nhật mới trước nghiệm thu; không sửa DOCX đang do Khánh làm trong lần cập nhật hai file này.

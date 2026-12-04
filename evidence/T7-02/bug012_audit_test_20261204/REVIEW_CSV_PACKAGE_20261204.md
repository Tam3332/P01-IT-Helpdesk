# Kiểm trực tiếp gói audit-test BUG012 ngày 04/12/2026

Reviewer: Nguyễn Trọng Khiêm (Tam3332). Gói nhận trực tiếp từ người tổng hợp, không thực hiện VM hoặc đăng nhập mới. Quyết định Closed scoped lab PR109/111 giữ nguyên; kiểm lần này bổ sung xác minh ở mức CSV, không biến thành kiểm JSONL gốc.

## Gói và checksum

- Gói 2.424 byte, SHA256: `91e1ea3d1e6ce5d6c63b74e2fb7d22b6ebfb566fc57b94b944ed238476b1ec4a`.
- Chưa có hash gói độc lập do người gửi cung cấp để đối chứng; SHA trên là digest tính từ file đã nhận.
- Gói có 4 file: hai CSV, README.txt và SHA256SUMS.txt. Ba file payload khớp manifest 3/3.
- Application CSV SHA256: `529b507a7b1f23d2f337282a80f0d2c27f18b37ca17b4a1512e642f32fceaff2`.
- WAF CSV SHA256: `f4575cff7bd5a4563115fc01d3257e06edcbbc2543d96d7286b0230b423132d6`.
- README SHA256: `bf6b0dc41636e966fea801f78e71111a4775b1caecfd3bdadb44eebb39fcc095`.

## Kết quả đối chiếu

Application: 3 dòng cho audit-test@helpdesk.local, đều LOGIN_FAILED, FAILURE, HTTP401; không có LOGIN_SUCCESS trong CSV cung cấp. Ba correlation_id khác nhau. WAF:31 dòng,31 unique_id,28 HTTP200 và3 HTTP401; cả3 dòng401 khớp duy nhất với correlation_id ứng dụng, method POST và URI /api/v1/auth/login.

| ID rút gọn | Timestamp ứng dụng UTC | HTTP | WAF↔app |
|---|---|---|---|
| eacb295d… | 08:45:23.005051217Z | 401 | MATCH |
| d6214c3e… | 08:45:52.602581563Z | 401 | MATCH |
| 60132607… | 08:46:03.087821173Z | 401 | MATCH |

Timestamp WAF tương ứng08:45:22,08:45:52,08:46:02; timestamp app là thời điểm event, không bắt buộc bằng timestamp bắt đầu request WAF. Không gán timezone cho chuỗi WAF không có offset chỉ từ định dạng; README nêu khung UTC. Ba timestamp app nằm trong cửa sổ README: từ08:44:00 UTC (bao gồm) đến08:49:00 UTC (không bao gồm), ngày04/12. Ghi08:44–08:48 theo phút trong tin trước không được hiểu là cắt ở08:48:00.

## Giới hạn giữ nguyên

- Đây là CSV trích xuất. JSONL gốc không có trong gói; README chỉ ghi kích thước667.871 byte và hash nguồn `4a401e3d1b7e020c00ed07350d3e15980ef7c0fde87580576dea1fef172e73ab`, chưa được reviewer đối chiếu file gốc.
- Không có X-Request-Id trình duyệt; không suy MATCH3/3 với trình duyệt. CSV không chứa payload nên việc dùng đúng mật khẩu cố định cũ vẫn dựa vào lời thuật Khánh.
- 0 LOGIN_SUCCESS chỉ đúng trong CSV/cửa sổ cung cấp, không chứng minh không có sự kiện ở các log hoặc thời gian khác, cũng không chứng minh bộ lọc trích xuất đầy đủ.
- Gói không có DB snapshot hoặc Audit Event rotation. Kiểm kê id1–7/id8–9/id10 và rotation vẫn theo Hoà/Chính; không xác minh độc lập DB, deletion hoặc toàn bộ lịch sử tài khoản.
- Baseline sau test và xác nhận không deploy/restart theo PR110 vẫn là nguồn chủ triển khai.
- Không đưa gói hoặc CSV nguồn lên repo; biên nhận chỉ có digest và kết quả tổng hợp đã rà privacy.

Giữ SEC02/04 PARTIAL,R-01 OPEN,retention30ngày/rotation NOT VERIFIED,FP-2/OBS-1 Open,SEC-DEMO-02 NOT RUN/No-Go. Chưa security sign-off toàn bộ. Ba DOCX chỉ làm rõ nguồn ở cùng phiên bản Draft trong ngày (02v1.22,04v2.18,07v0.12); không đổi số liệu43/17/20/31 hoặc Excel/task states.

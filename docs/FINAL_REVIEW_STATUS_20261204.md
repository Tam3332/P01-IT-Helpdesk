# Bảng chốt trạng thái hồ sơ Final Review ngày 04/12/2026

Bản đối chiếu trên main9929024 sau PR81/95/96, theo danh sách việc Khánh gửi nhóm04/12. Phiên bản dưới đây là bản đang có, không phải xác nhận đã nộp hoặc đã Approved toàn bộ.

Reviewed xác nhận đã rà nội dung của đúng tài liệu/phiên bản trong phạm vi ghi nhận. Security sign-off và Approved/biên bản GVHD là các quyết định riêng. Trước khi nộp, Khiêm cập nhật trạng thái từng bản theo nguồn review thực tế; không chuyển đồng loạt10file chỉ để hợp thức hóa hồ sơ.

| Mã | Phiên bản hiện hành | Trạng thái hồ sơ | Người phụ trách | Việc cần chốt |
|---|---|---|---|---|
| 00 | v0.2 / 04-12-2026 | Reviewed hướng dẫn/danh mục | Khiêm | Đã sửa GVHD, vai trò, danh mục/PPT và hướng dẫn chốt bản nộp; không thay phê duyệt hệ thống. |
| 01 | v1.5 / 26-11-2026 | Draft / chờ Trí sửa | Trí | Khánh báo 01 §9 còn địa chỉ lab thật, câu regression rc1 lệch 04 và header Chờ Review1; chủ sở hữu gửi nội dung/bản đã che để Khiêm gộp. Chưa chuyển Reviewed bản nộp. |
| 02 | v1.20 Draft / 04-12-2026 | Draft / đã có review nguồn IA | Khiêm + IA/SE | Chốt nguồn, người review và phiên bản bản nộp; các điều kiện nghiệm thu/ngoại lệ vẫn theo 07. |
| 03 | v2.6 Draft / 30-11-2026 | Draft / chờ Trí sửa | Trí + SE/IA | 03 §2 còn dòng mẫu theo Khánh; chờ chủ sở hữu hoàn thiện, không ghi Reviewed toàn bản trước khi rà lại. |
| 04 | v2.15 Draft / 04-12-2026 | Draft / bản gộp đã review nguồn | Khánh + SE/IA; Khiêm gộp | Giữ PASS(dev) theo từng ca. Chủ sở hữu đối chiếu số ca dev và 04 §5; chưa có regression lab mới để đổi môi trường/PASS. |
| 05 | v0.7 Draft / 30-11-2026 | Draft / chờ bổ sung build B | Chính §1/2/4; Nhi §3/5/8; Hoà §6; Cường §7 | Gửi nội dung theo mục cho Khiêm gộp, kèm SHA/image/evidence và giới hạn; tránh nhiều người sửa cùng DOCX. |
| 06 | v0.6 Draft / 04-12-2026 | Draft / gộp và review qua PR94 | Trí/Khánh/Hoà; Khiêm gộp | SEC-DEMO-01 tập dượt có kết quả scoped; SEC-DEMO-02 NOT RUN/No-Go. Chốt review bản nộp và trạng thái theo nguồn mới nếu có. |
| 07 | v0.10 Draft / 04-12-2026 | Draft / gộp và review qua PR94 | Trí + Khiêm; nhóm cung cấp nguồn | Nêu đủ hạn chế. BUG012 High/Open vẫn chặn security sign-off; chưa có chữ ký nghiệm thu/GVHD. |
| 08 | v2.11 Draft / 04-12-2026 | Draft / gộp và review qua PR94 | Khiêm + các thành viên | Giữ tiến độ theo Sheet:74/88Done tại PR94; owner cập nhật task/evidence mới trước chốt nộp. |
| 09 | v0.3 Draft / 02-12-2026 | Tham khảo, không yêu cầu PPT | Nhóm | Giữ outline/lịch sử; không coi thiếu PPT là điều kiện chặn. |

## Các nguồn đang chờ trong ngày04/12

- Trí hoàn thiện01/03 và đối chiếu phạm vi dev/lab với04. Không lưu địa chỉ lab thật, token hoặc mật khẩu trong nội dung gửi gộp.
- PR81 của Cường đã merge 9929024 trong lúc gộp ghi nhận Access Matrix v1.5: README backend và evidence surefire 165/165 dev đã vào main. Chưa dùng 165/165 dev làm kết quả lab hoặc security sign-off; Cường cập nhật trạng thái T7-06 theo phạm vi đầu ra.
- Chính dự kiến triển khai CSP khoảng16:00 theo Khánh, chưa phải kết quả đã thực hiện. Cần SHA/image, nginx-t và header thật để Khánh retest; cập nhật T6-07/T6-14/T7-07.
- Nhi báo tiến độ FP-2/OBS-1 trước15:00 nếu không kịp. Hai mục hiệnOpen, ngoại lệ cũ hết hiệu lực; không tự kéo dài hạn hoặc đổi rule/threshold. Cập nhật T6-11/T7-04.
- Hoà/Cường/Chính bổ sung audit-test BUG012 nếu chạy được và Khánh retest. Nếu chưa có kết quả,07 giữHigh/Open,NOTRUN và điều kiện chặn sign-off; cập nhật T6-03/T6-10/T7-03.
- 05: gửi nội dung theo mục, đúng SHA/image/ngày chạy, tách Actual và NOTRUN. Khiêm gộp một bản; không ghi đè bản của người khác.

Không có thay đổi runtime hoặc kết quả kiểm thử mới từ việc cập nhật bảng này. Các mốc15:00/16:00 là yêu cầu phối hợp04/12 theo tin Khánh, không phải thời gian đã deploy/test. Bộ hồ sơ hiện hành và giới hạn xem[evidence/T7-01/README](../evidence/T7-01/README.md).


## Bổ sung Access Matrix v1.5 ngày04/12

Access Matrix v1.5 – 04/12/2026: bổ sung đối chiếu bản B, không đổi quyền. PR #95 đã được Khiêm review và merge 9ced5e9: Sheet1 giữ nguyên 180 ô quyền, 45/45 operation khớp mapping controller trên main 7265453. Bản B 0996a92 có IDOR 404/đối chứng 200 và WAF-10 PASS scoped theo PR86; audit MATCH 1/1 theo tóm tắt Hoà/Chính đã che ở PR91, reviewer chưa mở JSONL gốc; R2 DETECTED không có request ID riêng. Không chạy lại toàn bộ SEC-TC trên bản B; giữ SEC02/04 PARTIAL, R01 OPEN, BUG012 High/Open và các finding/ngoại lệ theo 07. Nguồn: docs/P01_Access_Matrix.xlsx, sheet “Đối chiếu bản B 03-12”; evidence/T7-02/.

# Bảng chốt trạng thái hồ sơ Final Review ngày 04/12/2026

Bản đối chiếu từ main 6993a92 sau PR81/95/96/97, bổ sung bản 01/03 Trí gửi và kết quả chủ sở hữu cập nhật trên 04 Drive ngày 04/12. Phiên bản dưới đây là bản đang có, không phải xác nhận đã nộp hoặc đã Approved toàn bộ.

Reviewed xác nhận đã rà nội dung của đúng tài liệu/phiên bản trong phạm vi ghi nhận. Security sign-off và Approved/biên bản GVHD là các quyết định riêng. Trước khi nộp, Khiêm cập nhật trạng thái từng bản theo nguồn review thực tế; không chuyển đồng loạt10file chỉ để hợp thức hóa hồ sơ.

| Mã | Phiên bản hiện hành | Trạng thái hồ sơ | Người phụ trách | Việc cần chốt |
|---|---|---|---|---|
| 00 | v0.2 / 04-12-2026 | Reviewed hướng dẫn/danh mục | Khiêm | Đã sửa GVHD, vai trò, danh mục/PPT và hướng dẫn chốt bản nộp; không thay phê duyệt hệ thống. |
| 01 | v1.6 Draft / 04-12-2026 | Draft / bản Trí gửi đã review và sửa số liệu | Trí; Khiêm review/gộp | Đã che địa chỉ lab và bỏ Chờ Review1; 111 TC-ID, 80 nhãn PASS dev, không tính 2 dòng trống. Sửa scope lockout/P2/dev/lab; chưa security sign-off. |
| 02 | v1.20 Draft / 04-12-2026 | Draft / đã có review nguồn IA | Khiêm + IA/SE | Chốt nguồn, người review và phiên bản bản nộp; các điều kiện nghiệm thu/ngoại lệ vẫn theo 07. |
| 03 | v2.7 Draft / 04-12-2026 | Draft / bản Trí gửi đã review | Trí + SE/IA; Khiêm gộp | Đã bỏ hai dòng mẫu §1/§2, cập nhật footer; giữ toàn bộ nội dung IA và giới hạn kiểm chứng hiện hành. |
| 04 | v2.16 Draft / 04-12-2026 | Draft / bản gộp đã review nguồn | Khánh + SE/IA; Khiêm gộp | Đã đối chiếu số ca với §5. Ba ca 05.04/05.06/13.03 mới cập nhật PASS dev, chờ đối chiếu ảnh retest; chưa có full regression lab mới. |
| 05 | v0.8 Draft / 04-12-2026 | Draft / §6 Hoà đã bổ sung và review | Hoà §6; các mục khác theo chủ sở hữu | §6 đã gộp lịch sử PR74 và bản B PR91/92/93; giữ No-Go/NOT RUN, PARTIAL/Open. Các mục triển khai/TLS/backup/troubleshooting khác vẫn cần đối chiếu bản B theo phần chủ sở hữu gửi. |
| 06 | v0.6 Draft / 04-12-2026 | Draft / gộp và review qua PR94 | Trí/Khánh/Hoà; Khiêm gộp | SEC-DEMO-01 tập dượt có kết quả scoped; SEC-DEMO-02 NOT RUN/No-Go. Chốt review bản nộp và trạng thái theo nguồn mới nếu có. |
| 07 | v0.10 Draft / 04-12-2026 | Draft / gộp và review qua PR94 | Trí + Khiêm; nhóm cung cấp nguồn | Nêu đủ hạn chế. BUG012 High/Open vẫn chặn security sign-off; chưa có chữ ký nghiệm thu/GVHD. |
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

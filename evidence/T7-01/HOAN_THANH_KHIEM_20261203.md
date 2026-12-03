# Phần Khiêm đã hoàn thành đến ngày 03/12/2026

03/12: Khiêm đã hoàn tất tổng hợp các nguồn PR70/74/76/78, review mã PR79, bộ hồ sơ PR80/82 và review procedure T7-03. Đã đối chiếu CSP bản B do Chính gửi với source 0996a92 và 701c00c: policy giống nhau, BUG009 chưa Fixed. Đây là phần review/tổng hợp đã xong; không đồng nghĩa toàn bộ task đã nghiệm thu.

| Task | Phần Khiêm đã hoàn thành | Điều kiện còn chờ và người phụ trách | Trạng thái toàn task |
|---|---|---|---|
| T6-01 | Báo cáo Before/After, review PR70/74/76/78 và mã PR79; cập nhật residual risk, nháp sign-off và đối chiếu CSP bản B. | Owner bổ sung các evidence/kiểm thử còn thiếu và audit-test BUG012; Trí/Khiêm ghi nguồn nộp 04/05 và nghiệm thu đúng phạm vi. | In progress |
| T6-08 | Đã gộp hồ sơ, mapping SDD, RACI/Sprint/Risk, file 7 tuần và chuyển các dòng tồn sang task kế thừa; PR80/82 đã merge. | Biên bản 14/11, Review 2 ngày 21/11, xác nhận GVHD/phạm vi và bàn giao vẫn thiếu nguồn. Khiêm/Trí phối hợp ghi nhận; không tự tạo biên bản hay chữ ký. | In progress |
| T6-15 | Cấu hình WAF đã merge, đã review nguồn chạy final On và hai chế độ; tài liệu/handoff/checklist đã có. Mã toast PR79 đã review/merge; Chính báo bản B đã deploy. | WAF-10 đã PASS scoped lab03/12 qua PR86; Nhi/Chính/Hoà bổ sung FP-2/OBS-1, privacy, R3, tài nguyên và rollback cùng các ca NOT RUN theo checklist. Deploy được báo không thay nghiệm thu WAF. | In progress |
| T6-16 | VA Before v0.5-mvp 35c573d đã xuất bản: 19 PASS/1 FAIL, ZAP baseline/API 4 role, 37 ảnh, context và finding đã bàn giao qua PR39. | Không chờ AFTER để đóng lại task Before. Giữ phạm vi Ubuntu cá nhân, hoàn tất 26/11 và trễ 2 ngày; AFTER theo T6-01/T6-02/03/04/15. | Done |
| T7-01 | Đã soạn 07 §1/5/7/9, Acceptance, 02 §9.2, nội dung 09 slide 6/11/12 và 08; review procedure T7-03 có điều kiện. | Trí/nhóm hoàn thiện các phần SE và hồ sơ final; Hoà/Chính gửi evidence demo; hoàn tất các quyết định ngoại lệ còn lại và xác nhận nghiệm thu/bàn giao. Không chờ tạo/gộp/nộp PPT; 09 chỉ tham khảo. | In progress |

T6-16 đã Done; không đợi AFTER để công nhận lại VA Before. Các task tổng hợp không được ghi Done thay cho việc nộp hồ sơ, nghiệm thu, biên bản hoặc live test còn thiếu. Không thay đổi tiêu chí hoặc tạo task mới để làm tăng tỷ lệ hoàn thành.

## Nguồn hoàn thành

- PR39: VA Before/context; evidence/T6-16/README.md.
- PR70/74/76/78: evidence final đã review và nhận định có giới hạn.
- PR79: review mã toast, lint/build; PR86 đã bổ sung retest UI bản B PASS scoped03/12.
- PR80/82: hồ sơ T7-01 và procedure T7-03 đã merge; 09 là outline tham khảo; từ03/12 không yêu cầu deck PPT.
- [Đối chiếu bản B 03/12](../T6-01/REVIEW_BUILD_B_20261203.md).

## Thay đổi phạm vi tuần7 ngày03/12/2026: bỏ PPT

03/12/2026: theo chỉ đạo nhóm trưởng do Khiêm chuyển (tin nhắn 12:43: “@All bỏ làm ppt đi”), bỏ yêu cầu tạo/gộp/nộp deck PowerPoint trong tuần 7. Tài liệu 09 và nội dung slide đã soạn được giữ làm tham khảo, không còn là đầu ra bắt buộc hay lý do giữ task chưa hoàn thành. Các đầu ra 06, 07, 02 §9, 08, demo/evidence và nghiệm thu vẫn giữ theo phạm vi từng task.

T7-01: Trí/nhóm hoàn thiện các phần SE và hồ sơ final; Hoà/Chính gửi evidence demo; hoàn tất các quyết định ngoại lệ còn lại và xác nhận nghiệm thu/bàn giao. Không chờ tạo/gộp/nộp PPT; 09 chỉ tham khảo. Không đổi trạng thái task chỉ vì bỏ PPT; chốt theo các đầu ra còn lại.


## Bổ sung khi gộp hồ sơ hiện hành ngày04/12/2026

Tiến độ theo Sheet được đối chiếu khi gộp: 74/88 task Done (84,1%), 10 In progress, 3 Review, 1 To do. Đây là tỷ lệ task theo phân công, không phải tỷ lệ kiểm thử PASS hoặc nghiệm thu bảo mật. Khiêm 12/16 Done, còn T6-01, T6-08, T6-15 và T7-01 In progress; Khánh 12/12 Done theo phạm vi bàn giao, vẫn phối hợp retest các finding còn mở. T7-03 của Hoà In progress.

Nguồn hiện hành: PR86 (WAF-10 và IDOR tập dượt), PR87 (gộp phần Trí/Khánh), PR89–90 (kế hoạch debug và hạn FP-2/OBS-1), PR91–92 (một request audit/R2), PR93 (No-Go/fallback). Bản chung giữ nội dung Hoà bổ sung vào 06 §4.4, 07 §5/§7 và 08 §3. Không có lượt kiểm thử VM mới hoặc security sign-off trong lần gộp này. Không yêu cầu PPT; 09 chỉ tham khảo.

SEC-DEMO-02 tuần 7: NOT RUN / No-Go. PR93 đã được review và merge 843e403: checksum chọn lọc 12/12, Git blob phiên bản cuối 16/16 khớp. Hai snapshot runtime cách nhau 15 phút 30 giây ghi 5 container running, 4 healthy, Monitoring không có healthcheck; chưa đủ chứng minh ổn định liên tục sau health. Nguyên nhân restart chưa rõ; thiếu kết quả readiness nginx -t/HTTPS/API mới và baseline được duyệt. R1 mới, lockout, automatic recovery, persistence chưa được xác minh; cleanup NOT RUN. PR74 là evidence lịch sử tuần 6, không phải lượt chạy tuần 7.

Xem [bản tổng hợp hiện hành](README.md). Các điều kiện cũ ghi “chờ Trí gộp SE”, “chờ Khánh retest WAF-10” hoặc “chờ Hoà bàn giao gói” đã được cập nhật: PR87/86/91/93 hoàn tất phần nguồn tương ứng; phần live T7-03 và nghiệm thu còn mở.

# Biên nhận gộp hồ sơ Final hiện hành

Nguyễn Trọng Khiêm tổng hợp ngày04/12/2026 trên main843e403 sau PR93. Nguồn mới của Hoà được đọc trực tiếp từ Drive:06§4.4,07§5/§7,08§3 và Sheet tuần1–7. Giữ toàn bộ phần SE Trí và kiểm thử Khánh đã gộp trước đó.

Nguồn hiện hành: PR86 (WAF-10 và IDOR tập dượt), PR87 (gộp phần Trí/Khánh), PR89–90 (kế hoạch debug và hạn FP-2/OBS-1), PR91–92 (một request audit/R2), PR93 (No-Go/fallback). Bản chung giữ nội dung Hoà bổ sung vào 06 §4.4, 07 §5/§7 và 08 §3. Không có lượt kiểm thử VM mới hoặc security sign-off trong lần gộp này. Không yêu cầu PPT; 09 chỉ tham khảo.

Tiến độ theo Sheet được đối chiếu khi gộp: 74/88 task Done (84,1%), 10 In progress, 3 Review, 1 To do. Đây là tỷ lệ task theo phân công, không phải tỷ lệ kiểm thử PASS hoặc nghiệm thu bảo mật. Khiêm 12/16 Done, còn T6-01, T6-08, T6-15 và T7-01 In progress; Khánh 12/12 Done theo phạm vi bàn giao, vẫn phối hợp retest các finding còn mở. T7-03 của Hoà In progress.

PR91: đối chiếu của Hoà/Chính xác nhận MATCH 1/1 cho request b9dd0a8b9fb3e3683b91e3f86268fd46, AUTHZ_DENIED / VIEW_TICKET / 404. R2 MEDIUM, DETECTED, event_count 3 được liên hệ theo rule và thời gian. Reviewer đã đối chiếu bản tóm tắt đã che với HTTP/ảnh PR86, chưa mở JSONL gốc. Chỉ xác nhận một request; không suy ra toàn bộ correlation hoặc ba request HTTP độc lập. Kết quả thuộc T7-02, tách riêng SEC-DEMO-02.

SEC-DEMO-02 tuần 7: NOT RUN / No-Go. PR93 đã được review và merge 843e403: checksum chọn lọc 12/12, Git blob phiên bản cuối 16/16 khớp. Hai snapshot runtime cách nhau 15 phút 30 giây ghi 5 container running, 4 healthy, Monitoring không có healthcheck; chưa đủ chứng minh ổn định liên tục sau health. Nguyên nhân restart chưa rõ; thiếu kết quả readiness nginx -t/HTTPS/API mới và baseline được duyệt. R1 mới, lockout, automatic recovery, persistence chưa được xác minh; cleanup NOT RUN. PR74 là evidence lịch sử tuần 6, không phải lượt chạy tuần 7.

Giữ SEC-TC-HD-02/04 PARTIAL, R-01 OPEN, BUG-HD-012 High/Open; TLS PARTIAL và Trivy chưa khắc phục. FP-2/OBS-1 Open: ngoại lệ cũ đã hết hiệu lực tại mốc v0.6.1, chưa được gia hạn. PR89 chỉ duyệt kế hoạch debug độc lập, chưa áp exclusion/chứng chỉ lên lab; retest matrix vẫn NOT RUN. BUG-HD-009 có quyết định riêng cho lab B SHA 0996a92 đến 23:59 ngày 06/12/2026 giờ Việt Nam, hết hiệu lực sớm nếu đổi SHA/CSP/phạm vi; không bao gồm FP-2/OBS-1.

## Phạm vi kiểm tra gói tổng hợp

- Đối chiếu mọi cell và đoạn văn gốc của04/06/07/08 với danh sách thay đổi có chủ đích; giữ32ảnh của06 và2ảnh của04 nguyên byte. Giữ nguyên phần Hoà bổ sung và nội dung các thành viên.
- Excel:366cell thay đổi,175công thức được giữ nguyên và tính lại cache; mọi cấu trúc khác trong worksheet,validation,format,hyperlinks,printsettings và các ZIP parts ngoài worksheet được giữ. P82 giữ công thứcHYPERLINK gốc thay vì chuyển thành văn bản; bản Sheet đầy đủ được lưu trong nguồn đối chiếu.
- Đối chiếu đủ88trạng thái task vớiSheet;74Done. Thử đổi một trạng thái trên bản kiểm tra để xác nhận tổngDone thay đổi73và phục hồi74; tổngtask88không đổi. Không lưu thay đổi thử vào workbook bàn giao.
- Các cảnh báo của bộ kiểm tra quy ước công thức tại8ôH2:H9 là công thức tỷ lệ có sẵn, được giữ theo yêu cầu bảo toàn template. Không có lỗi tính toán trong kết quả kiểm; không coi kiểm tra quy ước này là toàn bộPASS.
- Kiểm nội dung và kết xuất cả4DOCX để rà bố cục. Đây là kiểm hồ sơ, không chạy lại test lab.

## Điều kiện còn mở

T7-01vàT7-03 vẫnInprogress. Bàn giao No-Go/fallback không đồng nghĩa Go hoặc securitysign-off; cần chủ sở hữu/GVHD/bên nhận ghi quyết định nghiệm thu đúng phạm vi. Không tạo chữ ký/biên bản còn thiếu, không đổi trạng tháifinding chỉ để tăng tiến độ.

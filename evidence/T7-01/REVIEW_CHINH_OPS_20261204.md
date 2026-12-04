# Gộp nội dung triển khai và vận hành của Chính ngày 04/12

Nguồn: các đoạn Chính cập nhật trong Drive 05 §2.8/§4, 07 §7/§8 và tin bàn giao do Khiêm cung cấp; đối chiếu evidence PR102/104/110 đã review. Bổ sung một dòng triển khai CSP, bài học nạp lại gateway template, đóng góp Chính và hướng phát triển CSP. Giữ nguyên các phần khác và phiên bản Draft trong ngày (05 v0.9, 07 v0.12).

Phân biệt cấu hình tham chiếu820cdb2 với app/HEAD lab0996a92 và image không đổi. Không dùng câu main820cdb2 để xác nhận HEAD runtime đã đổi. Gateway config hash đã đối chiếu trong PR104; retest BUG009 scoped, chưa chạy lại ZAP10055/toàn bộUI.

Theo Chính, restart ngoài dự kiến20:07 ngày03/12 và13:37 ngày04/12 giờ Việt Nam vẫn chưa rõ nguyên nhân. Không dùng restart chứng minh recovery/persistence; SEC-DEMO-02 NOT RUN/No-Go giữ nguyên. Giữ video dự phòng pending, không tự miễn vì đã bỏPPT; T7-07 In progress theo chủ nhiệm. Cleanup id10, rotation mật khẩu demo và shutdownVM phải phối hợp theo phạm vi nêu trong07; chưa ghi đã thực hiện.

PR103 tại09a85aa đã được review syntax: checksum28/28, fixture6/6 và bốn kết quả parser/load phù hợp. Candidate hash0b55be1c…50d94 chưa sửa regex mã ticket5+/epoch; syntax PASS chỉ cho hash cũ. Security regression NOT RUN, residual risk chưa duyệt, vẫn Draft/REQUEST_CHANGES, chưa merge hoặc triển khai. FP-2/OBS-1 Open; WAF On/PL1/5/4. Xem review PR103 ngày04/12 và evidence được giữ tại nhánh của Nhi.

BUG009 Fixed scoped lab, BUG012 Closed scoped lab theo biên nhận hiện hành, SEC02/04 PARTIAL, R-01 OPEN, retention30ngày/rotation NOT VERIFIED. Không đổi số ca43/17/20/31, Excel, trạng thái nghiệm thu, code hoặc runtime trong lượt tổng hợp này.

Ngoài phần Chính, sửa trạng thái BUG012 còn cũ trong header/§2/§6 của05 cho khớp PR109/113; đoạn §8 trước retest được gắn nhãn lịch sử và bổ sung quyết định hiện hành, giữ giới hạn CSV/raw JSONL.

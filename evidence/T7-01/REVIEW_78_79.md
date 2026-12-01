# Review Khánh PR78 và search feedback PR79

Ngày01/12/2026, Khiêm review lần lượt PR78 rồi PR79. Runtime evidence vẫn v0.6-final701c00c/WAF On ngày30/11. Không có lượt chạy VM mới.

- [PR78](https://github.com/Tam3332/P01-IT-Helpdesk/pull/78), head d6c77f79af25303122028d4c71f760e40fce1be0, merge c0b8b7e7ddf03fa62e09baad656d8eec3634e26f. Đã đọc11file, xem8ảnh. Giữ byte nguồn.
- Reopen quá168h: data lab do Chính lùi resolved_at169h có kiểm soát. Lượt20:11:16 trả422 REOPEN_WINDOW_EXPIRED, requestd328246a3a5377ef2434c1b0c33a4815. Lần đầu cũng422 nhưng script đọc sai trường, không xoá lần đó. 60/60 assertions của lượt trước và ca này được ghi riêng.
- XSS UI07.1a/07.1b/07.2:403 theo log/ảnh. Người chạy không thấy alert. HTML vô hại201 hiển thị chữ, inspector có&lt;b&gt;, kết luận escape theo phạm vi ảnh. Hai requestID không lưu được ghi rõ. Không suy ra mọi XSS hoặc backend xử lý payload đã bị WAF chặn.
- WAF-10 PARTIAL trên final cũ: create/comment có thông báo thân thiện, search403 giữ danh sách cũ nhưng im lặng.
- [PR79](https://github.com/Tam3332/P01-IT-Helpdesk/pull/79), tác giả Chính, head aff9d1d6c45b16ad1576ac941a70636124481b22, merge c07972f3ac77989c2cbb206252050d83dcec57f9. Một file TicketListCard.jsx +6dòng. useAsync giữ data khi lỗi và reset error trước lần gọi mới, toast callback ổn định, nội dung text không rawHTML. Lint exit0 với2warning cũ ngoài diff, build PASS163modules. Không đổi dependency/lockfile sản phẩm.
- Code đã merge chưa phải lab đã deploy. Chính cần pin SHA/image của bản frontend có79. Khánh retest WAF403 thật có thông báo, requestID có thể tra theo response, session còn, danh sách cũ giữ, search hợp lệ hoạt động lại và backend403 không gán nhầm WAF. Chỉ sau evidence mới xét WAF-10.

04§3/§6 cập nhật SEC06/07 và2dòng Evidence Index. BUG012High/Open, SEC02/04PARTIAL,R01OPEN, TLS/Trivy/FP2/OBS1 giữ đúng giới hạn. Xoá id9 là xác nhận tác giả ghi từ Chính, không thay audit-test.

# Review PR89 ngày 03/12/2026

Người review: Nguyễn Trọng Khiêm.

Đã đọc đủ bốn file kế hoạch của Nhi trên head ec5e6d6953bd111161f4baa93f2705abcf6ad4a4, đối chiếu Compose, DTO/controller bình luận và hai request lịch sử: 403 lúc14:24:06 (03ffffec8567c238996fb76f389f8aac), 201 lúc14:27:45 (f9a2981be5be1acee65ba6318ae9c1dc), ngày29/11. Tiêu đề DetectionOnly cũ không đại diện runtime On; không suy ra rule FP-2 khi audit chưa có chi tiết.

Kết luận: kế hoạch phù hợp cho điều tra độc lập bằng dữ liệu tổng hợp sau các bổ sung trong lần review này. Chưa chạy debug/retest, chưa xác định rule FP-2, chưa có exclusion hoặc thay đổi hostname/chứng chỉ được duyệt để triển khai.

Bổ sung: giới hạn phiên15phút/24requests; JSON processor và fixture/hash; đối chứng numeric Host/DNS Host; cơ chế giữ audit ca201 trên gateway độc lập; không suy ra score0 từ thiếu log. WAF vẫn On/PL1/5/4. Shared lab vẫn RelevantOnly/AZ; mọi debug trên lab cần cửa sổ, ngân sách request, điều kiện dừng/rollback và phê duyệt riêng, tránh SEC-DEMO-02.

Exclusion tương lai phải có rule/target thực, phạm vi POST/path/commentText và negative controls; không bỏ rule toàn cục, không bypass949110 hay nới threshold. OBS-1 giữ920350, xác minh DNS/SAN/trust không dùng-k, quyền key theo UID/GID và rollback. Trên evidence trước đây920350 cộng3; dưới ngưỡng5 có thể không403, nên retest kiểm rule/score và tổng điểm thay vì bắt buộc403.

Mốc cũ v0.6.1 hoặc06/12, mốc nào trước, không được tự gia hạn: tagv0.6.1 đã tồn tại từ29/11 (f71e3a3). PR này không cấp thời hạn mới và không mượn ngoại lệ BUG009. FP-2/OBS-1 vẫn Open, mọi ca NOT RUN; không đóng T6-15 hoặc ghi security hardening PASS từ việc duyệt kế hoạch.

Nguồn kỹ thuật: [ModSecurity v3, SecAuditEngine/SecAuditLogParts](https://modsecurity.org/docs/3-reference-manual/3-2-configuration-directives/). RelevantOnly không bảo đảm ghi mọi ca201; cách thu log phải kiểm trên đúng image, không thay bằng suy luận từ tài liệu. Nguồn dự án: docker-compose.yml, CreateCommentRequest.java, TicketCommentController.java, evidence/T6-02/final_20261129/waf-on-flows.txt vàwaf-on-raw.txt, REVIEW_NHI_PR76.md.

Validation: chỉ năm file Markdown trong evidence/T7-FP2-OBS1, không thay code/config/Compose/DOCX/TLS key hoặc runtime. Git diff whitespace và phạm vi thay đổi được kiểm trước merge.

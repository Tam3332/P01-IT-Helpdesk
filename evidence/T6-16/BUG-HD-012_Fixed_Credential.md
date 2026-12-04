# BUG-HD-012 Credential cố định

**High (lịch sử) · Closed scoped lab · cập nhật 04/12/2026 sau review PR109.** Khiêm chốt trong phạm vi nguồn Khánh/Hoà/Chính; chưa security sign-off. Các phần 26–28/11 bên dưới được giữ làm lịch sử.

## Evidence và điều kiện

PR #61, commit 228f450, VM lab nhóm v0.6-rc1 ed229a3 ngày 27/11, WAF none:

- Admin reset không body trả 200, backend dùng mật khẩu cố định.
- Đăng nhập tài khoản thử bằng mật khẩu đó thành công.
- Chunk UsersPage trong assets tải không đăng nhập trả JavaScript 200 và chứa chuỗi; ảnh ghi hash của file, không đưa mật khẩu hoặc file JS vào repo.

Actor vẫn cần truy cập được mạng lab và tài khoản đang dùng mật khẩu đã biết. API reset chỉ dành cho Admin; evidence không chứng minh người không đăng nhập gọi được API reset.

## Bản sửa và phần chưa hoàn tất

| Phần | Tình trạng khi đối chiếu 28/11 |
|---|---|
| Backend reset | PR #57 merged e037a01: bỏ fallback, trống hoặc ngoài 8–100 ký tự bị từ chối |
| Frontend reset | PR #60 merged 419f945: bỏ ô mặc định và giá trị điền sẵn |
| Ví dụ/chú thích/unit test | PR #63 a78a8c8 còn Open; đã hoàn lại 6 hash seed về bản cũ, chưa có cập nhật dữ liệu VM được xác nhận |
| Tài khoản đã tồn tại | PR #63 ghi VM còn mật khẩu cũ; cần kiểm kê và rotation qua kênh riêng |
| AFTER final | Chưa có manifest deploy và retest đúng SHA; chưa Closed |

Sửa seed chỉ tác động khởi tạo DB mới, không thay password hash đã có trong volume. Cường xử lý cách cấp credential seed; Chính/Nhi phối hợp đổi mật khẩu các tài khoản bị ảnh hưởng, gồm tài khoản quyền cao. Không xóa volume, không viết lại Git history để bỏ ví dụ.

Khánh retest reset sai/hợp lệ, self-reset, token cũ, credential cũ sau rotation, buộc đổi mật khẩu/quyền API và bundle/chunk final. Kiểm asset cũ không còn phục vụ JS chứa credential; nếu SPA fallback trả HTML 200 phải phân biệt với việc còn JS cũ. Cache/history cũ không được coi đã thu hồi chỉ bằng thay source.

Nguồn và checklist đầy đủ: [quyết định IA 28/11](../T6-01/REVIEW_DECISIONS_20261128.md), [PR #61](https://github.com/Tam3332/P01-IT-Helpdesk/pull/61), [#57](https://github.com/Tam3332/P01-IT-Helpdesk/pull/57), [#60](https://github.com/Tam3332/P01-IT-Helpdesk/pull/60), [#63](https://github.com/Tam3332/P01-IT-Helpdesk/pull/63).

## Lịch sử

26/11: source xác nhận fallback, frontend và ví dụ seed; chưa có HTTP/VM evidence, mức Medium đề xuất. 27/11: Khánh bổ sung BEFORE thực tế. 28/11: cập nhật High/Open; merge BE/FE không thay kết quả AFTER. Thay lab-check chỉ giảm lộ credential trong công cụ, không tự sửa password đang dùng.

## Quyết định sau review PR109 ngày 04/12/2026

**BUG-HD-012: Closed trong phạm vi evidence lab; mức độ lịch sử High.** Closed trong phạm vi evidence lab ngày 04/12 theo review PR109. Khánh kiểm mật khẩu cố định cũ: HTTP 401 ×3; Hoà/Chính báo bản trích có 3 LOGIN_FAILED, không LOGIN_SUCCESS và WAF unique_id khớp application correlation_id 3/3 trong 08:44–08:48 UTC. Không có X-Request-Id trình duyệt; reviewer đã kiểm CSV trong gói: checksum 3/3 và WAF↔app MATCH 3/3; chưa mở JSONL gốc. Theo kiểm kê Hoà/Chính: id 1–7 đã rotation dựa trên DB, chưa có Audit Event rotation tương ứng; id 8/9 đã xoá, id 10 tạo sau final. Audit lịch sử chỉ từ 26/11; baseline 08:54:23Z là snapshot sau test. Không mở rộng thành security sign-off, persistence hoặc toàn bộ lịch sử tài khoản.

PR109; evidence/T7-02/bug012_audit_test_20261204/README.md và requests_20261204.txt; evidence/T6-02/retest_list.md. Hoà báo đã kiểm SHA256 gói và checksum 3/3 file; Khiêm review bản tóm tắt, không tự nhận đã kiểm checksum gói gốc.

Giữ SEC02/04 PARTIAL, R-01 OPEN, retention 30 ngày/rotation NOT VERIFIED, FP-2/OBS-1 Open và SEC-DEMO-02 NOT RUN/No-Go; chưa security sign-off toàn bộ.

Quyết định này thay trạng thái High/Open trước đó của đúng BUG012 trong phạm vi đã nêu. Không biến 3 giao dịch audit thành 3 ca chức năng hoặc thêm vào 106 assertions lịch sử. Kết quả IDOR AUTHZ_DENIED/R2 của SEC-DEMO-01 vẫn là nguồn riêng, không nhập với LOGIN_FAILED của ca này. Không đổi số liệu chức năng 43/17/20/31 hoặc trạng thái Done của task.

Nguồn quyết định: [PR109](https://github.com/Tam3332/P01-IT-Helpdesk/pull/109), [evidence audit-test](../T7-02/bug012_audit_test_20261204/README.md). Các đoạn High/Open/NOT RUN có ngày trước đây là lịch sử, đọc cùng quyết định mới này.


## Kiểm trực tiếp gói CSV ngày 04/12

Khiêm đã mở gói nhận sau PR109: checksum nội bộ 3/3 khớp; application CSV có 3 LOGIN_FAILED/FAILURE/401, 0 LOGIN_SUCCESS trong bản trích; WAF CSV có31 dòng (28×200,3×401). Đối chiếu đầy đủ ID/method/URI/status khớp3/3, không phải ID trình duyệt. Gói chỉ có hai CSV và README/SHA256SUMS, không có JSONL gốc hoặc DB snapshot. Giữ Closed scoped lab và các giới hạn khác. Xem [biên nhận kiểm gói](../T7-02/bug012_audit_test_20261204/REVIEW_CSV_PACKAGE_20261204.md).

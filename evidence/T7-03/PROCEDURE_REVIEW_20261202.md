# Review procedure T7-03 SEC-DEMO-02 ngày 02/12/2026

Reviewer: Nguyễn Trọng Khiêm. Nguồn procedure: tin Hoà02/12/2026 07:41 và bản06/07/09 hiện hành trênDrive.

Đã review procedure và cho phép có điều kiện trong phạm vi lab nhóm, tài khoản Employee thử nghiệm riêng. Đây là phê duyệt kịch bản, chưa phải xác nhận đã chạy live hoặc nghiệm thu SEC-TC-HD-02.

## 1. Điều kiện Go và phạm vi

Trước khi chạy, Hoà và Chính ghi actual SHA/source, frontend/backend/monitor image ID hoặc digest, giờ và múi giờ, trạng thái healthy, chính sách lockout/rule R1 thực tế và xác nhận tài khoản thử riêng. Main tham chiếu khi review là0996a9247062f3677b5410cfa08fa921efc52c25; không coi đó là SHA đang chạy. Chỉ Go khi build/quy trình thực tế khớp phạm vi đã review, tài khoản không có lockout/counter tồn từ lượt khác và có thời gian/cách phục hồi được Chính xác nhận. Thiếu điều kiện thì dùng fallback.

## 2. Baseline và bảo vệ dữ liệu

Hoà ghi thời gian UTC và UTC+7, alias tài khoản, mốc đọc audit/alert hoặc số dòng/offset hiện tại. Xác nhận log/monitor đang đọc đúng nguồn. Có thể kiểm một lần đăng nhập đúng200 của tài khoản thử để xác nhận baseline sạch theo code; không ghi mật khẩu, token, cookie hoặc header Authorization vào log/chụp màn hình. Giữ nguyên log lịch sử, không truncate, restart hoặc phát lại log để tạo kết quả live.

## 3. Lượt xác thực có giới hạn

Trên đúng tài khoản thử và cùng nguồn client, gửi tuần tự tối đa5lần sai mật khẩu, mỗi lần cách ít nhất7giây, nằm rõ trong cửa sổ5phút, không chạy sát biên thời gian và không flood. Source gateway tham chiếu giới hạn login10request/phút, burst5 theoIP; hoạt động chung từ cùngIP có thể gây rate-limit, nên Chính xác nhận trước và dừng khi không phân biệt được lớp trả429. Theo source đã review: lần1–4 mong đợi401 INVALID_CREDENTIALS; lần5 mong đợi429 TOO_MANY_LOGIN_ATTEMPTS, LOGIN_FAILED/429 và một ACCOUNT_LOCKED tại thời điểm bắt đầu khóa. Chỉ khi đã đối chiếu đúng khóa từ backend mới được thử thêm tối đa1lần mật khẩu đúng khi đang khóa, mong đợi429. Tổng negative calls không quá6, ngoài baseline và kiểm phục hồi. Nếu live contract khác, dừng đối chiếu trước khi chạy.

## 4. Điều kiện dừng

Dừng khi tài khoản sai phạm vi, dùng chung dữ liệu demo, trạng thái không dự kiến, gateway/WAF403 hoặc rate-limit429 trước backend, mất log/correlation hoặc ảnh hưởng tài khoản khác. HTTP429 đơn lẻ không chứng minh backend lockout; phải đối chiếu error.code và audit. Không tự tắt WAF, sửa rule/threshold, nới rate limit, đổi giờ hệ thống hoặc restart service để vượt điều kiện.

## 5. Đối chiếu backend, audit và R1

Đối chiếu X-Request-Id từng response với correlation_id trong audit, timestamp UTC và alias của tài khoản/client. Một request bắt đầu khóa có thể có hai audit events, không ép quan hệ một request bằng một bản ghi. R1_BRUTE_FORCE_LOGIN mức HIGH được đối chiếu qua rule_id, cửa sổ first_event_at/last_event_at/detected_at và login_ref/src_ip đã che/alias nhất quán; alert schema hiện không có request ID, không bịa correlation_id cho alert. Source R1 có ngưỡng5/cửa sổ300giây, không đếm LOGIN_FAILED/429 tiếp theo như lỗi401 mới và không kỳ vọng lặp alert cho mỗi request khi đã khóa. Backend thực thi khóa; monitor chỉ phát hiện/cảnh báo.

## 6. Phục hồi tài khoản

Chính chuẩn bị phương án phục hồi trước Go. Lockout hiện nằm trong bộ nhớ theo email+IP trong15phút; activate user hoặc reset password không tự chứng minh xóa lockout này. Không restart backend để ghi PASS automatic expiry. Ưu tiên chờ hết15phút từ lần bắt đầu khóa, ghi thời gian thực và kiểm đăng nhập đúng200 nếu nằm trong scope/thời gian đã thống nhất. Chính xác nhận tài khoản thử, session/token thử và dữ liệu tạo mới được xử lý đúng phương án riêng, không nạp lại seed hay đổi tài khoản dùng chung. Chưa đối chiếu phục hồi thì ghi Pending, không xác nhận hoàn tất cleanup.

## 7. Evidence để review kết quả

Hoà lưu manifest gồm SHA/image/môi trường/thời gian, alias tài khoản, request/status/error.code/requestID, audit trích đúng lượt, alert mới từ mốc baseline, ảnh UI/log đã che và xác nhận phục hồi của Chính. Tách Actual/Expected, điểm dừng và hạn chế. Dữ liệu runtime tuần7 chỉ được ghi kết quả sau review; không đổi bản trích tuần6 hoặc biến log mẫu thành evidence live mới.

## 8. Phương án dự phòng và trạng thái

Nếu điều kiện live hoặc phục hồi chưa sẵn sàng, trình bày evidence đã review ở PR74, source final701c00c ngày28–29/11/2026, nhãn rõ Evidence tuần6 / replay để trình bày, không phải một lần thực thi tuần7. Không phát lại log vào monitor live để tạo alert rồi gọi đó là phát hiện mới.
T7-03 In progress: đã có nội dung06§4,07§5 và09slide7, procedure được review có điều kiện. Live demo tuần7 NOT RUN/chưa có evidence mới xác nhận. Giữ SEC-TC-HD-02/04 PARTIAL, R-01 OPEN, BUG-HD-012 High/Open; procedure và Account Recovery không thay audit-test BUG012. T7-01 vẫn In progress, chưa security sign-off.

## Kết luận và phạm vi

T7-03 In progress: đã có nội dung06§4,07§5 và09slide7, procedure được review có điều kiện. Live demo tuần7 NOT RUN/chưa có evidence mới xác nhận. Giữ SEC-TC-HD-02/04 PARTIAL, R-01 OPEN, BUG-HD-012 High/Open; procedure và Account Recovery không thay audit-test BUG012. T7-01 vẫn In progress, chưa security sign-off.

Không có lượt đăng nhập hoặc demo trênVM trong review này. Expected dựa source main0996a92, các giá trị runtime phải được Chính xác nhận. Chưa gán PASS cho việc khôi phục, automatic expiry, cleanup hoặc alertlive tuần7.

## Nguồn đối chiếu

- [PR74](https://github.com/Tam3332/P01-IT-Helpdesk/pull/74): runtime28–29/11, evidence tuần6 đã review.
- [AuthService main0996a92](https://github.com/Tam3332/P01-IT-Helpdesk/blob/0996a9247062f3677b5410cfa08fa921efc52c25/src/backend/src/main/java/com/ojt/p01/service/AuthService.java): MAX_FAILED_ATTEMPTS5,FAIL_WINDOW5min,LOCK_DURATION15min, lockout trongmemory theoemail+IP.
- [Monitor main0996a92](https://github.com/Tam3332/P01-IT-Helpdesk/blob/0996a9247062f3677b5410cfa08fa921efc52c25/src/monitoring/monitor.py): R1threshold5/window300, alertkhôngcórequestID,dedup; runtimeflags có thể override nên phải xác nhận.
- [Gateway main0996a92](https://github.com/Tam3332/P01-IT-Helpdesk/blob/0996a9247062f3677b5410cfa08fa921efc52c25/nginx/nginx-waf.conf): login10r/m burst5 theoIP; HTTP429 phải phân lớp.

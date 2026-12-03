# Review PR93 ngày 03/12/2026

Người review: Nguyễn Trọng Khiêm.

Đã đọc đủ 15 file ở head `4166740d3219f036042023010270d1e7ff21330f`. Gói chọn lọc phù hợp để bàn giao kết quả rà soát No-Go và phương án trình bày fallback; chưa đủ điều kiện cấp Go hoặc ghi demo tuần7 PASS.

## Phạm vi đã tự kiểm

- Tính lại SHA256: 12/12 mục trong manifest chọn lọc khớp trước sửa metadata; sau khi làm rõ README, cập nhật đúng checksum README và tính lại 12/12. Không sửa byte mười file `selected/`, CSV provenance hoặc báo cáo offline của Hoà.
- Cả 15 file ban đầu khớp Git blob GitHub ở head đã đọc. Con số 14/14 do Hoà báo là bước kiểm local trước đó; không thay thành bằng chứng kiểm gói nguồn.
- 23 dòng provenance trỏ tới 10 file chọn lọc, hash đầu ra khớp; các dòng ghi verbatim có hash nguồn/đích nhất quán. Chưa có ZIP/TAR gốc để đối chiếu byte nguồn độc lập.
- Hai snapshot cách nhau 930 giây (15phút30giây); cùng năm tên container, StartedAt/status/restart-count/OOM flags giống nhau. File health có bốn healthy, monitoring running nhưng không cấu hình healthcheck. Không có bằng chứng quan sát liên tục, ID container hoặc mốc health đạt ban đầu trong hai snapshot này.
- Tổng các số đếm HTTP trong bảng WAF là 11.728, nhất quán nội bộ. Không có raw WAF/Application Audit/Alert JSONL để parse lại độc lập các thống kê hoặc xác minh R1 mới.
- Đã đọc nội dung và rà mẫu IPv4/private-key/token: không phát hiện dữ liệu nhạy cảm mới theo phạm vi đã kiểm. `.gitattributes` chỉ áp dụng trong `evidence/T7-03/`, không phải cấu hình runtime hay Git hook.

## Phạm vi nguồn chưa mở độc lập

ZIP/TAR nguồn lưu ngoài repo. Các kết quả CRC, 50 file, manifest47/47, root48/48 và danh sách phụ34/41 (6 lệch,1 thiếu) là kết quả Hoà cung cấp trong báo cáo offline. Khiêm chưa tự kiểm lại gói gốc hoặc nguyên nhân từng sai khác. Không diễn đạt toàn bộ chuỗi manifest là PASS; bản danh sách phụ còn sai khác, giữ nguyên nguồn để điều tra. Hash khớp không chứng minh nguồn xác thực hoặc bộ dữ liệu đầy đủ.

## Kết luận runtime và nghiệm thu

Giữ NO-GO: nguyên nhân reboot/restart chưa rõ, chưa có bằng chứng nginx-t/HTTPS/API smoke thành công cho lượt readiness mới, chưa lập baseline/runID được phê duyệt hoặc chứng minh đủ điều kiện Go. Hai snapshot và RestartCount0/OOMfalse không giải thích nguyên nhân sự kiện hay chứng minh không có gián đoạn giữa chúng.

Application Audit chuẩn bị 401/200 không phải lượt negative chính. Chín alert là lịch sử/ngữ cảnh; không có R1 mới được xác minh cho SEC-DEMO-02 tuần7. Số lượng record/mtime cuối phiên không thay baseline trước demo. Không ghi restart là automatic recovery hoặc persistence PASS; cleanup NOT RUN, recovery/lockout tuần7 NOT VERIFIED.

Fallback PR74 được chấp nhận làm nguồn trình bày lịch sử tuần6 đã review trước đó, không phải một lượt thực thi tuần7 mới. Kết quả một request/R2 của T7-02 tại PR91/92 được giữ riêng. T7-03 vẫn In progress; SEC02/04 PARTIAL, R01 OPEN, BUG012 High/Open, không security sign-off. Hoà có thể ghi nhận phần đã hoàn thành trong contribution là tổng hợp, đối chiếu và bàn giao gói No-Go/fallback được review; không đổi thành live-demo PASS từ việc merge PR.

Chỉ chỉnh README để làm rõ nguồn/phạm vi manifest và bổ sung biên nhận này; checksum README được cập nhật tương ứng. Không thay code/config/DB/TLS hoặc thực hiện thao tác VM. Bản gốc và các file chọn lọc được giữ nguyên byte.

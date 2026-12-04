# FP-2 rev2 – script execution v6 (đã freeze, CHƯA chạy thực tế) – 05/12/2026

Người soạn: Khánh (SE193903). Reviewer script: Nhi. Quyết định: Khiêm (05/12 00:26).

## Trạng thái
- **Script v6 được Nhi review và freeze** (SHA256 3/3, `bash -n` PASS, plan 35 ca / 70 request; 4 yêu cầu review v5 đã xử lý).
- **Execution thật: CHƯA CHẠY.** Theo báo cáo Khánh/Nhi: thiếu host Linux + Docker phù hợp (máy Khánh là Windows, không có pinned image CRS và `python:3.12-alpine`; preflight dừng ở bước kiểm image, 0 tài nguyên `fp2exec-` được tạo; môi trường hiện tại của Nhi không có Docker CLI).
- **0/70 request, behavioral regression NOT RUN.**
- Khiêm chọn phương án (b): **không** dùng host Docker của VM lab để chạy lại cho bản Final. Lượt Docker thật tiếp tục khi có môi trường test phù hợp.
- PR #103 vẫn Draft; FP-2/OBS-1 **Open**; chưa merge, chưa deploy, chưa chấp nhận residual risk.

## Hai mốc cần phân biệt
| Mốc | Nội dung | Kết quả |
|---|---|---|
| Attempt 1 (script v3, 04/12 22:54, Nhi) | Chạy trên host Docker thật | **STOP 0/70**: Log baseline `nginx -t` báo literal resolver `RESOLVERS` (`/etc/nginx/nginx.conf:22`), trước HTTP client stage. Readiness/entrypoint race là giả thuyết cần kiểm thêm; chưa chốt nguyên nhân và chưa đánh giá hành vi candidate. Cleanup PASS. Evidence: `../reviewed-rev2-stop-20261204/execution-validation/rev2-attempt1/` |
| Script v6 (05/12) | Đã sửa readiness (chờ entrypoint + nginx master/worker, 60s, log), network riêng từng variant, audit Serial, correlation 1-1, cleanup theo ID + theo tên, exit code theo cleanup/checksum | **Chưa chạy thực tế** – 0/70, regression NOT RUN |

Kết quả Docker giả (6/6 nhánh luồng điều khiển) ở `simulation/SIMULATION_RESULTS.md` **không phải PASS execution** và không được ghi như vậy.

## Nội dung thư mục
| File | Mô tả |
|---|---|
| `fp2-exec-test-rev2.sh` | Script v6 (bản freeze) |
| `fp2_lib.py` | Mock upstream / client / plan / analyzer (không đổi từ v3) |
| `TEST_MATRIX.md` | Ma trận 35 ca / 70 request (bảng không đổi từ v3) |
| `SHA256SUMS.txt` | Hash 3 file trên + toàn bộ file trong thư mục |
| `simulation/` | Docker giả, shim checksum và kết quả kiểm giả lập (chỉ để kiểm luồng script) |

Hash 3 file chính (đã được Nhi đối chiếu):
```
ffd0a4ccffce49e2894ea6f2e5ef214f0d143cf980b4f7a41757d25aefc1f2de  fp2-exec-test-rev2.sh
770008f4903a1a4b81bca7f741148281c658964c71e65f1ae46719b7014a9624  fp2_lib.py
0bd91ea114fce8a956fe76ebdf85f244fdbcdb2df949a8afd13081433f0612e5  TEST_MATRIX.md
```
Candidate rev2 dùng để chạy: SHA256 `dc63c6855d6240365714a91e9c1223604ef20a7d085e14e82019166748cf2b6f` (PR #103).

## Điều kiện cho lượt chạy thật tiếp theo
Linux + Docker; có sẵn pinned image `owasp/modsecurity-crs@sha256:c95914e1…` và `python:3.12-alpine` (script dùng `--pull never`); repo đã checkout PR #103 với candidate và fixture đúng checksum; không dùng network/port/volume/compose của lab; Khiêm xác nhận host trước khi chạy. Không sửa v6 trừ khi lượt chạy thật phát hiện lỗi mới.

## Phạm vi review khi lưu hồ sơ

Reviewer đối chiếu manifest 7/7, hash ba file freeze, cú pháp shell/Python và ma trận 35 ca; không chạy Docker, HTTP hoặc regression. Script, library và ma trận freeze được giữ nguyên byte. Lượt v6 chưa chạy thực tế do thiếu môi trường là báo cáo Khánh/Nhi; thư mục này chưa có log preflight thật để kiểm độc lập.

Sáu nhánh simulation là kết quả tác giả báo trên bản sao đã đổi candidate hash và readiness timeout, có thêm checksum shim. Chưa cung cấp runner tái tạo đầy đủ và raw log từng nhánh; reviewer không nhận là đã chạy lại 6/6 hoặc xác minh runtime của bản freeze. Dữ liệu HTTP/audit giả được sinh theo expected, không phải bằng chứng hiệu quả WAF.

Analyzer hiện đối chiếu một audit record theo X-Request-Id và HTTP status. Method/path/Host trong bảng kết quả lấy từ ma trận; chưa đối chiếu độc lập những trường này với native audit. Khi chạy thật cần giữ log nguồn, kiểm tính đầy đủ/duy nhất của 35 request mỗi variant và các liên kết transaction trước khi chốt kết quả.

Merge hồ sơ này không duyệt script để chạy trên host VM lab, không duyệt candidate hoặc residual risk; giữ quyết định (b), PR103 Draft và FP-2/OBS-1 Open.

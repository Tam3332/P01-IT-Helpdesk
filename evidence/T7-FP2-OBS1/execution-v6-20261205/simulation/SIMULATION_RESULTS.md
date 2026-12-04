# Kết quả kiểm GIẢ LẬP script v6 (Docker giả) – 05/12/2026

> **Đây KHÔNG phải kết quả execution.** Không có container, image, ModSecurity hay HTTP request thật nào được chạy.
> Mục đích chỉ là kiểm luồng điều khiển của script (STOP, cleanup, checksum, exit code). Không được ghi các dòng dưới đây thành PASS execution hoặc PASS regression.

## Môi trường kiểm
- Người chạy: Khánh (SE193903), qua trợ lý AI, trên môi trường Linux không có Docker.
- `DOCKER` trỏ tới `simulation/fake_docker_v6.py` (Docker giả, mô phỏng trọn luồng: tạo network/container, readiness, nginx -t, render override, cấu hình WAF, client, audit JSON, cp, rm, ps).
- Chạy trên **bản sao đã chỉnh** của `fp2-exec-test-rev2.sh`, khác bản lưu ở 2 điểm:
  1. `EXPECTED_CAND_SHA` thay bằng SHA của candidate giả trong repo giả (candidate rev2 thật không có trong môi trường kiểm).
  2. `READY_TIMEOUT=6` thay cho 60 để kiểm nhanh nhánh timeout.
- Nhánh checksum lỗi dùng `simulation/sha256sum_shim.sh` (giả `sha256sum -c` thất bại); bước kiểm fixture của bản sao trỏ thẳng `/usr/bin/sha256sum`.
- Dữ liệu audit/HTTP trong nhánh "thành công" là **do Docker giả tự sinh theo expected** của matrix, nên "35 PASS / correlation 70/70" ở nhánh đó chỉ chứng minh bộ phân tích đọc đúng dữ liệu, không nói gì về hành vi của candidate.

## Kết quả 6 nhánh (bản v6)
| # | Nhánh mô phỏng | Kỳ vọng | Quan sát |
|---|---|---|---|
| 1 | Luồng thành công (dữ liệu giả) | exit 0, "THANH CONG", cleanup PASS, checksum PASS | Đúng; phân tích đọc 35 ca, correlation 70/70 trên dữ liệu giả |
| 2 | Tồn dư sau khi test xong (ps theo tên trả 1 container) | exit 3, CLEANUP_RESULT=FAIL | Đúng (exit 3) |
| 3 | `sha256sum -c` thất bại | exit 4, CHECKSUM_RESULT=FAIL, không in THANH CONG | Đúng (exit 4) |
| 4 | `network create` treo (network vẫn được tạo, không trả ID) | STOP; cleanup dọn network theo đúng tên của lượt và xác minh | Đúng; network "theo tên, chưa đăng ký ID: da xoa – OK" |
| 5 | Container không xoá được | STOP; CLEANUP_RESULT=FAIL | Đúng |
| 6 | Gateway ở trạng thái exited dù có đủ dấu hiệu khác | STOP ngay, không READY | Đúng |

Kiểm tĩnh: `bash -n` PASS; `python3 -m py_compile fp2_lib.py` PASS; `plan` sinh đủ 35 ca / 70 request.

## Lịch sử kiểm giả lập các bản trước (tóm tắt)
- v5: CLI treo ở readiness (timeout rút còn 6s) → dừng đúng 6s, STOP, cleanup + checksum vẫn chạy; `docker logs` lỗi khi STOP → vẫn gọi die, có STOP.txt; container không xoá được → CLEANUP FAIL.
- v3/v4: nhánh STOP ở kiểm SHA candidate → cleanup PASS, CLEANUP.txt nằm trong checksum, quyền 700/600.

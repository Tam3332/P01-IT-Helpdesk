# Kết quả Newman Regression trên VM lab (04/12/2026)

- **Thời điểm chạy:** `2026-12-04 14:23 – 14:24 (UTC+7)`
- **Môi trường đích:** VM lab `https://<IP-VM>:8443/api/v1` (qua Nginx + WAF, `--insecure` cho chứng chỉ tự ký, `loginDelayMs=7000`)
- **Build kiểm thử:** Ứng dụng nhánh `main` bản B **`0996a92`** (`v0.6.1` + PR #79); **gateway trước PR #102** (PR #102 thu hẹp CSP merge lúc `14:52`).
- **Bộ kiểm thử:** `tests/newman/P01_API.postman_collection.json` + `tests/newman/P01_lab.postman_environment.json`
- **Dữ liệu test tạo trên lab:** Bộ collection tự tạo 2 ticket `[Newman ...]` (`HD-2026-0018`, `HD-2026-0019`) và 1 tệp đính kèm `sample.png`.
- **Tổng kết quả:**
  - **Requests:** **65 / 65** đạt (**0 failed**)
  - **Assertions:** **217 / 217** đạt (**0 failed**)
  - **Thời gian chạy:** `1m 15.1s`
  - **Thời gian phản hồi trung bình:** `195 ms` (`min: 29 ms`, `max: 1172 ms` — 100% đạt `< 2000 ms`, NFR04)
- **Lưu ý phạm vi:** Lượt chạy xác minh HTTP status, payload JSON và thời gian phản hồi trên VM lab; phần kiểm tra bản ghi raw `audit_events.jsonl` / DB tương ứng được đối chiếu từ đợt kiểm dev.

## Phạm vi đã kiểm chứng trên VM lab
1. **01 Đăng nhập và phiên (11 requests):** Đăng nhập 6 tài khoản demo (`200`), sai mật khẩu `401 INVALID_CREDENTIALS`, thiếu dữ liệu `400 VALIDATION_FAILED`, `GET /auth/me` hợp lệ `200`, không token / token giả `401`.
2. **02 Luồng P1 (29 requests):** `GET /categories` (`200`), tạo ticket (`201`), Manager tạo (`403`), sai dữ liệu (`400`), tìm kiếm theo mã ticket (`200`), `size=500` giới hạn về `100` (`200`), Anti-IDOR (`404`), `IT Staff` phân công (`403`), Manager phân công `CRITICAL` (`200`), `IN_PROGRESS` (`200`), ghi chú nội bộ (`201`, Employee không thấy khi `GET /comments`), bình luận `404`/`403`, upload PNG `201` / `.exe` `400` / Admin `403`, hoàn tất thiếu giải pháp `400`, `RESOLVED` (`200`), đóng ticket `404`/`200`, bình luận ticket đóng `422`, đánh giá `201` / trùng `422`, lịch sử vòng đời đầy đủ (`200`).
3. **03 Luồng P3 (12 requests):** Tạo và xử lý ticket 2 tới `RESOLVED`, lý do mở lại ngắn `400`, gửi yêu cầu mở lại `201`, gửi trùng `422`, đóng khi `REOPEN_PENDING` `422`, `IT Staff` xem danh sách mở lại `403`, Manager xem danh sách `PENDING` (`200`) và duyệt mở lại (không đổi người xử lý) → `REOPENED` (`200`).
4. **04 Quản trị, SLA, Dashboard (11 requests):** `Employee` gọi `/admin/users` `403`, `IT Staff` gọi `/users/it-staff` `403`, `IT Manager` xem SLA `200` / sửa SLA `403`, Admin đặt SLA `0` giờ `400`, xem mức không tồn tại `404`, Admin xem `audit-logs` `200`, Dashboard `/dashboard/stats` cho cả 4 vai trò (`200`).
5. **05 Đăng xuất (2 requests):** `POST /auth/logout` `200`, dùng lại token sau đăng xuất `401`.

# Retest 3 ca chức năng ngày 04/12/2026 (T7-06, Cường)

Chạy lại 3 ca trong 04 §2 theo danh sách việc ngày 04/12. Kết quả đã gộp vào 04 v2.16 qua PR #98.

| Mục | Giá trị |
|---|---|
| Môi trường | Dev (máy cá nhân), frontend Vite 5173, backend 8080, PostgreSQL Docker 5433 |
| Mã nguồn | 0996a92 (= v0.6.1 f71e3a3 + WAF-10 `TicketListCard.jsx`); 3 ca không liên quan WAF-10 |
| Thời gian | 04/12/2026, khoảng 12:00–12:10 (UTC+7) |
| Tài khoản | Tài khoản demo seed (staff, admin, manager); không ghi mật khẩu |

## Kết quả

| TC | Mong đợi (04 §2) | Thực tế | Kết quả | Ảnh |
|---|---|---|---|---|
| TC-HD-05.04 | IT Staff mở ticket không được giao → 404; audit AUTHZ_DENIED | Staff mở HD-2026-0001 (giao cho người khác): UI báo không tìm thấy hoặc không có quyền. Admin xem Nhật ký hệ thống: "Từ chối quyền truy cập (VIEW_TICKET)", Ticket HD-2026-0001, Thất bại, 12:04 | PASS (dev) | `EV-HD-05-04_staff_khong_xem_duoc_04-12.png`, `EV-HD-05-04_audit_AUTHZ_DENIED_04-12.png` |
| TC-HD-05.06 | Admin thấy toàn bộ ticket; FE chỉ đọc, không có nút nghiệp vụ | Admin có menu Ticket, xem được danh sách 15 ticket và chi tiết; trang chi tiết có banner chế độ chỉ đọc, không có nút nghiệp vụ, không bình luận được | PASS (dev); FAIL (FE) ngày 04/11 đã sửa | `EV-HD-05-06_admin_danh_sach_04-12.png`, `EV-HD-05-06_admin_chi_tiet_chi_doc_04-12.png` |
| TC-HD-13.03 | IT Manager lọc kết hợp status, priority, categoryId trả đúng ticket | Lọc Mới + Thấp + Sự cố Phần cứng trả 4 ticket (HD-2026-0003, 0006, 0007, 0008); đối chiếu danh sách 15 ticket của Admin: đúng 4 ticket thỏa cả 3 điều kiện | PASS (dev, 3/3 điều kiện) | `EV-HD-13-03_loc_3_dieu_kien_04-12.png` |

## Giới hạn

- Kết quả trên dev, chưa chạy lại trên lab; không thay regression lab.
- TC-HD-05.04: nhật ký có 2 dòng từ chối cùng phút 12:04 cho một lần mở trang; chưa kiểm nguyên nhân, chỉ dùng để xác nhận có bản ghi từ chối.
- Ảnh chụp toàn màn hình ứng dụng, không có thanh địa chỉ, mật khẩu, IP hoặc token.

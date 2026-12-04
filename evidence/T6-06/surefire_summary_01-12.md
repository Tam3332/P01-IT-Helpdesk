# Kết quả mvn test xuất từ surefire (T6-06)

- Thời điểm: 01/12/2026 23:01 (UTC+7) · Máy dev (Windows 11, Java 21.0.13 Eclipse Adoptium), PostgreSQL 18 Docker
- Mã nguồn: main `0996a92` (sau tag v0.6.1 `f71e3a3`; nhánh `cuong/t6-06-t7-06-docs`, không đổi code)
- Lệnh: `src\backend\.\mvnw.cmd clean test` · Nguồn: `src/backend/target/surefire-reports/TEST-*.xml` (26 file; 24 lớp có ca kiểm thử, 2 lớp cha chỉ chứa lớp con `@Nested`)
- **Tổng: 165 ca · 0 failure · 0 error · 0 skipped · BUILD SUCCESS** (thời gian chạy test 35,5 s; tổng lệnh 59,8 s)
- Ảnh màn hình: `mvn_test_165_01-12.png`. Báo cáo XML gốc không đưa vào repo (sinh lại bằng lệnh trên).
- So với lần chạy 27/11 (157 ca, `mvn_test_157_27-11.png`): thêm 8 ca do PR sau đó trên main – `ApiSecurityWebTest` +2, `JwtAuthenticationFilterTest` +5, `AuditLogServiceTest` +1 (lớp mới).
- Coverage JaCoCo: **không làm** – sheet ghi "nếu kịp"; cần thêm plugin vào `pom.xml` (thay đổi build) trong thời gian đóng băng tính năng (R-06).

| # | Lớp kiểm thử | Số ca | Failure | Error | Skipped | Thời gian (s) | Ghi chú |
|---|---|---|---|---|---|---|---|
| 1 | `P01ApplicationTests` | 1 | 0 | 0 | 0 | 14.621 |  |
| 2 | `audit.AuditLoggerTest` | 5 | 0 | 0 | 0 | 3.782 |  |
| 3 | `controller.ApiSecurityWebTest` | 17 | 0 | 0 | 0 | 12.668 | 15 → 17 |
| 4 | `security.JwtAuthenticationFilterTest` | 12 | 0 | 0 | 0 | 1.031 | 7 → 12 |
| 5 | `service.AttachmentServiceTest` | 9 | 0 | 0 | 0 | 0.565 |  |
| 6 | `service.AuditLogServiceTest` | 1 | 0 | 0 | 0 | 0.027 | mới (1) |
| 7 | `service.AuthServiceLockoutTest` | 7 | 0 | 0 | 0 | 0.156 |  |
| 8 | `service.AuthServiceLoginTest` | 8 | 0 | 0 | 0 | 0.051 |  |
| 9 | `service.AuthServiceTest` | 5 | 0 | 0 | 0 | 0.063 |  |
| 10 | `service.CommentServiceTest` | 8 | 0 | 0 | 0 | 0.076 |  |
| 11 | `service.DashboardServiceTest` | 2 | 0 | 0 | 0 | 0.045 |  |
| 12 | `service.SlaBackgroundWorkerTest` | 1 | 0 | 0 | 0 | 0.014 |  |
| 13 | `service.SlaFallbackTest` | 6 | 0 | 0 | 0 | 0.669 |  |
| 14 | `service.TicketDateRangeTest` | 4 | 0 | 0 | 0 | 0.010 |  |
| 15 | `service.TicketSearchScopeTest` | 6 | 0 | 0 | 0 | 0.718 |  |
| 16 | `service.TicketServiceTest$BrHd01Test` | 3 | 0 | 0 | 0 | 0.024 |  |
| 17 | `service.TicketServiceTest$BrHd02Test` | 5 | 0 | 0 | 0 | 0.095 |  |
| 18 | `service.TicketServiceTest$BrHd04Test` | 2 | 0 | 0 | 0 | 0.037 |  |
| 19 | `service.TicketServiceTest$BrHd05Test` | 3 | 0 | 0 | 0 | 0.132 |  |
| 20 | `service.TicketStatusTransitionValidatorTest$AllowedTransitionsSetTest` | 7 | 0 | 0 | 0 | 0.033 |  |
| 21 | `service.TicketStatusTransitionValidatorTest$InvalidTransitionsTest` | 32 | 0 | 0 | 0 | 0.505 |  |
| 22 | `service.TicketStatusTransitionValidatorTest$ValidTransitionsTest` | 9 | 0 | 0 | 0 | 0.016 |  |
| 23 | `service.UserServiceAuditTest` | 6 | 0 | 0 | 0 | 0.169 |  |
| 24 | `service.UserServiceResetPasswordTest` | 6 | 0 | 0 | 0 | 0.032 |  |
| | **Tổng** | **165** | 0 | 0 | 0 | 35.5 | |

Ghi chú: `P01ApplicationTests` (nạp toàn bộ context) cần PostgreSQL đang chạy ở `localhost:5433`; lần chạy đầu 22:47 lỗi 1 ca này vì Docker Desktop chưa bật (164/165, `Connection to localhost:5433 refused`), bật lại Postgres rồi chạy lại đạt 165/165. Các lớp còn lại là unit/WebMvc test không cần DB. Log WARN `[SLA] Thiếu SLAConfig…` khi chạy là log cố ý của `SlaFallbackTest`.

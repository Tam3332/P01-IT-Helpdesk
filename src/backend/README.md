# Backend P01

REST API của hệ thống P01 IT Helpdesk: đăng nhập JWT, ticket, bình luận, tệp đính kèm, SLA, dashboard, quản trị người dùng và audit log. Người phụ trách: Cường (DB, Auth, CRUD API) và Trí (workflow, SLA, dashboard).

| Thành phần | Phiên bản |
|---|---|
| Java | 21 |
| Spring Boot | 3.3.4 (Web, Security, Data JPA, Validation, Actuator) |
| springdoc-openapi | 2.6.0 |
| CSDL | PostgreSQL 18 (Docker image `postgres:18-alpine`) |

## 1. Cấu trúc mã

```
src/backend/src/main/java/com/ojt/p01/
├── controller/   13 controller REST, tiền tố /api/v1
├── service/      nghiệp vụ (ticket, SLA, reopen, user, auth, upload…)
├── repository/   Spring Data JPA
├── entity/       ánh xạ bảng trong database/schema.sql
├── dto/          request (có Bean Validation) và response
├── security/     JwtTokenProvider, JwtAuthenticationFilter
├── config/       SecurityConfig (phân quyền theo URL), cấu hình khác
├── audit/        ghi Security Audit Log dạng JSON Lines (SDD §7)
└── exception/    ErrorCode và GlobalExceptionHandler
```

Schema và dữ liệu khởi tạo nằm ở `database/` tại gốc repo (`schema.sql`, `init_data.sql`, `init_demo_users.sql`, `migrations/`). Hibernate chạy `ddl-auto=validate`: chỉ kiểm schema khớp entity, không tự tạo bảng.

## 2. Chạy trên máy dev

Yêu cầu: JDK 21, Docker Desktop. Maven không cần cài, dùng wrapper `mvnw`.

1. Tạo `.env` ở gốc repo từ `.env.example` (không commit `.env`).
2. Bật PostgreSQL: `docker compose up -d postgres`. Lần đầu tạo volume, container tự nạp 3 file SQL trong `database/`.
   Compose không mở cổng DB ra máy. Để backend chạy ngoài Docker kết nối được, tạo `docker-compose.override.yml` riêng (không commit) mở cổng `5433:5432` cho service `postgres` và nối thêm mạng public.
3. Chạy backend (profile mặc định `dev`):
   ```powershell
   cd src\backend
   .\mvnw.cmd spring-boot:run
   ```
   Kiểm tra: `curl.exe http://localhost:8080/actuator/health` trả `{"status":"UP"}`.

Sau khi khởi động lại máy cần bật lại PostgreSQL trước khi chạy backend.

## 3. Biến môi trường

| Biến | Mặc định trong `application.yml` | Ghi chú |
|---|---|---|
| `SPRING_DATASOURCE_URL` | `jdbc:postgresql://localhost:5433/p01_db` | Trong Docker: compose tự đặt |
| `SPRING_DATASOURCE_USERNAME` / `_PASSWORD` | giá trị dev | Lab lấy từ `.env` (`POSTGRES_*`) |
| `JWT_SECRET` | khóa dev cố định | **Chỉ dùng trên máy dev.** Compose bắt buộc đặt trong `.env` (`openssl rand -hex 32`), thiếu thì không khởi động. Khóa phải ≥ 32 byte |
| `JWT_EXPIRATION_MS` | `900000` (15 phút) | ADR-02 |
| `SPRING_PROFILES_ACTIVE` | `dev` | Image Docker đặt `prod`, nhưng repo chưa có `application-prod.yml` nên cấu hình vẫn lấy từ `application.yml` (profile chỉ là nhãn) |
| `SPRING_JPA_HIBERNATE_DDL_AUTO` | `validate` | |
| `AUDIT_LOG_FILE` | `logs/audit_events.jsonl` | Trong Docker trỏ vào volume log |

Giới hạn upload: 10 MB mỗi tệp, 11 MB mỗi request (khớp `client_max_body_size 11m` của Nginx).

## 4. Tài liệu API

- **Hợp đồng API chính thức:** [`openapi.yaml`](../../openapi.yaml) ở gốc repo, đối chiếu với code ngày 01/12/2026 (main `0996a92`): đủ 45/45 endpoint.
- **Swagger UI**: `http://localhost:8080/swagger-ui.html`, spec sinh tự động: `http://localhost:8080/v3/api-docs`. Backend mở hai đường dẫn này ở mọi profile (`SecurityConfig` để `permitAll`, chưa có cấu hình tắt springdoc); trên lab chỉ có Nginx chặn (trả 404) để không lộ cấu trúc API.
- Mọi endpoint (trừ đăng nhập) cần header `Authorization: Bearer <accessToken>`. Lỗi trả theo dạng `{ "success": false, "message", "error": { "code", "message", "details" }, "timestamp" }` (`common/ApiResponse.java`), mã `error.code` lấy từ `exception/ErrorCode.java`.

### Danh sách endpoint và quyền (theo `SecurityConfig`)

"Đã đăng nhập" nghĩa là chỉ cần token hợp lệ ở tầng URL; quyền trên từng ticket (chủ ticket, người được giao) kiểm tiếp trong service và trả 404 khi không có quyền (SecRS PC-03).

| Nhóm | Endpoint | Quyền ở tầng URL |
|---|---|---|
| Auth | `POST /auth/login` | Public |
| | `POST /auth/logout`, `GET /auth/me`, `POST /auth/change-password` | Đã đăng nhập |
| Ticket | `GET /tickets`, `GET /tickets/{id}`, `GET /tickets/{id}/history`, `GET /tickets/statuses`, `GET /tickets/priorities` | Đã đăng nhập |
| | `POST /tickets` | EMPLOYEE |
| | `PUT /tickets/{id}/assign` | IT_MANAGER |
| | `PATCH /tickets/{id}/status`, `POST /tickets/{id}/close` | Đã đăng nhập |
| Mở lại | `POST /tickets/{id}/reopen` | EMPLOYEE |
| | `GET /reopen-requests`, `POST /reopen-requests/{id}/approve`, `POST /reopen-requests/{id}/reject` | IT_MANAGER |
| Bình luận | `GET`, `POST /tickets/{ticketId}/comments` | Đã đăng nhập |
| Tệp đính kèm | `GET /tickets/{ticketId}/attachments`, `GET /tickets/{ticketId}/attachments/{attachmentId}` | Đã đăng nhập |
| | `POST /tickets/{ticketId}/attachments` | EMPLOYEE, IT_STAFF, IT_MANAGER |
| Đánh giá | `GET`, `POST /tickets/{idOrNumber}/feedback` | Đã đăng nhập |
| Danh mục | `GET /categories` | Đã đăng nhập |
| | `GET`, `POST /admin/categories`; `GET`, `PUT`, `DELETE /admin/categories/{id}`; `PATCH /admin/categories/{id}/status` | ADMIN |
| SLA | `GET /admin/sla-configs`, `GET /admin/sla-configs/{priority}` | IT_MANAGER, ADMIN |
| | `PUT /admin/sla-configs/{priority}` | ADMIN |
| Dashboard | `GET /dashboard/stats`, `GET /dashboard/sla-monitor` | Mọi role |
| Thông báo | `GET /notifications` | Đã đăng nhập |
| Người dùng | `GET /users/it-staff` | IT_MANAGER |
| | `GET`, `POST /admin/users`; `PUT /admin/users/{userId}`; `PATCH /admin/users/{userId}/role`; `PATCH /admin/users/{userId}/status`; `POST /admin/users/{userId}/reset-password` | ADMIN |
| Audit | `GET /admin/audit-logs` | ADMIN |

Tất cả đường dẫn có tiền tố `/api/v1`.

### Quy tắc bảo mật chính

| Quy tắc | Giá trị | Nguồn |
|---|---|---|
| Hết hạn access token | 15 phút | ADR-02 |
| Đăng xuất | Token đưa vào blacklist, dùng lại trả 401 | ADR-02 |
| Khóa đăng nhập | Sai 5 lần trong 5 phút (đếm theo email + IP) → 429 `TOO_MANY_LOGIN_ATTEMPTS`, khóa 15 phút; audit ghi sự kiện `ACCOUNT_LOCKED` | SRS UC-01 2b, IA-HD05 |
| Tự đổi mật khẩu | Tối đa 3 lần/ngày, quá thì 429 `PASSWORD_CHANGE_LIMIT_EXCEEDED` | `ErrorCode.java` |
| Đổi mật khẩu, đổi role, khóa tài khoản, Admin reset mật khẩu | Mọi token cấp trước đó trả 401 | BUG-HD-008 |
| Admin reset mật khẩu | Bắt buộc nhập mật khẩu tạm 8–100 ký tự (trống → 400), người dùng phải đổi ở lần đăng nhập sau | BUG-HD-012 |
| Không có quyền trên ticket | 404 (không lộ ticket tồn tại) | SecRS PC-03 |

## 5. Kiểm thử

```powershell
cd src\backend
.\mvnw.cmd test
```

- `P01ApplicationTests` nạp toàn bộ context nên cần PostgreSQL đang chạy; các lớp còn lại là unit/WebMvc test, không cần DB.
- Kết quả gần nhất và bảng theo từng lớp: [`evidence/T6-06/surefire_summary_01-12.md`](../../evidence/T6-06/surefire_summary_01-12.md).
- Kiểm thử API (Postman/Newman) và đo hiệu năng: [`evidence/T6-06/`](../../evidence/T6-06/README.md).

## 6. Build Docker

`src/backend/Dockerfile` build 2 tầng (Maven → JRE 21), chạy bằng user không phải root `p01`, healthcheck `/actuator/health`. Image được dựng qua `docker compose` ở gốc repo; xem `DEPLOY_NOTES.md` cho triển khai lab.

## 7. Quy ước khi gửi PR

Xem [quy trình nhánh và gửi PR](../../README.md#nhánh-làm-việc-và-người-phối-hợp). Mỗi BUG một PR riêng, ghi BUG-ID trong tiêu đề. Không commit `.env`, `docker-compose.override.yml`, `logs/`, `uploads/`.

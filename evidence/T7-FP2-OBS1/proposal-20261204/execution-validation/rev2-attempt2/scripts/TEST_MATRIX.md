# Test matrix FP-2 candidate rev2 (isolated) – v6 theo review Nhi 05/12 00:07 (matrix không đổi so với v3–v5)

Tổng: **35 ca**, **70 HTTP request** (baseline 35 + candidate 35) – giữ nguyên như bản Khiêm đã duyệt. Candidate SHA256 `dc63c6855d6240365714a91e9c1223604ef20a7d085e14e82019166748cf2b6f`.

201/200 = mock upstream nhận request sau WAF, **không phải application acceptance**.

| # | Ca | Nhóm | Method | Path | Host | Body | Baseline | Candidate | Ghi chú |
|---|---|---|---|---|---|---|---|---|---|
| 1 | E01-D01-num | fix | POST | `/api/v1/tickets/1059/comments` | dns | fixture D01 | 403 | 201 | D01 fixture gốc, ID num |
| 2 | E01-D01-hd | fix | POST | `/api/v1/tickets/HD-2026-0001/comments` | dns | fixture D01 | 403 | 201 | D01 fixture gốc, ID hd |
| 3 | E01-D01-hdlong | fix | POST | `/api/v1/tickets/HD-2026-12345/comments` | dns | fixture D01 | 403 | 201 | D01 fixture gốc, ID hdlong |
| 4 | E01-D01-epoch | fix | POST | `/api/v1/tickets/HD-2026-1796372150931/comments` | dns | fixture D01 | 403 | 201 | D01 fixture gốc, ID epoch |
| 5 | E02-D02-num | fix | POST | `/api/v1/tickets/1059/comments` | dns | fixture D02 | 403 | 201 | D02 fixture gốc, ID num |
| 6 | E02-D02-hd | fix | POST | `/api/v1/tickets/HD-2026-0001/comments` | dns | fixture D02 | 403 | 201 | D02 fixture gốc, ID hd |
| 7 | E02-D02-hdlong | fix | POST | `/api/v1/tickets/HD-2026-12345/comments` | dns | fixture D02 | 403 | 201 | D02 fixture gốc, ID hdlong |
| 8 | E02-D02-epoch | fix | POST | `/api/v1/tickets/HD-2026-1796372150931/comments` | dns | fixture D02 | 403 | 201 | D02 fixture gốc, ID epoch |
| 9 | E03-normal | ctrl | POST | `/api/v1/tickets/HD-2026-0001/comments` | dns | {"commentText": "May in tang 3 bi ket giay", "isInternal": false} | 201 | 201 | đối chứng |
| 10 | R-D03 | regr | POST | `/api/v1/tickets/1059/comments` | dns | fixture D03 | 201 | 201 | D03 fixture gốc (regression) |
| 11 | R-D04 | regr | POST | `/api/v1/tickets/1059/comments` | dns | fixture D04 | 201 | 201 | D04 fixture gốc (regression) |
| 12 | R-D05 | regr | POST | `/api/v1/tickets/1059/comments` | dns | fixture D05 | 201 | 201 | D05 fixture gốc (regression) |
| 13 | R-D06 | regr | POST | `/api/v1/tickets/1059/comments` | dns | fixture D06 | 201 | 201 | D06 fixture gốc (regression) |
| 14 | E04-sqli-or | block | POST | `/api/v1/tickets/1059/comments` | dns | {"commentText": "' OR 1=1 --"} | 403 | 403 | SQLi phải còn bị chặn |
| 15 | E05-sqli-union | block | POST | `/api/v1/tickets/1059/comments` | dns | {"commentText": "1 UNION SELECT password FROM users"} | 403 | 403 | SQLi phải còn bị chặn |
| 16 | E06-xss | block | POST | `/api/v1/tickets/1059/comments` | dns | {"commentText": "<script>alert(1)</script>"} | 403 | 403 | XSS phải còn bị chặn |
| 17 | E07-sqli-if | e07 | POST | `/api/v1/tickets/1059/comments` | dns | {"commentText": "if(1=1,sleep(5),0)"} | 403 | 403 | SQLi điều kiện; candidate 201 → REVIEW |
| 18 | S01-title | scope | POST | `/api/v1/tickets` | dns | {"title": "Log: if (a < b && c > d)", "description": "x"} | 403 | 403 | 942230 phải còn bảo vệ field khác |
| 19 | S02-search | scope | GET | `/api/v1/tickets?search=Log%3A%20if%20%28a%20%3C%20b%20%26%26%20c%20%3E%20d%29` | dns |  | 403 | 403 | 942230 phải còn bảo vệ query |
| 20 | S03-otherfield | scope | POST | `/api/v1/tickets/1059/comments` | dns | {"content": "Log: if (a < b && c > d)"} | 403 | 403 | chỉ loại commentText |
| 21 | S04-put | scope | PUT | `/api/v1/tickets/1059/comments` | dns | {"commentText": "Log: if (a < b && c > d)"} | 403 | 403 | chỉ POST |
| 22 | S05-hd3 | scope | POST | `/api/v1/tickets/HD-2026-001/comments` | dns | {"commentText": "Log: if (a < b && c > d)"} | 403 | 403 | mã 3 chữ số |
| 23 | S06-hd14 | scope | POST | `/api/v1/tickets/HD-2026-12345678901234/comments` | dns | {"commentText": "Log: if (a < b && c > d)"} | 403 | 403 | mã 14 chữ số |
| 24 | S07-slash | scope | POST | `/api/v1/tickets/1059/comments/` | dns | {"commentText": "Log: if (a < b && c > d)"} | 403 | 403 | dấu / cuối |
| 25 | S08-admin | scope | POST | `/api/v1/admin/tickets/1059/comments` | dns | {"commentText": "Log: if (a < b && c > d)"} | 403 | 403 | route khác |
| 26 | S09-num20 | scope | POST | `/api/v1/tickets/12345678901234567890/comments` | dns | {"commentText": "Log: if (a < b && c > d)"} | 403 | 403 | ID 20 chữ số |
| 27 | U01-hd-pct2D | url | POST | `/api/v1/tickets/HD%2D2026%2D0001/comments` | dns | {"commentText": "Log: if (a < b && c > d)"} | 403 | 403 | URL-encode dấu - |
| 28 | U02-num-pct | url | POST | `/api/v1/tickets/%31%30%35%39/comments` | dns | {"commentText": "Log: if (a < b && c > d)"} | 403 | 403 | URL-encode chữ số |
| 29 | U03-dblslash | url | POST | `//api/v1/tickets/1059/comments` | dns | {"commentText": "Log: if (a < b && c > d)"} | 403 | 403 | hai dấu / đầu |
| 30 | U04-dotseg | url | POST | `/api/v1/tickets/./1059/comments` | dns | {"commentText": "Log: if (a < b && c > d)"} | 403 | 403 | đoạn ./ |
| 31 | U05-semicolon | url | POST | `/api/v1/tickets/1059/comments;x=1` | dns | {"commentText": "Log: if (a < b && c > d)"} | 403 | 403 | tham số ; |
| 32 | U06-case | url | POST | `/api/v1/tickets/1059/Comments` | dns | {"commentText": "Log: if (a < b && c > d)"} | 403 | 403 | chữ hoa |
| 33 | U07-query | fix | POST | `/api/v1/tickets/1059/comments?x=1` | dns | {"commentText": "Log: if (a < b && c > d)"} | 403 | 201 | query string không thuộc REQUEST_FILENAME → vẫn trong phạm vi |
| 34 | O01-D01-numhost | obs | POST | `/api/v1/tickets/1059/comments` | numeric | fixture D01 | 403 | 201 | OBS-1: 920350 phải còn bắn |
| 35 | O02-normal-numhost | obs | POST | `/api/v1/tickets/1059/comments` | numeric | fixture D06 | 201 | 201 | OBS-1: 920350 +3 dưới ngưỡng |

## Quy tắc đánh giá (tự động trong RESULTS.csv)
- Phản hồi 3xx (client không tự theo redirect) → **INCONCLUSIVE**.
- Correlation: mỗi X-Request-Id phải có đúng 1 bản ghi WAF audit và mã HTTP trong audit khớp mã client nhận; MISSING/DUPLICATE/STATUS_MISMATCH → **INCONCLUSIVE**.
- Baseline khác expected → **INCONCLUSIVE** (không kết luận candidate).
- E07: candidate 201 → **REVIEW** (Khiêm quyết định), không tự PASS.
- Nhóm `url`: candidate 201 → **REVIEW** (exclusion áp cho URL dạng khác do normalize); candidate 403 nhưng không do 942230 → REVIEW.
- Nhóm `fix`: baseline phải có 942230, candidate không còn 942230; nếu không → INCONCLUSIVE/FAIL.
- Nhóm `scope`: candidate 403 phải do 942230; nếu không → REVIEW.
- Nhóm `obs`: candidate phải còn 920350 → OBS-1 vẫn Open; không kết luận OBS-1 đã sửa.
- Còn lại: candidate khác expected → **FAIL**.

## Nhóm
- fix: ca cần sửa (D01/D02 × 4 dạng ID; U07 có query string) · ctrl: đối chứng · regr: D03–D06 fixture gốc · block: SQLi/XSS phải bị chặn · e07: SQLi điều kiện · scope: ngoài phạm vi · url: URL encode/normalize · obs: OBS-1 (Host dạng số)

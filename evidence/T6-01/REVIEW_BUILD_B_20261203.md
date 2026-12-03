# Đối chiếu bản B ngày 03/12/2026

Người đối chiếu: Nguyễn Trọng Khiêm. Runtime/header/image do Chính cung cấp trong tin nhắn ngày 03/12, sau reboot khoảng 11:49; không phải lượt VM do người tổng hợp chạy.

03/12: Khiêm đã hoàn tất tổng hợp các nguồn PR70/74/76/78, review mã PR79, bộ hồ sơ PR80/82 và review procedure T7-03. Đã đối chiếu CSP bản B do Chính gửi với source 0996a92 và 701c00c: policy giống nhau, BUG009 chưa Fixed. Đây là phần review/tổng hợp đã xong; không đồng nghĩa toàn bộ task đã nghiệm thu.

Nguồn runtime là tin Chính ngày 03/12 sau reboot khoảng 11:49: source 0996a92; db/backend/frontend/gateway healthy; header GET / trả 200, HSTS max-age=31536000, X-Content-Type-Options nosniff một dòng, X-Frame-Options DENY, Referrer-Policy strict-origin-when-cross-origin. CSP còn style-src 'unsafe-inline' và allowlist Google Fonts, khớp cấu hình source. Chưa tự chạy VM hoặc đối chiếu raw header file trong lượt review này.

Smoke B-ON-0212 được Chính báo chạy 17:16 giờ Việt Nam ngày 02/12: 11 probe GET, 0 lỗi, không xác minh TLS. Tách riêng với kiểm header sau reboot ngày 03/12; chưa nhận smoke-on.json trong dữ liệu cung cấp. Chưa thay kết quả WAF-10 hoặc nghiệm thu TLS bằng smoke này.

BUG-HD-009 Medium: dòng 07 §8 của nhóm được đọc ngày 03/12 đã ghi Accepted risk riêng lab SHA 0996a92, từ 03/12 đến 23:59 ngày 06/12/2026 giờ Việt Nam; chưa Fixed. Đây là phạm vi mới trong hồ sơ hiện hành, không kế thừa ngoại lệ 28/11 của 701c00c. Hết hiệu lực sớm khi đổi SHA/CSP/phạm vi hoặc đưa ngoài lab. Chính xử lý, Nhi review, Khánh retest trước hạn. Nguồn quyết định là dòng 07 §8 hiện hành; không tạo chữ ký hay coi đây là security sign-off. Không bao gồm FP-2/OBS-1, TLS/Trivy hoặc các finding khác.

[Nguồn cấu hình bản B](https://github.com/Tam3332/P01-IT-Helpdesk/blob/0996a9247062f3677b5410cfa08fa921efc52c25/nginx/nginx-waf.conf#L52-L58) và [đặc tả CSP](https://www.w3.org/TR/CSP3/#directive-default-src).

## Danh tính image do Chính cung cấp

- Backend: `sha256:4772056addcce766eebb39705600bd35ae60cad59ff70fa366e3f28421d98102`
- Frontend: `sha256:f9b54b16c1ef98161bb1144965cc4fb3d4d1011f6c7603c6a04f00e23d712bf9`
- Gateway: `sha256:c95914e1855c41791e6745c2a63864a218f99e04948b64d8b31cb7b29b1ba5b3`

Image ID/digest theo người triển khai báo; chưa tự xác minh liên kết image với source SHA bằng build attestation. Không ghi image ID là registry digest nếu nguồn không phân biệt.

## CSP được Chính gửi

```text
default-src 'self'; style-src 'self' 'unsafe-inline' https://fonts.googleapis.com; font-src 'self' https://fonts.gstatic.com; img-src 'self' data: blob:; connect-src 'self'; frame-ancestors 'none'; base-uri 'self'; form-action 'self'
```

Cấu hình nginx/nginx-waf.conf của 701c00c và 0996a92 giống nhau; nguyên giá trị CSP được gửi khớp dòng add_header trên source. Không có script-src riêng nên script dùng fallback default-src self, không đồng nghĩa script được phép unsafe-inline. Chưa chứng minh không có XSS bằng phép đối chiếu cấu hình hoặc smoke GET.

## Những kết quả không thay đổi

SEC02/04 PARTIAL, R01 OPEN, BUG012 High/Open; TLS PARTIAL và Trivy còn tồn. WAF-10 vẫn chờ Khánh retest giao diện khi search bị chặn trên bản B. Demo tuần 7 chưa có evidence kết quả trong dữ liệu được cung cấp. Header nosniff một dòng chỉ xác nhận phạm vi GET / do Chính báo; không đóng finding lặp header trên mọi status/route. Không tự gia hạn FP-2/OBS-1 từ đề xuất BUG009.

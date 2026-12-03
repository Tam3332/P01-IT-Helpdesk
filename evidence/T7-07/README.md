# T7-07: evidence BUG-HD-009 cho bản B (0996a92)

- Source SHA: 0996a9247062f3677b5410cfa08fa921efc52c25 (main, v0.6.1 + PR #79)
- Môi trường: VM lab nhóm, WAF On PL1 (ngưỡng 5/4). Header lấy tại / bằng curl ngày 03/12/2026 sau khi VM reboot.
- Image: backend sha256:4772056addcce766eebb39705600bd35ae60cad59ff70fa366e3f28421d98102; frontend sha256:f9b54b16c1ef98161bb1144965cc4fb3d4d1011f6c7603c6a04f00e23d712bf9; gateway sha256:c95914e1855c41791e6745c2a63864a218f99e04948b64d8b31cb7b29b1ba5b3.
- headers-B-0996a92.txt: header phản hồi tại /; CSP còn 'unsafe-inline' ở style-src và host Google Fonts. X-Content-Type-Options chỉ 1 dòng.
- smoke-on.json: smoke WAF On, run B-ON-0212, 02/12/2026 17:16 giờ VN, 11 probe GET. Không xác minh TLS; SHA xác minh riêng ở trên.
- Quyết định: Accepted risk cho BUG-HD-009 chỉ cho lab SHA 0996a92, từ 03/12/2026 đến 23:59 ngày 06/12/2026 (Nguyễn Trọng Khiêm). Hết hiệu lực khi đổi SHA, CSP hay phạm vi, hoặc đưa ra ngoài lab. Chưa Fixed. Chính xử lý, Nhi review, Khánh retest trước hạn.

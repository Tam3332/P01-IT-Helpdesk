# Review Access Matrix v1.5 ngày04/12/2026

Head đã review: 65374d99afdde0dace0a716a8311baac33a1aa1f. PR95 merge 9ced5e937b1a4c1b7e3d80bad73930aaa88b8ca9.

Access Matrix v1.5 – 04/12/2026: bổ sung đối chiếu bản B, không đổi quyền. PR #95 đã được Khiêm review và merge 9ced5e9: Sheet1 giữ nguyên 180 ô quyền, 45/45 operation khớp mapping controller trên main 7265453. Bản B 0996a92 có IDOR 404/đối chứng 200 và WAF-10 PASS scoped theo PR86; audit MATCH 1/1 theo tóm tắt Hoà/Chính đã che ở PR91, reviewer chưa mở JSONL gốc; R2 DETECTED không có request ID riêng. Không chạy lại toàn bộ SEC-TC trên bản B; giữ SEC02/04 PARTIAL, R01 OPEN, BUG012 High/Open và các finding/ngoại lệ theo 07. Nguồn: docs/P01_Access_Matrix.xlsx, sheet “Đối chiếu bản B 03-12”; evidence/T7-02/.

Kiểm tra: Sheet1 cùng XML, toàn bộvalues/formulas và180ôquyền không đổi;2sheetlịch sử khôngđổi;sheetfinal28/11chỉsửaC2/C11. Đối chiếu45operation vớicontroller tại7265453, khôngthiếu/thừa. Đã xem đủsheetbảnB và2ôcậpnhật, ZIP integrity và nội dung mới không cóIPthật/token/privatekey.

45/45 là đối chiếu mapping tĩnh, không phải45ca test lab mới. Không đổi quyền,code,config,VM hoặc securitysign-off. Audit nguồn là bản tóm tắtownerđãche,khôngphảiJSONLgốc;alertkhôngcórequestID. GiữFP2/OBS1Open/ngoạilệcũhếthiệulực,BUG009theophạmvilabBriêng,BUG012High/Open.

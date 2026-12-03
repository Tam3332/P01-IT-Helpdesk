# Review PR91 ngày03/12/2026

Người review: Nguyễn Trọng Khiêm.

Nguồn ban đầu: PR91, head60ac32e45f11adbb2ff41fab285cbe46adce42fe. Đã đọc README vàaudit_r2_20261203.txt, đối chiếu ảnh response header vàrequests_20261203.txt từPR86. Ảnh V-HD-21 đổi thànhEV-HD-21, giữ nguyên byte, SHA256 ed4cd3db6384fc4f7a8a2fc0aa6176fedd8dd89932d10b3eb50d61945e930225. Không có lượtVM/test mới do người review chạy.

Request b9dd0a8b9fb3e3683b91e3f86268fd46 có ảnhX-Request-Id/X-Correlation-Id vàDate05:57:55GMT, khớp logHTTP404 lúc12:57:55VN. Bản tóm tắt Hoà/Chính ghi audit05:57:55.73Z, AUTHZ_DENIED/VIEW_TICKET,EMPLOYEE,404,DENIED, cùngcorrelation_id. Chấp nhận ghi nhận MATCH1/1 trong phạm vi đối chiếu của Hoà/Chính, có nguồn tóm tắt đãche; không khẳng định người tổng hợp đã mởJSONLgốc hoặc tất cảrequest đều khớp.

R2_UNAUTHORIZED_TICKET_ACCESS,MEDIUM,DETECTED,detected_at05:59:23Z(12:59:23VN),event_count3 theo bản tóm tắt. Alert không córequestID: chỉ liên hệ theo rule/thời gian/nhóm sự kiện do Hoà xác nhận, không gắn mộtrequestID choalert và không suy ra3HTTPrequests độc lập. Chưa đủ dữ liệu công khai để review độc lập toàn bộwindow/actor grouping/baseline/dedup/CLI options.

Đã làm rõ nguồn và giới hạn trongREADME; giữ nguyên byte bản tóm tắt Hoà cung cấp và ảnh đổi tên. Không có email/IP/token/privatekey mới trong hai nội dung bổ sung; tên tài khoản demo trênREADME gốc là fixture lab đã có.

T7-02 vẫnReview, kết quả IDOR/UI và correlation1request/R2 theo xác nhận chủ kỹ thuật được ghi riêng. SEC02/04PARTIAL,R01OPEN,BUG012High/Open giữ nguyên; FP2/OBS1Open/ngoại lệ cũ hết hiệu lực không đổi.

Tách sự kiện20:07: bằng chứng này thuộc lượt12:57–12:59, được báo trích20:06:51; không chứng minh ổn định/recovery/persistence sau restart và không cấpGo SEC-DEMO-02. T7-03 vẫnNo-Go/maintestNOTRUN theo Hoà, chờ Chính xác minh runtime/baseline mới và review preflight.

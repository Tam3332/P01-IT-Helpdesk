# FP-2/OBS-1: tình trạng hạn và quyết định ghi hồ sơ ngày03/12/2026

Nguyễn Trọng Khiêm — IA Lead.

| Mục | Hạn cũ | Kết luận hiện hành |
|---|---|---|
| FP-2 commentText | v0.6.1 hoặc06/12/2026, mốc nào trước; còn giới hạn SHA/cấu hình/phạm vi cũ | Mốc tagv0.6.1 đã xảy ra29/11; ngoại lệ cũ không còn hiệu lực, finding vẫnOpen, chưa có gia hạn hoặc chấp nhận rủi ro mới cho bảnB0996a92. |
| OBS-1 numeric Host | Cùng mốc cũ, được theo dõi độc lập vớiFP-2 | Ngoại lệ cũ hết hiệu lực; finding vẫnOpen. Không tự gia hạn đến06/12 và không dùng ngoại lệBUG009 để gia hạn. |

Tagv0.6.1 trỏf71e3a364a81cd68dd90d824ce2df3d597075097, đã có từ29/11 theo lịch sử nhóm. Quyết định cũ cũng giới hạn final701c00c và hết hiệu lực khi đổiSHA/cấu hình/phạm vi. Vì vậy không dùng quyết định cũ làm chấp nhận mới cho bảnB0996a92, bất kể ngày06/12 chưa đến.

Quyết định ghi hồ sơ tạm thời: ghi rõ Open limitation / ngoại lệ cũ hết hiệu lực / chưa gia hạn trong07§8, Acceptance vàDefectLog. Không tự tạo AcceptedRisk, không đóngT6-15 hoặc ghi security hardening PASS. Báo cáo FinalReview phải trình bày hai giới hạn và phần chưa nghiệm thu; việc ghi nhận này không phải phê duyệt runtime hoặc security sign-off. Nếu cần tiếp tục chấp nhận rủi ro, phải có quyết định mới riêng theo từngfinding, actualSHA/config/phạm vi, người chịu trách nhiệm và hạn cụ thể; hiện chưa có quyết định đó.

Phạm vi đã được review: PR89 merged8025f2f, chỉ điều tra gateway độc lập bằng dữ liệu tổng hợp,15phút/24requests theoDebug_Plan.md. Chưa chạy debug, chưa xác định ruleFP2, chưa có exclusion/certificate được phê duyệt triển khai; cả19caseNOTRUN. Không cấp cửa sổ debug trên lab trong biên nhận này. GiữWAFOn/PL1/5/4, không thay rule/config/DB/TLS/runtime.

Khi có thay đổi cụ thể được review và Chính triển khai, Khánh retestFP2-R01…R06, OBS1-R01…R04 vàREG-R01…R03. REG-R03 (nginx-t/HTTPSsmoke/health) phải có evidence, có thể phối hợp Chính/Nhi cung cấp và Khánh kiểm tra độc lập. Ghi actualSHA/image/time và nguồnresponse; không coi mock201 hoặc401/validationerror là acceptance. Giữhai findingOpen đến khi evidence tương ứng được review.

Phân biệt: BUG-HD-009 có phạm vi chấp nhận riêng cho labB0996a92 ngày03→06/12 theo07§8; không thay thời hạnFP2/OBS1. Rawcorrelation/requestID vàR2 chờHoà không bị đóng bởi quyết định thời hạn. Không có lượt testVM hoặc thay đổi triển khai mới trong bản cập nhật này.

Nguồn: [review kế hoạchPR89](../T7-FP2-OBS1/REVIEW_KHIEM_20261203.md), [RetestMatrix](../T7-FP2-OBS1/Retest_Matrix.md), [DefectLog](Defect_Log.md), [quyết định lịch sử29/11](../T6-01/REVIEW_FINAL_20261129.md), 07§8/§9. Khánh xác nhận03/12 đã kiểmmain06v0.4/07v0.7 và hai dòngWAF10PASS; không tạo evidence kỹ thuật mới từ tin nhắn này.

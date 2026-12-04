# T7-01 Final Report và điều kiện nghiệm thu

**Cập nhật 04/12 sau review PR109:** BUG012 đã Closed trong phạm vi lab, không còn là blocker audit-test trong đúng phạm vi đó. Các ghi chú High/Open bên dưới là lịch sử; SEC02/04 PARTIAL, R-01 OPEN và điều kiện sign-off khác giữ nguyên. Xem [quyết định mới](REVIEW_BUG012_PR109_20261204.md).

Nguyễn Trọng Khiêm tổng hợp bản hiện hành ngày 04/12/2026. T7-01 **In progress**. Hồ sơ đã gộp phần SE của Trí, kiểm thử tập dượt của Khánh và phần Audit/Monitoring tuần 1–7 của Hoà. Chưa có xác nhận nghiệm thu toàn bộ hoặc chữ ký GVHD.

## Hồ sơ hiện hành

| Tài liệu | Phiên bản | Nội dung lần gộp |
|---|---|---|
| [04 Test Plan](../../docs/04_Test_Plan_Cases_Evidence.docx) | v2.15 Draft | Giữ toàn bộ Actual/evidence cũ, bổ sung WAF-10/IDOR PR86, một request audit/R2 PR91 và No-Go PR93; sửa tên ảnh EV-HD-21 |
| [06 User Guide](../../docs/06_User_Guide_Demo.docx) | v0.6 Draft | Giữ phần SE/ảnh của Trí, một dòng SEC-DEMO-01, procedure và §4.4 của Hoà; cập nhật nguồn sau restart |
| [07 Final Report](../../docs/07_Final_Report_Handover.docx) | v0.10 Draft | Giữ hai dòng WAF-10 PASS lab03/12, tổng kết Audit/Monitoring tuần1–7, đóng góp và Acceptance có giới hạn |
| [08 Contribution](../../docs/08_Project_Management_Contribution.docx) | v2.10 Draft | Giữ nguyên đóng góp Hoà, cập nhật nguồn các thành viên, sprint/risk và tiến độ hiện hành |
| [Tiến độ Excel](../../docs/P01_Phan_cong_7_tuan.xlsx) | Theo Sheet khi gộp | 88 task đối chiếu theo Task ID; giữ 175 công thức và cấu trúc/định dạng/validation/link gốc |

Các tài liệu vẫn Draft. Không yêu cầu tạo/gộp/nộp PPT; 09 và các deck lịch sử chỉ tham khảo. Không sửa code, cấu hình, tag, DB hay runtime trong lần gộp này.

## Kết quả đã có

- PR70/78: giữ kết quả SEC01/05/06 và XSS theo đúng build, chế độ WAF và assertion đã chạy. Reopen >168h là ca riêng; không cộng lặp.
- PR76: TLS PARTIAL, SEC03 PASS WITH LIMITATIONS và R07 data restore PASS có giới hạn; chưa đo RPO/RTO/full application DR. Trivy 270 HIGH/16 CRITICAL package findings (15 CVE CRITICAL khác nhau), chưa khắc phục. Gitleaks một canary được triage false positive thủ công; raw scan exit1, CI chưa xác minh.
- PR83/86: bản B source0996a92, WAF On/PL1/5/4; WAF-10 search403 có toast và đối chứng VPN200 PASS lab03/12. SEC-DEMO-01 tập dượt IDOR404, chủ sở hữu200; chưa phải buổi Final Review đã hoàn tất.
- PR87: gộp đủ 06 §3 và 07 §2/4/6 của Trí cùng nội dung Khánh. PR91/92 và PR93 bổ sung nguồn có giới hạn như dưới đây.

PR91: đối chiếu của Hoà/Chính xác nhận MATCH 1/1 cho request b9dd0a8b9fb3e3683b91e3f86268fd46, AUTHZ_DENIED / VIEW_TICKET / 404. R2 MEDIUM, DETECTED, event_count 3 được liên hệ theo rule và thời gian. Reviewer đã đối chiếu bản tóm tắt đã che với HTTP/ảnh PR86, chưa mở JSONL gốc. Chỉ xác nhận một request; không suy ra toàn bộ correlation hoặc ba request HTTP độc lập. Kết quả thuộc T7-02, tách riêng SEC-DEMO-02.

SEC-DEMO-02 tuần 7: NOT RUN / No-Go. PR93 đã được review và merge 843e403: checksum chọn lọc 12/12, Git blob phiên bản cuối 16/16 khớp. Hai snapshot runtime cách nhau 15 phút 30 giây ghi 5 container running, 4 healthy, Monitoring không có healthcheck; chưa đủ chứng minh ổn định liên tục sau health. Nguyên nhân restart chưa rõ; thiếu kết quả readiness nginx -t/HTTPS/API mới và baseline được duyệt. R1 mới, lockout, automatic recovery, persistence chưa được xác minh; cleanup NOT RUN. PR74 là evidence lịch sử tuần 6, không phải lượt chạy tuần 7.

## Tiến độ và phần còn chờ

Tiến độ theo Sheet được đối chiếu khi gộp: 74/88 task Done (84,1%), 10 In progress, 3 Review, 1 To do. Đây là tỷ lệ task theo phân công, không phải tỷ lệ kiểm thử PASS hoặc nghiệm thu bảo mật. Khiêm 12/16 Done, còn T6-01, T6-08, T6-15 và T7-01 In progress; Khánh 12/12 Done theo phạm vi bàn giao, vẫn phối hợp retest các finding còn mở. T7-03 của Hoà In progress.

| Phần đã hoàn thành của Khiêm | Điều kiện toàn task còn chờ | Trạng thái |
|---|---|---|
| T6-01: Before/After, review nguồn final và gộp 04/05 | Evidence/kiểm thử còn thiếu, audit-test BUG012, xác nhận nộp/nhận hồ sơ đúng phạm vi | In progress |
| T6-08: hồ sơ, mapping, chuyển tồn và nhật ký | Biên bản Review1/2, nguồn xác nhận phạm vi GVHD và bàn giao | In progress |
| T6-15: cấu hình/handoff/checklist WAF; WAF-10 PASS scoped03/12 | FP-2/OBS-1, privacy/R3/tài nguyên/rollback và các ca chưa chạy theo checklist | In progress |
| T6-16: VA Before v0.5-mvp35c573d đã xuất bản26/11 | Không đợi AFTER để công nhận lại task Before; giữ Ubuntu cá nhân và trễ2ngày | Done |
| T7-01: đã gộp SE/IA, 06/07/08 và Excel hiện hành | Review/nhận hồ sơ và quyết định nghiệm thu có phạm vi; SEC-DEMO-02 chưa có Go | In progress |

Khánh đã hoàn tất T6-02/T6-09/T7-02 theo phạm vi evidence bàn giao. Việc retest các finding còn mở là phần phối hợp tiếp theo, không chuyển các finding sang Fixed. Hoà đã hoàn thành tổng hợp và bàn giao evidence No-Go/fallback PR93; toàn T7-03 vẫn In progress.

## Giới hạn và quyết định hiện hành

Giữ SEC-TC-HD-02/04 PARTIAL, R-01 OPEN, BUG-HD-012 High/Open; TLS PARTIAL và Trivy chưa khắc phục. FP-2/OBS-1 Open: ngoại lệ cũ đã hết hiệu lực tại mốc v0.6.1, chưa được gia hạn. PR89 chỉ duyệt kế hoạch debug độc lập, chưa áp exclusion/chứng chỉ lên lab; retest matrix vẫn NOT RUN. BUG-HD-009 có quyết định riêng cho lab B SHA 0996a92 đến 23:59 ngày 06/12/2026 giờ Việt Nam, hết hiệu lực sớm nếu đổi SHA/CSP/phạm vi; không bao gồm FP-2/OBS-1.

Chỉ có quyết định review kế hoạch debug độc lập qua PR89. Mọi debug trên lab, exclusion hoặc thay hostname/certificate cần phương án cụ thể được review trước; không suy ra được phép triển khai từ lần gộp hồ sơ.

Trước Go SEC-DEMO-02, Chính/Hoà cần giải thích restart bằng log, kiểm actual SHA/image/cấu hình/volume/log và readiness, quan sát ổn định tối thiểu15phút sau health, lập run ID/baseline mới và phương án recovery/cleanup theo06§4.1/4.3. Evidence PR93 chưa đáp ứng đủ. Không dùng restart làm bằng chứng recovery/persistence hoặc tạo alert bằng replay rồi gọi đó là test mới.

## Nguồn

- [Sheet phân công](https://docs.google.com/spreadsheets/d/18NX_o1GiopEFlLNYtmjXm7pl4dlEY1cn7u21AKC8k7U/edit): số task và trạng thái do owner/nhóm ghi, được đối chiếu theo Task ID.
- [PR86](https://github.com/Tam3332/P01-IT-Helpdesk/pull/86), [PR87](https://github.com/Tam3332/P01-IT-Helpdesk/pull/87): WAF-10/IDOR và gộp SE/IA.
- [Kế hoạch FP-2/OBS-1](../T7-FP2-OBS1/): PR89/90, chưa có triển khai/retest mới.
- [Review PR91](../T7-02/REVIEW_KHIEM_PR91_20261203.md): xác nhận một request qua bản tóm tắt đã che, không phải JSONL gốc.
- [Review PR93](../T7-03/REVIEW_KHIEM_PR93_20261203.md): 12/12 checksum chọn lọc,16/16 Git blobs phiên bản cuối. Gói gốc48/48/manifest47/47 do Hoà kiểm offline; reviewer chưa mở độc lập ZIP/TAR gốc. Danh sách hash phụ6filelệch/1filethiếu được giữ là limitation.
- [Biên nhận gộp hiện hành](FINAL_COMMON_20261204.md).

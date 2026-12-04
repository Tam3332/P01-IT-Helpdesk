# Review và gộp Doc05 riêng của Nhi ngày 04/12/2026

Nguồn: nhánh nhi/docs05-baseline-b-20261204, commit d720524fd5ed81a29d5b23a7afe929b2a473889f; file docs/05_Deployment_Operations_Guide_Nhi_20261204.docx. SHA256 nguồn4c699573cd501127cf70b7e6e3a3797024887c906c167779ff18187504987f5c. Commit chỉ thêm bản riêng; reviewer gộp có phạm vi vào bản05 chung, không ghi đè toàn bộ từ bản xuất riêng.

Đã đối chiếu phần3/5/8: baselineB0996a92; health4/4/monitoring theoNhi; CSP tham chiếuPR102/104 giữ giới hạn; regex16/16, syntax4/4, script3/3,fixture6/6,evidence12/12,cleanup2container/1network đều là kết quả Nhi báo trong tài liệu. Execution22:54VN04/12 STOP ởbaseline nginx-t doRESOLVERS,0/70requests,behavioral regressionNOTRUN. Readinessrace mới là giả thuyết. Source ghi rõ gói execution còn trênVM,chưa tích hợpPR103. Vì vậy review DOCX không phải kiểm raw log/script/hash rev2 hoặc cấp quyền deploy/chấp nhận residualrisk. PR103Draft,FP2/OBS1OPEN,On/PL1/5/4.

Các điểm đã hòa giải:
- R07 ghi28/11 trong bảnNhi; assessment và independent_verification trongZIP có2026-11-28T18:47:07+00:00, tương ứng01:47:07 ngày29/11VN. Bản chung ghi cảUTC/VN, không coi hai ngày là hai lần chạy. R07scopedPASSv0.6-final,không chuyển sangPASSB; checksumraw3/3theolog/video,manifest6/6đãkiểmPR76,rawdump/archive không có trongZIPcôngkhai.
- Giữ và nêu rõ backupBdoChínhbáogiữriêng, chưa kiểm rawchecksum/restoreB. Hướng dẫn restore Word dùngimageID/digest nguồn thay tagpostgres:18-alpine; không thực hiện lệnh.
- Không lấy các ôTLS/R07bịtrống trongbảnriêng để xóakếtquả chung; điềnsummarycóscope. TriageGitleaksFP thủ công từPR76 đãđối chiếu,scanexit1/CI chưa xác minh vẫn giữ.
- Không mang lại các câuSSHchỉtừVirtualBoxhost,PR105chờreview,BUG012High/Open thành trạngtháihiệnhành. BảnchunggiữPR115/PR109/111/113 và các ghi nhận lịch sử cónhãn.
- Không sao chép hướng dẫn tựchuyểnDetectionOnly từbảnriêng để thay policy hiện tại. Mọi thay đổi gatewaylab phải review/cửa sổ riêng; lượtgộpkhôngđổiruntime.

Giữ nguyên nội dungChính§1/2/4,Hoà§6,Cường§7,metadata/footer/media/styles và các bảngngoàiscope. 05v0.9Draft trongngày,Excel/taskstates/sốca43/17/20/31 không đổi. SEC02/04PARTIAL,R01OPEN,retention30ngày/rotationNOTVERIFIED,SEC-DEMO02NOTRUN/No-Go và chưa securitysign-off.

## Cập nhật tiếp khi PR103 vừa có gói mới

Trong lúc review Doc05, PR103 được pushdf6560d04a7809533348db85afee08d09d228631. Các ghi nhận chưa có gói ở phần trên mô tả đúng phạm vi commit tài liệu d720524; trạng thái reviewer hiện hành được cập nhật theo gói PR103 này.

Reviewer kiểm manifestchung50/50,executionchia sẻ12/12,script3/3,fixture6/6,9inputhashes khớp. CandidateSHA256dc63c6855d6240365714a91e9c1223604ef20a7d085e14e82019166748cf2b6f,patch tái tạo khớp; regexđãsửamã5/epoch,kiểm9mẫu tĩnh,không nhận chạy lại bộoperator16ca. Log syntaxrev2 hỗ trợ4/4; startupfailureRESOLVERS và script/log xácnhậnSTOPtrướcHTTP,0/70,candidate/behaviorNOTRUN. Cleanup2container/1network/0remaining theo log;chưa VMinspection độclập,privateoriginal vàclaim7/7chưađối chiếu.

Review https://github.com/Tam3332/P01-IT-Helpdesk/pull/103#pullrequestreview-6193040688 giữ REQUEST_CHANGES: chờentrypoint/readiness ổn định,khắc phụcaliassharednetworkgiữbaselinecandidatecùnglúc,assertSerialvàtransactionbinding. Giữ35/70isolated;E07/URLmởscopeREVIEW;nodeploy/residualriskacceptance. Bản05vàDrive đãđổi các câu chờgói thành kếtquảreviewpublicpackagecógiớihạn,không thaykếtluậnFP2/OBS1OPEN.

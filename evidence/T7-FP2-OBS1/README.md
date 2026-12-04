# T7 - FP-2 / OBS-1 Remediation Plan

Date: 2026-12-04
Status: ISOLATED OWNER SUMMARY REVIEWED - REMEDIATION OPEN - POST-CHANGE ACCEPTANCE NOT RUN

## Ownership
- Nhi: rule analysis, controlled debug, exclusion/TLS proposal.
- Chinh: deployment and rollback.
- Khanh: reproduction and independent retest.
- Khiem: review and approval.
- Hoa: audit privacy and monitoring coordination.

## Baseline
- Historical runtime: 701c00c, 2026-11-29.
- Current lab checkout: 0996a92.
- Proposal base: 5b7ea9c.
- Review baseline: c445a89 (main after PR #87); this is not a new lab deployment.
- Running image source commit: not independently verified.
- WAF: On, PL1, inbound 5, outbound 4.
- Audit: RelevantOnly, Serial, JSON, AZ.

## Findings
- FP-2: OPEN - legitimate comment rejected.
- OBS-1: OPEN - numeric Host triggers rule 920350.
- FP-2 rule ID: 942230 targeting ARGS:json.commentText, reported by Nhi in the isolated 04/12 run; native transaction/fixture/config confirmation is pending.
- Exclusion: NOT IMPLEMENTED.
- Hostname/certificate change: NOT IMPLEMENTED.
- Retest: NOT RUN.

## Deadline
Historical deadline for each finding: v0.6.1 or 2026-12-06,
whichever comes first. Tag v0.6.1 already points to f71e3a3
(29/11/2026); the milestone has occurred. Do not present
06/12 as a newly granted future deadline or silently reset
the earlier milestone. Deadline disposition needs a separate
recorded decision by Khiem; no extension is granted here.

Track each finding independently.
BUG-009 exception does not extend either deadline.

## Approval boundary
This PR proposes a controlled investigation.
It does not authorize changes to the shared lab.
The reviewed scope is isolated synthetic investigation under
Debug_Plan.md only. Nhi reports an isolated debug run on 04/12;
the supplied CSV/JSON summary is internally consistent (12/12).
No fix or post-change acceptance is evidenced by that package.
See [04/12 evidence review](REVIEW_ISOLATED_20261204.md) for source limits.
Shared lab changes require Khiem approval and
coordination with Chinh, Khanh and Hoa.
An exact exclusion or hostname/certificate deployment needs
a separate reviewable diff and approval before deployment.

## References
- docs/ADR-05_WAF.md
- evidence/T6-02/retest_list.md
- evidence/T6-01/REVIEW_FINAL_20261129.md
- evidence/T6-15/exclusions.csv
- PR #70, PR #76, PR #77


## Snapshot rev2 và execution STOP đã review

Lượt 04/12 tại PR103, commit df6560d, được lưu nguyên byte trong [reviewed-rev2-stop-20261204](reviewed-rev2-stop-20261204/REVIEWED_20261205.md). Manifest 50/50, execution 12/12, script 3/3, fixture 6/6 khớp. Syntax 4/4 có log hỗ trợ; execution STOP 0/70, behavioral regression NOT RUN. PR103 vẫn Draft/REQUEST_CHANGES; FP-2/OBS-1 OPEN, chưa duyệt deploy hoặc chấp nhận residual risk; xem ghi chú review và lỗi harness trước rerun. Snapshot và candidate/script lưu trữ không phải bản được duyệt triển khai.

- [Script execution v6 đã chốt và kiểm giả lập (05/12)](execution-v6-20261205/README.md): v6 chưa chạy Docker thật, 0/70 request, regression NOT RUN; simulation không phải PASS execution. PR103 Draft, FP-2/OBS-1 Open; chưa duyệt deploy hoặc residual risk.

- [Isolated execution attempt2 đã review (05/12)](reviewed-rev2-attempt2-20261205/REVIEWED_20261205.md): nguồn PR103 `1e90508`, run `rev2-20261204T175323Z` (00:53 giờ VN 05/12); 70/70 request, 33 PASS / 2 REVIEW. U01/U02 và residual risk chưa được chấp nhận; correlation khớp 70/70 trong artifact sanitized, chưa re-analyze raw. Application acceptance 13/13 NOT RUN, PR103 Draft, FP-2/OBS-1 Open, chưa deploy. Các snapshot STOP/chưa chạy phía trên là lịch sử.

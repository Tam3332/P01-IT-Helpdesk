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

# T7 - FP-2 / OBS-1 Remediation Plan

Date: 2026-12-03
Status: DRAFT - REVIEW REQUIRED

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
- Running image source commit: not independently verified.
- WAF: On, PL1, inbound 5, outbound 4.
- Audit: RelevantOnly, Serial, JSON, AZ.

## Findings
- FP-2: OPEN - legitimate comment rejected.
- OBS-1: OPEN - numeric Host triggers rule 920350.
- FP-2 rule ID: NOT YET IDENTIFIED.
- Exclusion: NOT IMPLEMENTED.
- Hostname/certificate change: NOT IMPLEMENTED.
- Retest: NOT RUN.

## Deadline
FP-2: v0.6.1 or 2026-12-06, whichever comes first.
OBS-1: v0.6.1 or 2026-12-06, whichever comes first.

Track each finding independently.
BUG-009 exception does not extend either deadline.

## Approval boundary
This PR proposes a controlled investigation.
It does not authorize changes to the shared lab.
Prefer an isolated gateway with synthetic data.
Shared lab changes require Khiem approval and
coordination with Chinh, Khanh and Hoa.

## References
- docs/ADR-05_WAF.md
- evidence/T6-02/retest_list.md
- evidence/T6-01/REVIEW_FINAL_20261129.md
- evidence/T6-15/exclusions.csv
- PR #70, PR #76, PR #77

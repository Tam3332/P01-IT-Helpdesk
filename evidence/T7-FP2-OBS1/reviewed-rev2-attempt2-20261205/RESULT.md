# FP-2 Rev2 Execution Validation - Attempt 2

Date: 2026-12-04 UTC
Run ID: rev2-20261204T175323Z
Owner: Nhi
Harness: v6 supplied by Khanh
Environment: Isolated Kali VirtualBox VM
Execution authorized by Khiem.

Status: COMPLETED - 33 PASS / 2 REVIEW

## Execution results

- Baseline: 35/35 HTTP requests.
- Candidate: 35/35 HTTP requests.
- Total: 70/70 HTTP requests.
- PASS: 33.
- REVIEW: 2.
- FAIL: 0.
- INCONCLUSIVE: 0.
- Execution exit code: 0.

## Environment and integrity

- Candidate rev2 SHA256 unchanged.
- Harness checksum: PASS 3/3.
- Fixture checksum: PASS 6/6.
- Original execution checksum: PASS 23/23.
- Copied artifact checksum: PASS 20/20.
- Baseline readiness: 3 seconds.
- Candidate readiness: 2 seconds.
- Both nginx syntax checks: exit 0.
- Baseline local rules: 857.
- Candidate local rules: 858.
- WAF On, PL1, thresholds 5/4 preserved.

## Behavioral results

| Control | Result |
|---|---|
| D01/D02 legitimate comments | PASS 8/8 |
| Normal control | PASS 1/1 |
| D03-D06 regression | PASS 4/4 |
| SQLi and XSS controls | PASS 4/4 |
| Scope restrictions | PASS 9/9 |
| Query string control | PASS 1/1 |
| URL normalization | PASS 4/6, REVIEW 2/6 |
| OBS-1 controls | PASS 2/2 |

## Outstanding review cases

- U01-hd-pct2D: expected 403, observed 201.
- U02-num-pct: expected 403, observed 201.

Both cases require reviewer assessment of URI
normalization and application routing equivalence.

Do not reclassify these cases without review.

## Audit correlation

- X-Request-Id correlation: 70/70.
- Native WAF unique IDs: 70/70.
- CSV and sanitized audit cross-check: PASS.
- Correlation errors: 0.

This cross-check does not independently re-analyze
the raw audit records.

Sanitized audit targets are empty arrays.
Direct matched-target evidence is therefore limited.

## Cleanup

- Four execution containers removed.
- Two isolated networks removed.
- Remaining execution resources: zero.
- CLEANUP_RESULT=PASS.
- CHECKSUM_RESULT=PASS.

Final cleanup reported already-removed resources.
Final verification confirmed no remaining resources.

## Limitations

- HTTP 201/200 represents mock upstream acceptance.
- Real application acceptance remains NOT RUN.
- Isolated audit mode was On/ABHZ/JSON.
- Production audit privacy policy was not validated.
- Historical readiness race remains a hypothesis.
- TLS acceptance was not performed.
- Full deployment configuration was not validated.
- Raw audit and gateway logs remain private.

## Disposition

Candidate: NOT APPROVED - NOT IMPLEMENTED.
PR103: DRAFT.
FP-2: OPEN.
OBS-1: OPEN.
SEC-TC-HD-02/04: PARTIAL.
R-01: OPEN.

All 13 post-change acceptance cases remain NOT RUN.
No shared lab deployment or residual risk acceptance.

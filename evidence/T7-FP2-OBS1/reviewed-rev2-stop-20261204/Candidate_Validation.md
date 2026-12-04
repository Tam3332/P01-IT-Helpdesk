# FP-2 Candidate Validation

Status: NOT RUN - REVIEW REQUIRED

## Scope requirements

- Rule 942230 only.
- POST comments endpoint only.
- Exact JSON commentText target only.
- Anchored route with supported ticket identifiers.
- Preserve all unrelated inspection coverage.

## Integration requirements

- Use the pinned gateway image.
- Preserve the original override template content.
- Use a version-controlled read-only mount.
- Verify unique local rule ID.
- Verify syntax and actual execution order.
- Record candidate configuration diff and SHA256.

## Required negative controls

| Control | Expected | Status |
|---|---|---|
| D01/D02 legitimate comments | No FP-2 rejection | NOT RUN |
| D03-D06 legitimate comments | No regression | NOT RUN |
| Approved SQLi fixtures | Security assertions preserved | NOT RUN |
| Approved XSS fixtures | Security assertions preserved | NOT RUN |
| Other endpoint | Existing inspection preserved | NOT RUN |
| Other HTTP method | Existing inspection preserved | NOT RUN |
| Other request field | Existing inspection preserved | NOT RUN |
| Outside anchored route | Existing inspection preserved | NOT RUN |
| Numeric Host | Rule 920350 preserved | NOT RUN |
| Global blocking | Rule 949110 preserved | NOT RUN |
| WAF policy | On/PL1/5/4 | NOT RUN |
| Audit privacy | RelevantOnly/AZ | NOT RUN |

## Approval gates

Khiem must review the concrete candidate configuration
and residual security risk before deployment.

Chinh deploys only after approval.
Khanh independently retests the approved deployment.

FP-2 and OBS-1 remain OPEN.

## Syntax validation update - 2026-12-04

- Attempt 1: INCONCLUSIVE.
- Attempt 2: PASS (4/4 expected outcomes).
- Baseline: 856 local rules, nginx -t exit 0.
- Candidate: 857 local rules, nginx -t exit 0.
- Invalid directive: rejected during startup.
- Duplicate ID 10001: rejected during startup.
- Candidate SHA256 matches the proposed config.
- Evidence: syntax-validation/RESULT.md.
- Transaction-level behavior: NOT VERIFIED.
- All behavioral regression cases remain NOT RUN.

## Rev2 validation update - 2026-12-04

This update supersedes earlier pending validation status
for rev2 only. Previous syntax results belong to rev1.

- Offline regex validation: PASS 16/16.
- Isolated syntax validation: PASS 4/4.
- Evidence: syntax-validation/rev2/RESULT.md.
- Execution script v3: STOP at baseline nginx -t.
- Actual HTTP requests: 0/70.
- All behavioral controls above remain NOT RUN.
- Cleanup: PASS.
- Evidence: execution-validation/rev2-attempt1/RESULT.md.

No shared lab deployment authorized.

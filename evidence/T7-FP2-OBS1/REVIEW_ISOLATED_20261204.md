# Review evidence FP-2 isolated — 04/12/2026

Reviewer: Khiêm. Scope: evidence and investigation status only.
Review base: 22187af6cb9b1d6984c65a453f1588fa404bd368.
Source: Nhi's FP2-isolated-20261204.zip received 04/12/2026.

## Source integrity and privacy

- The two supplied ZIP attachments (including the copy named `(1)`) are byte-identical. ZIP SHA256: `615540328b2277982951936402c07bc1635d82c8b34d05beed4dba8b77ac8d1b`.
- ZIP CRC check passes. Four original files are archived under [isolated-20261204](isolated-20261204/), unchanged, including the supplied manifest. All three manifest entries match independently computed SHA256 values. This verifies file integrity, not execution provenance.
- Text pattern screening found no IPv4 address, email address, private-key header, JWT or Bearer credential. Manual content review found only synthetic case labels, request correlation IDs and rule/target summaries; no raw audit transaction is included. Screening is not proof that every possible secret format is absent.

## Independently checked within the supplied files

- CSV and JSON each contain 12 records and 12 unique request IDs. All 12 joins agree on case, host type, HTTP status and request ID.
- Four records report HTTP 403; eight report HTTP 201. D01 and D02 are blocked with both host types; D03–D06 report 201 with both host types.
- For blocked DNS cases the summary lists 942230 (`ARGS:json.commentText`), 949110 and score 5. Blocked numeric cases additionally list 920350 (`REQUEST_HEADERS:Host`) and score 8.
- All eight successful records have a null reported score. Do not convert null into zero or infer a measured score of three for successful numeric controls.

## Owner-reported interpretation and limits

Nhi reports that rule 942230 caused the legitimate D01/D02 comment false positives on an isolated mock gateway. The supplied records are consistent with that interpretation and show that changing Host alone did not avoid the reported block. Rule 949110 is the reported threshold enforcement; suppressing it would not be an appropriate target-specific remedy.

`audit-sanitized.json` is a flattened summary, not native ModSecurity transaction evidence. Its `audit_records: 1` values are owner-supplied counts. The independent 12/12 check above is CSV/JSON consistency, not a re-join of twelve original audit transactions. No literal synthetic payloads/fixture hashes, timestamps, method/URI, upstream response origin, effective configuration hash, image manifest or native transaction details are included. Thus this review does not independently reproduce the false positive or verify the isolated gateway's equivalence to the lab. Mock 201 is not application acceptance.

Access log was not collected. Nhi reports restoration to RelevantOnly/AZ, removal of debug containers/network, retained debug volumes, and a healthy unchanged main gateway with nginx -t PASS/HTTPS 200. These operational statements are not accompanied by command output in this ZIP and are not independently verified here. Retained volumes are not described as deleted; private evidence retention/cleanup remains with the environment owner.

## Decision and next review boundary

- Accept this package as a traceable owner investigation summary. FP-2: **root cause reported as 942230 — OPEN**. OBS-1: **OPEN**.
- No exclusion/configuration is supplied or approved. No lab deployment or post-change regression was performed by this review. All 13 post-change acceptance cases remain NOT RUN.
- Next proposal: establish the literal target from selected sanitized native transaction excerpts and the exact synthetic fixtures; provide the pinned image/effective-config manifest and a reviewable diff restricted to POST `/api/v1/tickets/{ticketId}/comments`, literal target `ARGS:json.commentText`, rule 942230 only. Validate anchored route/method matching and actual include/execution order on that image. This describes a candidate scope, not deployment authorization.
- Keep WAF On / PL1 / inbound 5 / outbound 4. Preserve global rule 942230, rule 920350, threshold enforcement 949110 and unrelated targets. OBS-1 needs its own hostname/SAN/trust proposal; DNS is not a substitute for fixing FP-2.
- Before/after controls must include legitimate comments, SQLi/XSS fixtures, another endpoint, another method, another field, and paths outside the intended ticket route. A formerly blocked malicious fixture becoming accepted requires security review. Khánh independently runs the retest matrix after an approved change is deployed by Chính.
- Request selected native excerpts with sensitive values redacted while retaining timestamp, transaction/request ID, matched rule/target and score; keep full raw logs and private keys outside Git. The missing source material can be supplied privately to the reviewer or as carefully sanitized evidence, without publishing raw logs.
- The historical FP-2/OBS-1 exception expired at the v0.6.1 milestone on 29/11. This receipt grants no extension and does not borrow the separate BUG-HD-009 exception.
- SEC-TC-HD-02/04 remain PARTIAL, R-01 OPEN, BUG-HD-012 High/Open with audit-test NOT RUN. No security sign-off or task Done transition follows from this package.

## Updated outputs

Investigation README, debug-plan status, exclusion/TLS proposal, retest matrix, T6-01 report and T6-16 Defect Log now distinguish this owner-reported isolated run from pending lab remediation/acceptance. No code, runtime configuration, Word workbook, Sheet or VM was changed in this review.

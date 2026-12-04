# Exclusion and TLS Proposal

Status: DRAFT - NOT APPROVED - NOT IMPLEMENTED

## FP-2
Root cause rule ID: Nhi reports 942230 from the 04/12 isolated run.
The CSV/JSON summary is consistent; native transaction excerpts, exact
synthetic fixtures and effective image/config manifest remain pending.
See [review receipt](REVIEW_ISOLATED_20261204.md).

Candidate scope:
- Method: POST.
- Route: /api/v1/tickets/{ticketId}/comments.
- Field: commentText.
- Exact ModSecurity target reported: ARGS:json.commentText; confirm the literal
  target and JSON processor on the pinned image before writing the exclusion.

D01/D02 report DNS score 5 and numeric score 8; DNS alone did not resolve
the reported FP-2. These are owner-summary results, not deployed-fix
acceptance. Preserve global 942230, 920350 and 949110 protections.

No active exclusion is included in this proposal.
Any subsequent change must be supported by rule evidence,
reviewed by Khiem and managed in the repository.
The exclusion file must be mounted read-only.
Confirm its actual include path and execution order.

Do not disable an entire rule globally.
Do not lower paranoia level or relax anomaly thresholds.
Do not suppress unrelated fields or routes.
Do not bypass the anomaly blocking/evaluation rule (for example
949110) instead of fixing the proven false-positive target.
Before approval, provide the literal rule/target, anchored
method/path scope, include order, config diff/hash and negative
controls outside the route, method and commentText field.

Update evidence/T6-15/exclusions.csv only when a concrete
reviewable exclusion and supporting evidence exist.

## OBS-1
Preserve rule 920350.
Use an approved DNS hostname instead of numeric IP Host.
Issue a certificate with the matching DNS SAN.
Verify DNS resolution from the authorized test client.
Verify certificate trust and hostname without curl -k.
Keep private keys outside the repository.

Certificate issuance, permissions, deployment and rollback
must be reviewed before changing the shared lab.
Confirm the gateway process UID/GID and readability of the
private key through the intended WAF_TLS_DIR mount; do not
make the key world-readable. Keep the previous certificate
and configuration available for rollback until hostname/trust,
nginx -t, health and independent client tests are confirmed.

## Deployment
Chinh deploys only after Khiem approval.
CSP BUG-009 may share a deployment window if approved,
but acceptance and deadlines remain independent.

A changed SHA requires a new deployment manifest and
independent retest. Do not reuse old approval as new
runtime acceptance.

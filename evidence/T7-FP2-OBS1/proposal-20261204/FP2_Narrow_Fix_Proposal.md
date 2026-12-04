# FP-2 Narrow Remediation Proposal

Date: 2026-12-04
Owner: Nhi
Reviewer: Khiem
Deployment owner: Chinh
Independent retest: Khanh

Status: DRAFT - NOT APPROVED - NOT IMPLEMENTED

## 1. Root cause evidence

The isolated mock investigation used OWASP CRS 4.30.0.

Six synthetic fixtures were verified against their
retained SHA256 manifest.

All 12 selected request IDs correlate uniquely with
native ModSecurity transactions.

All 12 HTTP statuses agree with the original CSV.

D01 and D02:
- DNS Host: HTTP 403, reported score 5.
- Numeric Host: HTTP 403, reported score 8.
- Rule 942230 matches ARGS:json.commentText.
- Rule 949110 enforces inbound blocking.
- Numeric Host additionally matches rule 920350.

D03-D06 report mock HTTP 201 for both Host types.
Successful transaction scores remain null.

## 2. Proposed scope

Rule: 942230 only.
Method: POST only.
Route: /api/v1/tickets/{ticketId}/comments only.
Target: ARGS:json.commentText only.

Use a transaction-scoped target exclusion rather than
global rule removal.

The route condition must be anchored and restricted
to the application's supported ticket identifier forms.

Confirm JSON processing, URI normalization, rule ID
uniqueness and actual include/execution order.

The candidate configuration must remain inactive
until reviewed and approved.

## 3. Security constraints

Preserve:
- WAF On.
- Blocking and detection PL1.
- Inbound threshold 5.
- Outbound threshold 4.
- Rule 942230 outside the proposed scope.
- Rule 920350.
- Rule 949110.
- All unrelated rules and request targets.

The proposed exception reduces inspection coverage
for one rule and one field within the selected route.
This residual risk requires explicit reviewer approval.

## 4. Validation requirements

Use the existing approved Retest_Matrix.md.

Compare legitimate and malicious fixtures before
and after the candidate change.

Negative controls must include:
- Another endpoint.
- A non-POST method.
- Another request field.
- Paths outside the anchored comments route.

Previously blocked malicious requests becoming
accepted require explicit security review.

Mock HTTP 201 is not application acceptance.

## 5. OBS-1

Track OBS-1 independently.
Preserve rule 920350.

Use an approved DNS hostname with matching
certificate SAN and trusted certificate chain.

Verify resolution and TLS without curl -k.

No hostname or TLS change is authorized by this
FP-2 proposal.

## 6. Evidence limitations

Historical effective_config.txt is empty.
Historical access log is empty.

Image metadata was collected after the isolated run.
Retained file hashes do not establish the complete
historical effective configuration.

Actual include order and candidate execution
remain to be validated.

## 7. Approval and deployment

Khiem reviews the candidate configuration and evidence.
Chinh deploys only after explicit approval.
Khanh independently retests the approved deployment.

FP-2 and OBS-1 remain OPEN.
All post-change acceptance cases remain NOT RUN.

The previous exception expired at v0.6.1.
No new deadline or risk acceptance is granted.

No exclusion has been applied to the shared lab.

## 8. Candidate integration design

The pinned image provides the template:

/etc/nginx/templates/modsecurity.d/modsecurity-override.conf.template

Startup script 20 renders the template.
Startup script 90 copies the rendered configuration.
The current setup.conf includes the override before CRS rules.

The default override template contains only a comment.
Its SHA256 matches the current gateway override.

A proposed integration would use a version-controlled
read-only template mount while preserving existing
configuration and global security policy.

Reviewer must verify:
- Exact method, route and field scope.
- Unique local rule ID.
- JSON processing and URI normalization.
- Candidate syntax and effective execution order.
- SQL injection and XSS regression results.
- Negative controls outside the approved scope.
- Rollback procedure.

No active Compose or gateway configuration is modified
by this evidence-only proposal.

Candidate implementation and execution require review.

## 9. Rev2 and execution update - 2026-12-04

Rev2 extends the supported HD ticket suffix and bounds
the numeric identifier length.

Isolated syntax validation confirmed candidate loading
and override inclusion before CRS rules.

Transaction-level execution remains unverified.

Execution script v3 stopped at baseline nginx -t
with unresolved resolver RESOLVERS.

Actual HTTP execution: 0/70.
Behavioral regression: NOT RUN.
Cleanup: PASS.

See syntax-validation/rev2/RESULT.md and
execution-validation/rev2-attempt1/RESULT.md.

FP-2 and OBS-1 remain OPEN.
No shared lab deployment or risk acceptance.

## 10. Rev2 execution attempt 2 - 2026-12-04

Harness v6 completed isolated execution on a
separate Kali VirtualBox VM with Khiem's authorization.

The candidate rev2 configuration was not modified.

- Baseline: 35 HTTP requests.
- Candidate: 35 HTTP requests.
- Total: 70/70.
- Behavioral results: 33 PASS, 2 REVIEW.
- Native WAF ID uniqueness: 70/70.
- CSV and sanitized audit correlation: PASS.
- Cleanup and checksum verification: PASS.

The tested legitimate FP-2 cases passed through
the WAF to the mock upstream.

The tested SQLi and XSS controls remained blocked.
Rule 920350 remained active in OBS-1 controls.
WAF On, PL1 and thresholds 5/4 were preserved.

URI normalization cases U01 and U02 require
review before candidate approval.

Sanitized audit targets are empty arrays.
Direct matched-target evidence remains limited.

See execution-validation/rev2-attempt2/RESULT.md.

These results establish isolated behavioral evidence,
not real application acceptance or security sign-off.

All 13 post-change acceptance cases remain NOT RUN.
PR103 remains Draft.
FP-2 and OBS-1 remain OPEN.

No shared lab deployment or residual risk acceptance.

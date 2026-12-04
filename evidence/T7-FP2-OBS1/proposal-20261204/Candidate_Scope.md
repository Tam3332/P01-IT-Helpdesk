# FP-2 Candidate Scope

Status: PROPOSED - NOT APPROVED - NOT IMPLEMENTED

## Confirmed baseline

- CRS 4.30.0.
- Default override template checksum verified.
- Baseline override included before CRS rules.
- TicketCommentController supports numeric ticket IDs
  and HD-YYYY-XXXX ticket numbers.
- No existing custom rule was found in the searched
  repository paths.
- Local rule ID 10001 is provisional.
  Full uniqueness verification remains required.

## Required candidate constraints

- Restrict remediation to the POST comments endpoint.
- Restrict the affected target to ARGS:json.commentText.
- Do not globally disable rule 942230.
- Preserve rules 920350 and 949110.
- Preserve WAF On, PL1 and thresholds 5/4.
- Reject any unintended expansion of inspection exceptions.

## Approval gates

- Reviewer-approved concrete configuration diff.
- Verify rule ID uniqueness and effective configuration.
- Validate syntax in an isolated environment.
- Compare approved security regression fixtures.
- Review residual SQL injection inspection risk.
- Require independent post-deployment retest.

No runtime configuration has been changed.
FP-2 and OBS-1 remain OPEN.

## Rev2 scope update - 2026-12-04

- Numeric ticket ID: 1-19 digits.
- HD ticket suffix: 4-13 digits.
- Covers normal sequence and current epoch fallback forms.
- Regex length does not enforce the Java Long value range.
- Offline regex validation: PASS 16/16.
- Method, rule ID and JSON target remain unchanged.
- URI normalization and behavioral scope remain unverified.

## Rev2 behavioral scope update - 2026-12-04

Isolated execution attempt 2 completed using
harness v6 with the unchanged rev2 candidate.

- Scope restriction controls: PASS 9/9.
- SQLi/XSS controls: PASS 4/4.
- OBS-1 controls: PASS 2/2.
- URL normalization: PASS 4/6, REVIEW 2/6.

U01-hd-pct2D and U02-num-pct received mock
HTTP 201 instead of expected HTTP 403.

URI normalization behavior requires explicit
review of application routing equivalence.

No scope expansion is approved by these results.

The Java Long value-range limitation remains.
Full deployment rule ID uniqueness remains
subject to effective configuration verification.

Candidate remains NOT APPROVED - NOT IMPLEMENTED.
No shared lab runtime configuration changed.
FP-2 and OBS-1 remain OPEN.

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

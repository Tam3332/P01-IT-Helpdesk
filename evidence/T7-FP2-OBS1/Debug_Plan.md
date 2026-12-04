# Controlled FP-2 Debug Plan

Status: REVIEWED ISOLATED PLAN; 04/12 OWNER RUN SUMMARY RECEIVED; FIX/ACCEPTANCE NOT RUN

Update 04/12: Nhi reports 12 isolated requests. The supplied summary was
checked for file integrity and CSV/JSON agreement, not independently
reproduced or verified against native transactions/configuration.
See [review receipt](REVIEW_ISOLATED_20261204.md). The requirements below
remain the reference for investigation provenance and any further debug.

## Historical evidence
Date: 2026-11-29
Build: 701c00c
WAF: On / PL1 / 5/4

Rejected comment:
- Time: 14:24:06 +0700
- HTTP 403
- Request ID: 03ffffec8567c238996fb76f389f8aac
- Source: evidence/T6-02/final_20261129/waf-on-flows.txt

Plain comment control:
- Time: 14:27:45 +0700
- HTTP 201
- Request ID: f9a2981be5be1acee65ba6318ae9c1dc
- Source: evidence/T6-02/final_20261129/waf-on-raw.txt

Historical audit AZ did not retain rule details.
Khanh confirmed the old DetectionOnly script heading
does not describe the actual runtime mode.

## Isolated reproduction
- Use the pinned gateway image:
  owasp/modsecurity-crs@sha256:c95914e1855c41791e6745c2a63864a218f99e04948b64d8b31cb7b29b1ba5b3
- Use a separate project, network and audit volume.
- Bind test ports to loopback only.
- Use synthetic requests and an isolated mock upstream.
- Do not connect to shared lab networks or databases.
- Do not copy production tokens, credentials or TLS keys.
- Compare the effective gateway configuration with lab.
- Preserve On, PL1 and thresholds 5/4.
- Enable AHZ only in the isolated debug instance.
- Preserve the historical Host and request characteristics
  where known; record any reproduction differences.
- Confirm the full API URI before testing.

Use POST /api/v1/tickets/{ticketId}/comments and JSON field
commentText (NotBlank, maximum 2000 characters). Confirm the
effective request-body processor and Content-Type, not only
the URI. Recover the original legitimate fixture from the
runner when available; otherwise use a sanitized synthetic
equivalent and record that exact reproduction is still pending.
Keep a payload/fixture hash in the run manifest.

Run the same comment fixtures with a numeric Host and with
a DNS Host, holding other request characteristics constant.
Record rule 920350 separately from comment-field rules and
total anomaly score; a 403 alone does not identify the cause.
Use a newly generated isolated certificate/key if TLS is needed.
Do not copy the lab private key or connect to the lab backend.

Bound one isolated debug session to 15 minutes and at most
24 requests: six fixtures, two Host variants, at most two
attempts per fixture/Host pair. Stop on unexpected routing,
sensitive data, or shared-lab connectivity. This is not a
load test and does not grant a shared-lab debug window.

### Successful-request logging
Changing audit parts to AHZ does not itself guarantee an
audit entry for the plain-text 201 control under RelevantOnly.
In the isolated synthetic instance only, temporarily use
SecAuditEngine On if needed to retain each control transaction;
record the effective value, collect the bounded session, then
restore RelevantOnly/AZ and record restoration before shutdown.
No change to SecRuleEngine On, PL1 or thresholds is allowed.
Do not infer zero rule matches or score zero from a missing
audit transaction. Record unavailable values as unknown.
The shared-lab fallback below permits only the separately
approved AZ-to-AHZ change, not an audit-engine policy change.

A mock upstream result is not application acceptance.

## Evidence collection
For each test record:
- Timestamp and test case ID.
- Gateway image digest and configuration hash.
- HTTP status and X-Request-Id.
- Matched rule IDs and verified anomaly scores.
- Upstream status and response classification.
- Differences from the historical environment.
- Effective audit engine/parts, Host variant, JSON processor,
  payload hash and whether a complete transaction was captured.

Keep raw debug logs private.
Publish only reviewed, sanitized evidence.
Do not publish Authorization, Cookie, raw matched data,
private keys or credentials.

## Shared lab fallback
Only if isolated reproduction is insufficient:
- Obtain Khiem approval.
- Coordinate with Chinh, Khanh and Hoa.
- Avoid SEC-DEMO-02 and the official demo window.
- Snapshot the effective runtime configuration.
- Change only audit parts from AZ to AHZ.
- Recreate only the gateway if required.
- Collect evidence during a bounded test window.
- Restore AZ and verify the gateway immediately.
- The shared-lab request must first specify exact SHA/image,
  config hashes, participants, start/end time, request budget,
  stop conditions, restoration steps and private-log handling.
  This plan's review does not approve that fallback window.

## Rollback verification
- Audit parts AZ.
- WAF On, PL1, thresholds 5/4.
- Original approved image and configuration.
- nginx -t and HTTPS smoke test.
- Container health and audit continuity.
- No database or application volume changes.

Never use docker compose down -v.

Reference: [ModSecurity v3 configuration directives](https://modsecurity.org/docs/3-reference-manual/3-2-configuration-directives/)
(SecAuditEngine and SecAuditLogParts). Verify actual output
against the pinned image; a generic manual is not runtime evidence.

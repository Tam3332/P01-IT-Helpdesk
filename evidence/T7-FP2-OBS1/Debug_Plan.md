# Controlled FP-2 Debug Plan

Status: PROPOSED - NOT RUN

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

A mock upstream result is not application acceptance.

## Evidence collection
For each test record:
- Timestamp and test case ID.
- Gateway image digest and configuration hash.
- HTTP status and X-Request-Id.
- Matched rule IDs and verified anomaly scores.
- Upstream status and response classification.
- Differences from the historical environment.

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

## Rollback verification
- Audit parts AZ.
- WAF On, PL1, thresholds 5/4.
- Original approved image and configuration.
- nginx -t and HTTPS smoke test.
- Container health and audit continuity.
- No database or application volume changes.

Never use docker compose down -v.

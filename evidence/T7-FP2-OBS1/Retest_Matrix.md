# FP-2 / OBS-1 Retest Matrix

All 13 post-change acceptance cases: NOT RUN.

Isolated debug update 04/12 (Nhi report): D01/D02 return 403 with both
numeric and DNS Host; D03–D06 return 201 with both Host types. Twelve
CSV/JSON summary joins agree. Exact payloads, native transaction excerpts
and runtime/config provenance are not supplied; no independent reproduction
or application acceptance is claimed. All eight successful scores are null,
not measured zero. See [review receipt](REVIEW_ISOLATED_20261204.md).

Debug uses only the isolated mock upstream. Application
acceptance requires an authorized Employee, an owned open
ticket, valid JSON and the approved deployment manifest.
A mock 201, authentication failure, or backend validation
error is not proof of successful application/WAF acceptance.

## FP-2 reproduction

| ID | Input | Historical expectation |
|---|---|---|
| FP2-D01 | Original legitimate comment | Reproduce historical 403 |
| FP2-D02 | Comparison expression fragment | Observe rule matches |
| FP2-D03 | Return expression fragment | Observe rule matches |
| FP2-D04 | JSON-like text fragment | Observe rule matches |
| FP2-D05 | Percentage and Vietnamese text | Observe rule matches |
| FP2-D06 | Plain text control | No WAF false positive |

Record timestamp, status, request ID, matched rules,
anomaly score and upstream status for each case.

## Post-change acceptance

| ID | Check | Expected |
|---|---|---|
| FP2-R01 | Original legitimate comment | HTTP 201 |
| FP2-R02 | Plain comment | HTTP 201 |
| FP2-R03 | Legitimate special characters | Accepted and displayed safely |
| FP2-R04 | XSS regression | No script execution; record WAF and application results separately |
| FP2-R05 | SQLi regression | No unauthorized data or state change |
| FP2-R06 | Other routes and fields | Existing protection preserved |
| OBS1-R01 | Hostname resolution | Correct lab address |
| OBS1-R02 | TLS hostname and trust | Verified without curl -k |
| OBS1-R03 | Valid hostname request | No numeric Host finding |
| OBS1-R04 | Numeric Host control | Rule 920350 matches and contributes its recorded score; 403 is not required if total is below threshold 5 |
| REG-R01 | WAF policy | On / PL1 / 5/4 |
| REG-R02 | Audit privacy | AZ restored; no sensitive evidence published |
| REG-R03 | Gateway health | nginx -t and HTTPS smoke PASS |

Khanh performs independent acceptance on the approved
deployment. Record the exact deployed SHA and image IDs.

For FP2-R04/R05, replay the approved pre-change malicious
fixtures and compare rule matches, scores and response origin
before/after. A previously blocked malicious request becoming
accepted needs explicit security review; do not mark PASS just
because the UI did not execute it or the database was unchanged.
For FP2-R06, include a different endpoint, a non-POST method,
an unrelated field, and a path outside the anchored ticket route.
For OBS1-R04, validate TLS using the certificate's DNS hostname
and vary only the HTTP Host for the authorized control; do not
use curl -k to conceal a hostname/trust failure. Never assume
that a numeric Host match by itself must produce a 403.

FP-2 and OBS-1 remain OPEN until their respective
acceptance evidence is reviewed.

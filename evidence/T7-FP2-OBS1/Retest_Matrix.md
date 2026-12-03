# FP-2 / OBS-1 Retest Matrix

All cases: NOT RUN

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
| OBS1-R04 | Numeric Host control | Rule 920350 remains active |
| REG-R01 | WAF policy | On / PL1 / 5/4 |
| REG-R02 | Audit privacy | AZ restored; no sensitive evidence published |
| REG-R03 | Gateway health | nginx -t and HTTPS smoke PASS |

Khanh performs independent acceptance on the approved
deployment. Record the exact deployed SHA and image IDs.

FP-2 and OBS-1 remain OPEN until their respective
acceptance evidence is reviewed.

# T6-11 - Trivy Before/After Comparison

## Scan results

| Component | v0.5 Before H/C | v0.5 Hardened H/C | v0.6-rc1 H/C | v0.6-final H/C |
|---|---:|---:|---:|---:|
| Gateway | 67/3 | 0/0 | 67/3 | 133/1 |
| Backend | 38/11 | 0/2 | 38/11 | 38/11 |
| Frontend | 67/3 | 0/0 | 67/3 | 67/3 |
| PostgreSQL | 45/1 | 0/0 | 32/1 | 32/1 |
| Total HIGH | 217 | 0 | 204 | 270 |
| Total CRITICAL | 18 | 2 | 18 | 16 |
| Total findings | 235 | 2 | 222 | 286 |

## Evidence sources

- Historical archive: P01-security-evidence.zip
- Historical scan dates: 2026-11-22 to 2026-11-23 UTC
- Historical archive directory:
  evidence/T5-security/EV-HD-28/trivy/
- Before: p01-gateway_latest.txt,
  p01-backend_latest.txt, p01-frontend_latest.txt,
  postgres_18-alpine.txt
- Hardened: gateway-final.json, backend-final.json,
  frontend-final.json, postgres-verify.json
- PostgreSQL gosu-fixed scan also returned 0 HIGH/CRITICAL.
- rc1: EV-HD-28_after_v06_rc1_public.zip
- Final: EV-HD-28_after_v06_final.zip
- Final commit: 701c00c9d5b6103fb014b17dc4441c92ccf4e454

## Assessment

- Historical hardening reduced findings from 235 to 2.
- Final increased by 66 HIGH and decreased by 2 CRITICAL
  compared with rc1.
- Final contains 286 HIGH/CRITICAL findings.
- Zero-critical acceptance criterion is not met.
- The net increase from rc1 to final is in the gateway.

## Limitations

- Historical evidence is a candidate T6-11 baseline,
  pending team confirmation.
- Scan dates, image identities and vulnerability databases
  may differ between stages.
- Finding counts do not establish exploitability.
- Findings are counted per scan target, not unique CVEs.
- Original historical archive requires privacy review
  before publication.

## Status

Comparison completed.
Vulnerability remediation and final acceptance remain open.

## PR #76 review clarification - 2026-11-30

The reviewer recounted the supplied rc1/final JSON: final 270 HIGH and 16 CRITICAL package findings, rc1 204 HIGH and 18 CRITICAL. Four final image IDs agree with the recorded runtime manifest. The final critical set contains 15 distinct CVE IDs; 15 package findings list upstream fixed versions, one does not. A scanner row marked `fixed` describes fix availability in the reused DB; it does not mean the running image is fixed. The database was deliberately held constant and is past its scheduled update. Historical v0.5 source is still a hash-referenced candidate baseline, not independently verified here. No remediation or fresh scan was performed during this review.

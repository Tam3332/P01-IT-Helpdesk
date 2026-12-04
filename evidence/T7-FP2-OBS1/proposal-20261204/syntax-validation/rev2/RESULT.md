# FP-2 Candidate Rev2 - Syntax Validation

Date: 2026-12-04
Run: 20261204T141150Z

Candidate SHA256:
dc63c6855d6240365714a91e9c1223604ef20a7d085e14e82019166748cf2b6f

Patch SHA256:
008922a7a1aa0da087e6889180db35d613aa72c22812d2737d63773f57511d37

## Results

- Offline regex checks: PASS 16/16 (operator observed).
- Baseline: nginx -t exit 0, 856 local rules.
- Candidate rev2: nginx -t exit 0, 857 local rules.
- Invalid directive: rejected by startup parser.
- Duplicate rule ID 10001: rejected by startup parser.
- Syntax and rule loading: PASS 4/4.
- Original input checksum verification: 5/5.
- Original output checksum verification: 10/10.
- Rendered candidate and include order confirmed.
- PL1 and thresholds 5/4 confirmed in startup logs.

## Limitations

Negative control docker exec failures occurred after
container startup had failed. Parser startup logs
establish the actual rejection reasons.

Isolated default image configuration only.
Transaction-level rule execution: NOT VERIFIED.
Security regression: NOT RUN.
URL normalization behavior: NOT VERIFIED.
Application acceptance: NOT RUN.
Residual risk review: PENDING.
Deployment approval: PENDING.
Shared lab deployment: NOT PERFORMED.

PR103 remains Draft.
FP-2 and OBS-1 remain OPEN.
Preserve WAF On, PL1 and thresholds 5/4.

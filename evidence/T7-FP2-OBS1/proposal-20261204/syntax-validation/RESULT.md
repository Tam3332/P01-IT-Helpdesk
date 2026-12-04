# FP-2 Candidate Syntax Validation

Date: 2026-12-04
Attempt 1 UTC: 11:32:14
Attempt 2 UTC: 11:41:36

## Results

| Case | Exit | Local rules | Result |
|---|---:|---:|---|
| Baseline | 0 | 856 | PASS |
| Candidate | 0 | 857 | PASS |
| Invalid directive | 1 | N/A | PASS - rejected |
| Duplicate ID 10001 | 1 | N/A | PASS - rejected |

Attempt 1: INCONCLUSIVE because the original negative
control was accepted by the parser.

Attempt 2: PASS.
Both corrected negative controls were rejected.
Parser errors were confirmed in container startup logs.

Candidate SHA256:
0b55be1c6e043be5dc07c95d69ef441d4b54acc95ad3b4894173c90217950d94

Original attempt 2 output checksums: 10/10 OK.

## Scope and limitations

- Pinned image used.
- Isolated containers with network disabled.
- No shared lab ports or volumes used.
- Candidate render and include order confirmed in attempt 1.
- Candidate rule count increased from 856 to 857.
- Duplicate rule ID rejection confirmed.
- Syntax and rule loading validation: PASS.
- Transaction-level rule behavior: NOT VERIFIED.
- Security regression: NOT RUN.
- Candidate approval: PENDING.
- Shared lab deployment: NOT PERFORMED.
- FP-2 and OBS-1 remain OPEN.

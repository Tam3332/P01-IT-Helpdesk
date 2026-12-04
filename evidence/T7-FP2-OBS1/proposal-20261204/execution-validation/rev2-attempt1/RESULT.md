# FP-2 Rev2 Execution - Attempt 1 (Script v3)

Date: 2026-12-04
Operator: Nhi
Reviewer: Khiem
Run: 20261204T155437Z

## Result

- Status: STOP - BASELINE STARTUP FAILURE.
- Approved matrix: 35 cases, 70 HTTP requests.
- Actual HTTP execution: 0/70.
- Candidate execution: NOT RUN.
- Behavioral regression: NOT RUN.
- Process exit code: 1.

## Observed failure

Baseline nginx -t failed because resolver RESOLVERS
was unresolved in /etc/nginx/nginx.conf:22.

Gateway logs ended during 95-configure-rules.sh.
Entrypoint completion was not recorded.

A readiness race is suspected but not confirmed.

## Evidence integrity

- Original private evidence checksum: PASS 12/12.
- Script package checksum: PASS 3/3.
- Shared log copies: byte-identical 7/7.
- Executed script matches the retained v3 script.
- Synthetic fixture checksum: PASS 6/6.

The shared package has a separate checksum manifest.

## Cleanup

- Two isolated containers removed.
- One isolated network removed.
- Remaining fp2exec containers/networks: 0.
- Cleanup: PASS.
- Shared lab core containers: healthy 4/4.
- Monitoring remained running.

## Required script corrections before rerun

- Wait for entrypoint completion and nginx readiness.
- Record readiness attempts and timeout diagnostics.
- Prevent baseline/candidate network alias collisions.
- Verify baseline removal or use separate networks.
- Verify effective audit mode including Serial.
- Preserve approved matrix and candidate hash.
- Strengthen native transaction correlation checks.

## Decision

This STOP is not a candidate behavioral failure.
No deployment or residual risk acceptance is granted.
FP-2 and OBS-1 remain OPEN.
The previous exception expired at v0.6.1.

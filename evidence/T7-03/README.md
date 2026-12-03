# T7-03 — SEC-DEMO-02 evidence review (03/12/2026)

**Review draft — NO-GO; Week 7 live demo NOT RUN.** This is a selected evidence package for reviewer Khiêm, not an acceptance decision. Repository baseline `dc92fda` (PR92); lab checkout `0996a9247062f3677b5410cfa08fa921efc52c25`. The lab handover is retained separately.

## Evidence index

- `T7-03_HANDOVER_REVIEW_20261203.md`: existing review draft (already saved locally; not duplicated here).
- `selected/docker/`: verbatim runtime snapshots and health status from the redacted handover.
- `selected/report/audit-alert-baseline.txt`: final log metadata collected after interruption, not an approved live-demo baseline.
- `selected/runtime/REBOOT_AND_READINESS.md`: restart and readiness limitations.
- `selected/audit/LOGIN_PREPARATION_SUMMARY.md`: minimized preparation events, not main test.
- `selected/alerts/ALERT_SUMMARY.md`: historical monitoring aggregate.
- `selected/waf/WAF_SUMMARY.md`: supporting WAF aggregate only.
- `selected/INTEGRITY_REVIEW.md`: source archive integrity findings.
- `SELECTED_EVIDENCE_PROVENANCE.csv`: source paths, original and derivative hashes.
- `SHA256SUMS_SELECTED.txt`: hashes of all files delivered here except this checksum list itself.

## Decision and limitations

| Go condition | Review finding |
|---|---|
| Restart cause explained, no recurrence | Not met: cause unresolved |
| Runtime stability and functional checks | Partial: two snapshots 15m30s apart; functional checks not established |
| Source, images, WAF, volumes and logs | Partial: metadata captured, full verification not established |
| Fresh approved baseline/run ID and recovery plan | Not established for a new live run |

Keep T7-03 In progress, SEC-TC-HD-02/04 PARTIAL, R-01 OPEN and BUG-HD-012 High/Open. Main test NOT RUN; no new R1, lockout or automatic recovery claim; cleanup NOT RUN.

## Historical fallback and cross-team references

- [PR74 — Week 6 fallback](https://github.com/Tam3332/P01-IT-Helpdesk/pull/74); [Week 6 evidence README pinned to the local base](https://github.com/Tam3332/P01-IT-Helpdesk/blob/dc92fda4b3d6bfa2702c16d46573feb94a0f67a1/evidence/T6-10/final/README.md). The historical README records v0.6-final, source `701c00c9d5b6103fb014b17dc4441c92ccf4e454`, scoped R1/R2 detection and 15/15 supplied IDs matched to 16 audit records. These results were not reproduced in Week 7. Exact expiry/persistence and other open limitations remain.
- [PR82 — Week 7 procedure](https://github.com/Tam3332/P01-IT-Helpdesk/pull/82).
- [PR91](https://github.com/Tam3332/P01-IT-Helpdesk/pull/91) and [PR92](https://github.com/Tam3332/P01-IT-Helpdesk/pull/92) — separate T7-02 audit/R2 handoff. Do not extend the one-request correlation result to the whole scenario or T7-03.

## Handling

Keep original handover in controlled storage outside Git. No screenshots of chat are used as technical evidence. Reviewer-derived summaries are not raw records. No runtime actions, test reruns or shared repository edits were made for this review. Await owner review before acceptance or publication.

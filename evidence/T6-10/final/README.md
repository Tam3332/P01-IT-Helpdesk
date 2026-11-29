# T6-03 / T6-10 — Final Audit and Monitoring Evidence

- Project: P01 — IT Helpdesk + Security Monitoring
- Owner: Huỳnh Minh Hòa (IA)
- Verification dates: 28–29 November 2026
- Release under test: `v0.6-final` (`701c00c9d5b6103fb014b17dc4441c92ccf4e454`)
- Scope: EV-HD-22, EV-HD-24; IA-HD04, IA-HD05; NFR-05; SEC-TC-HD-02/04.
- Status: scoped verification completed; overall security test cases PARTIAL; R-01 OPEN pending review.

This package supplements the earlier [T6-10 evidence](../README.md) and [PR #55](https://github.com/Tam3332/P01-IT-Helpdesk/pull/55). Historical evidence remains separate from final-build results. Times are UTC unless explicitly marked UTC+7. The evidence is from an authorized group lab, not production.

## 1. Runtime and storage verification

| Check | Observed result | Assessment |
|---|---|---|
| Source checkout | Tag `v0.6-final`, SHA above; working tree clean when checked | PASS for checkout identity |
| Runtime | Eight containers observed running on 29 Nov; backend and monitoring running | PASS at observation time |
| Backend audit | `audit_logs` mounted read/write at `/app/logs`; `audit_events.jsonl` readable | PASS |
| Monitoring input | Same audit volume mounted read-only at `/audit` | PASS |
| Monitoring output | Separate writable `monitoring_alerts` volume at `/alerts`; `alerts.jsonl` | PASS |
| Monitoring source | `/monitoring` mounted read-only; Python follower process observed | PASS |
| Container hardening | Read-only root filesystem; monitoring process runs as UID 0 | Non-root NOT MET |
| Image identity | Runtime image IDs recorded in evidence 04; checkout SHA recorded in evidence 05 | Backend image-to-source manifest not independently verified |

Backend and monitoring started on 28 Nov at approximately 13:12:30 UTC. On 29 Nov both reported a new start at approximately 06:02:46 UTC and RestartCount=0 at the time of inspection. This counter does not establish uninterrupted uptime or the cause of the new startup. Volume mounts and file readability were rechecked. Pre-retest baseline (29 Nov, 06:14:56 UTC): 1,807 audit records and 6 alerts. Post-retest observation (08:28:25 UTC): 1,865 audit records and 8 alerts. The total increase includes unrelated activity; only the scoped records below are attributed to the retest.

The team's [deployment notes](https://github.com/Tam3332/P01-IT-Helpdesk/blob/main/DEPLOY_NOTES.md), [PR #69](https://github.com/Tam3332/P01-IT-Helpdesk/pull/69), [PR #71](https://github.com/Tam3332/P01-IT-Helpdesk/pull/71) and [PR #73](https://github.com/Tam3332/P01-IT-Helpdesk/pull/73) document WAF DetectionOnly at deployment on 28 Nov, WAF On from approximately 01:00 UTC+7 on 29 Nov, gateway digest and backup/restore results. WAF mode and backup/restore are team-reported evidence, not independent runtime verification by this owner. Chính reported reseeding tickets on 29 Nov without changing the audit volume; the later read-only extraction confirmed the selected records remained readable, not a full volume-integrity comparison.

## 2. Business audit verification (SEC-TC-HD-04)

Final-build selection: 28 Nov, from 13:12:30.452251 UTC inclusive to 15:52:58 UTC exclusive.

| Event | Records | Observed result |
|---|---:|---|
| SLA_BREACHED | 3 | SUCCESS, `is_sla_breached: false -> true`; background event, HTTP status null; three distinct targets in the checked sample |
| COMMENT_ADDED | 2 | HTTP 201, SUCCESS; comment ID and internal flag present in checked source |
| FILE_UPLOAD_REJECTED | 2 | HTTP 422, FAILURE; reason present; one confirmed CLOSED-ticket rejection, other reason not specifically verified |
| REOPEN_APPROVED | 1 | HTTP 200, SUCCESS; REOPEN_PENDING -> REOPENED |
| FILE_UPLOADED | 1 | HTTP 201, SUCCESS; attachment ID, positive file size and MIME type present in checked source |
| **Total** | **9** | Selected final-build business audit records |

All nine selected records had the 11 required keys in the schema check and a correlation ID; no parse errors or sensitive-pattern matches were reported in that check. Key presence does not imply all values are non-null or that confidentiality is exhaustively proven.

Earlier v0.6-rc1 evidence in PR #55 contains eight records: TICKET_ASSIGNED (1), TICKET_STATUS_CHANGED (2), TICKET_CLOSED (1), REOPEN_REQUESTED (1), REOPEN_REJECTED (1), ROLE_CHANGED (2). Together with the nine final-build records, this covers 11 distinct business event types across two builds (17 selected records), not 11 types independently retested on final. Earlier v0.5 evidence is historical only.

### PR #70 business request correlation

Source: [Khánh's DetectionOnly request log, pinned PR head](https://github.com/Tam3332/P01-IT-Helpdesk/blob/978e1c72590bc03991074e7433572f74ea3bd9de/evidence/T6-02/final_20261128/waf-detection-requests.txt). The four request IDs were matched against the VM audit log on 29 Nov; 4/4 matched, four audit records, zero skipped.

| UTC timestamp (28 Nov) | Event | HTTP / outcome | Redacted sample alias |
|---|---|---|---|
| 15:52:45.034 | REOPEN_APPROVED | 200 / SUCCESS | REQ-006 |
| 15:52:51.620 | FILE_UPLOAD_REJECTED | 422 / FAILURE | REQ-007 |
| 15:52:56.972 | FILE_UPLOADED | 201 / SUCCESS | REQ-008 |
| 15:52:57.410 | COMMENT_ADDED | 201 / SUCCESS | REQ-009 |

The rejection reason was present and mentioned CLOSED, consistent with Khánh's request log. This is correct business-state rejection, not proof of unsafe-file validation, HTTP 400, or WAF blocking. A second 422 rejection (REQ-005) remains unclassified beyond the recorded reason being present. The HTTP and audit outcomes are distinct from the verification verdict: a recorded FAILURE can be an expected test result.

## 3. Live monitoring (SEC-TC-HD-02/04)

Historical observation on 29 Nov before the controlled retest: six alerts were present, including three R2 alerts from 28 Nov after the final startup. The historical audit window on 28 Nov, 15:30–15:36 UTC, contained 76 records, including 37 AUTHZ_DENIED. These are contextual observations, not individually correlated test results.

Controlled retest: 29 Nov, 07:20:34–07:22:01 UTC (14:20–14:22 UTC+7), WAF On according to group deployment records. Source: [Khánh's controlled retest log](https://github.com/Tam3332/P01-IT-Helpdesk/blob/978e1c72590bc03991074e7433572f74ea3bd9de/evidence/T6-02/final_20261129/r1r2-controlled.txt) in [PR #70](https://github.com/Tam3332/P01-IT-Helpdesk/pull/70).

| Rule | Observed detection | Result |
|---|---|---|
| R1_BRUTE_FORCE_LOGIN | 1 HIGH alert; event_count=5, window_seconds=300; 07:21:53 UTC; ACCOUNT_LOCKED and HTTP 429 observed in corresponding audit | PASS detection |
| R2_UNAUTHORIZED_TICKET_ACCESS | 1 MEDIUM alert; event_count=3, window_seconds=300; 07:21:04 UTC; 3 AUTHZ_DENIED / HTTP 404 records | PASS detection |

The scoped audit window contains 11 records: LOGIN_SUCCESS (1), AUTHZ_DENIED (3), LOGIN_FAILED (6), ACCOUNT_LOCKED (1). Eight supplied request IDs match nine audit records; a single request ID is shared by LOGIN_FAILED and ACCOUNT_LOCKED. The remaining two records were selected by the time window, not individually linked by this request-ID check. No parse errors were reported. Both alerts are included in the separate sanitized sample. Monitoring detects and records alerts; backend enforces login restrictions. Gateway 429 alone does not establish backend lockout.

The results do not establish exact automatic lockout expiry on final, persistent state across restart, formal R2 threshold approval, or R3 operation.

## 4. Account recovery (SEC-TC-HD-02)

The dedicated test account was reactivated by Chính, then reset and successfully logged into by Khánh. All three supplied request IDs matched exactly one audit record each (3/3); all three HTTP statuses were 200 and outcomes SUCCESS.

| Audit timestamp, 29 Nov (UTC) | Event | Actor role | Result / sample alias |
|---|---|---|---|
| 11:49:33.568 | ACTIVATE_USER | ADMIN | Active false -> true; REQ-020 |
| 13:02:45.205 | ADMIN_RESET_PASSWORD | ADMIN | Successful reset; REQ-021 |
| 13:02:55.080 | LOGIN_SUCCESS | EMPLOYEE | Successful login; REQ-022 |

The target matched in all three records; the login actor matched the test account. Admin actions were performed by an admin, not by the target account. Khánh's status screenshot at 20:07:08 UTC+7 reports `isActive=true` and `mustChangePassword=true`. Forced password change was not completed. The login recovery result is PASS in this scope; it is not proof of automatic 15-minute unlock, forced password change completion or unrestricted post-login access. The original screenshot filename `Account_Unlock` is retained for consistency; its actual evidence is ACTIVATE_USER, not a direct observation of clearing the temporary lockout timer.

### Correlation summary

| Scope | Matched request IDs | Matched audit records |
|---|---:|---:|
| R1/R2 controlled retest | 8/8 | 9 |
| Account activation/reset/login | 3/3 | 3 |
| PR #70 business requests | 4/4 | 4 |
| **Total** | **15/15** | **16** |

## 5. Security Logs samples

### Runtime sample provenance and traceability

- Source: Selected and redacted records extracted from actual group VM runtime logs, not synthetic test data.
- Release: v0.6-final.
- Source SHA: 701c00c9d5b6103fb014b17dc4441c92ccf4e454.
- Verification dates: 28–29 November 2026.
- Business audit selection: 28 November, 13:12:30.452251–15:52:58 UTC.
- Controlled R1/R2 retest: 29 November, 07:20:34–07:22:01 UTC.
- Account reactivation: 29 November, 11:49:33 UTC.
- Account reset and login recovery: 29 November, 13:02:45–13:02:55 UTC.
- Publication directory: samples/, separate from ignored runtime logs/.

| Verification scope | Security test case | Evidence |
|---|---|---|
| Login audit, R1 and account recovery | SEC-TC-HD-02 | EV-HD-22 |
| Business audit, schema and R2 | SEC-TC-HD-04 | EV-HD-24 |
| Runtime storage and monitoring | SEC-TC-HD-02/04 | EV-HD-22/24 |

Correlation aliases REQ-001 through REQ-022 consistently preserve shared request relationships within the redacted audit sample. Original request IDs are retained separately in authorized source evidence for group review.

Alerts do not contain request IDs. Audit-to-alert correlation therefore uses timestamps, event types, detector rules and the documented test scope rather than a direct request-ID join.

These selected samples support scoped verification only. SEC-TC-HD-02 and SEC-TC-HD-04 remain PARTIAL, and R-01 remains OPEN pending IA Lead review.

- [audit_events_redacted.jsonl](samples/audit_events_redacted.jsonl): 23 JSONL records (9 business, 11 controlled R1/R2, 1 activation, 2 reset/login), 22 distinct local correlation aliases, 7,359 bytes at local validation.
- [alerts_redacted.jsonl](samples/alerts_redacted.jsonl): 2 JSONL records (one R1 and one R2), 327 bytes at local validation.

Both files passed line-by-line JSON parsing on Windows and the expected counts. They are selected, sanitized derivatives of actual VM records, not complete or byte-identical raw logs. Actor and target identifiers and source IP are masked; request IDs use local REQ aliases, preserving shared-ID relationships within this sample only. State and reason fields are restricted or masked. Alerts retain selected non-identifying fields only. The sample is not an independent reconstruction of actor identity or full alert-to-request linkage. Original logs remain in the lab under group access controls.

| Evidence scope | SEC-TC | Sample references |
|---|---|---|
| Business audit and schema | HD-04 | REQ-001–009; evidence 09–12, 22 |
| Live R1 and login audit | HD-02 | Controlled-window login records; R1 alert; evidence 18–19 |
| Live R2 and authorization audit | HD-04 | AUTHZ_DENIED records; R2 alert; evidence 18–19 |
| Account reactivation and recovery | HD-02 | REQ-020–022; evidence 20–21A |

## 6. Evidence index

Inventory verified on Windows: 27 PNG images, 2 JSONL files, 1 README (30 files total). Evidence 18 intentionally consists of two screenshots; both retained.

| ID | Evidence | Purpose |
|---|---|---|
| 01 | [EV-HD-22_24_FINAL_01_Runtime_Status_20261128.png](runtime/EV-HD-22_24_FINAL_01_Runtime_Status_20261128.png) | Container status |
| 02 | [EV-HD-22_24_FINAL_02_Volume_Mounts_20261128.png](runtime/EV-HD-22_24_FINAL_02_Volume_Mounts_20261128.png) | Volume permissions and separation |
| 03 | [EV-HD-22_24_FINAL_03_Log_Files_20261128.png](runtime/EV-HD-22_24_FINAL_03_Log_Files_20261128.png) | Log existence and file metadata |
| 04 | [EV-HD-22_24_FINAL_04_Runtime_UID_ImageID_20261128.png](runtime/EV-HD-22_24_FINAL_04_Runtime_UID_ImageID_20261128.png) | Runtime UID and image IDs |
| 05 | [EV-HD-22_24_FINAL_05_Git_SHA_Tag_20261128.png](runtime/EV-HD-22_24_FINAL_05_Git_SHA_Tag_20261128.png) | Checkout source and tag |
| 06 | [EV-HD-22_24_FINAL_06_Audit_Readable_Baseline_20261128.png](runtime/EV-HD-22_24_FINAL_06_Audit_Readable_Baseline_20261128.png) | Audit readability |
| 07 | [EV-HD-22_24_FINAL_07_Monitoring_Process_20261128.png](runtime/EV-HD-22_24_FINAL_07_Monitoring_Process_20261128.png) | Monitoring follower process |
| 08 | [EV-HD-22_24_FINAL_08_Audit_Alert_Statistics_20261128.png](runtime/EV-HD-22_24_FINAL_08_Audit_Alert_Statistics_20261128.png) | Runtime audit/alert statistics |
| 09 | [EV-HD-24_FINAL_09_Audit_Event_Coverage_20261128.png](audit/EV-HD-24_FINAL_09_Audit_Event_Coverage_20261128.png) | Business event coverage |
| 10 | [EV-HD-24_FINAL_10_Audit_Schema_20261128.png](audit/EV-HD-24_FINAL_10_Audit_Schema_20261128.png) | Schema key validation |
| 11 | [EV-HD-24_FINAL_11_Audit_Transition_Validation_20261128.png](audit/EV-HD-24_FINAL_11_Audit_Transition_Validation_20261128.png) | Business transitions |
| 12 | [EV-HD-24_FINAL_12_Audit_Validation_20261128.png](audit/EV-HD-24_FINAL_12_Audit_Validation_20261128.png) | Selected audit validation |
| 13 | [EV-HD-22_24_FINAL_13_Pre_Retest_Runtime_20261129.png](runtime/EV-HD-22_24_FINAL_13_Pre_Retest_Runtime_20261129.png) | Pre-retest runtime |
| 14 | [EV-HD-22_24_FINAL_14_Existing_Alerts_20261129.png](monitoring/EV-HD-22_24_FINAL_14_Existing_Alerts_20261129.png) | Historical alerts |
| 15 | [EV-HD-22_24_FINAL_15_Volume_Recheck_20261129.png](runtime/EV-HD-22_24_FINAL_15_Volume_Recheck_20261129.png) | Volume recheck |
| 16 | [EV-HD-24_FINAL_16_R2_Historical_Audit_20261129.png](monitoring/EV-HD-24_FINAL_16_R2_Historical_Audit_20261129.png) | Historical R2 audit context |
| 17 | [EV-HD-22_24_FINAL_17_Pre_Retest_Baseline_20261129.png](monitoring/EV-HD-22_24_FINAL_17_Pre_Retest_Baseline_20261129.png) | Pre-retest log counts |
| 18 | [EV-HD-22_24_FINAL_18_Post_Retest_Audit_Alert_20261129.png](monitoring/EV-HD-22_24_FINAL_18_Post_Retest_Audit_Alert_20261129.png) | Post-retest audit and alerts (two screenshots) |
| 18 | [EV-HD-22_24_FINAL_18_Post_Retest_Audit_Alert_20261129(1).png](monitoring/EV-HD-22_24_FINAL_18_Post_Retest_Audit_Alert_20261129%281%29.png) | Post-retest audit and alerts (two screenshots) |
| 19 | [EV-HD-22_24_FINAL_19_Request_ID_Correlation_20261129.png](monitoring/EV-HD-22_24_FINAL_19_Request_ID_Correlation_20261129.png) | R1/R2 request correlation |
| 20 | [EV-HD-22_FINAL_20_Account_Unlock_20261129.png](monitoring/EV-HD-22_FINAL_20_Account_Unlock_20261129.png) | ACTIVATE_USER audit verification |
| 20A | [EV-HD-22_FINAL_20A_Activation_Response_20261129.png](monitoring/EV-HD-22_FINAL_20A_Activation_Response_20261129.png) | Activation response |
| 20B | [EV-HD-22_FINAL_20B_Activation_HTTP_20261129.png](monitoring/EV-HD-22_FINAL_20B_Activation_HTTP_20261129.png) | Activation HTTP status |
| 20C | [EV-HD-22_FINAL_20C_Activation_Headers_20261129.png](monitoring/EV-HD-22_FINAL_20C_Activation_Headers_20261129.png) | Activation request/correlation headers |
| 21 | [EV-HD-22_FINAL_21_Account_Recovery_20261129.png](monitoring/EV-HD-22_FINAL_21_Account_Recovery_20261129.png) | Recovery audit correlation |
| 21A | [EV-HD-22_FINAL_21A_Recovery_Account_Status_20261129.png](monitoring/EV-HD-22_FINAL_21A_Recovery_Account_Status_20261129.png) | Account active / password-change flag |
| 22 | [EV-HD-24_FINAL_22_PR70_Business_Correlation_20261129.png](audit/EV-HD-24_FINAL_22_PR70_Business_Correlation_20261129.png) | PR #70 business correlation and rejection reason check |

## 7. Limitations and residual risk

- Non-root: NOT MET; monitoring UID 0 observed. Read-only audit mount is not equivalent to non-root or tamper-proof logging.
- Retention 30 days and daily rotation: design targets; implementation/effectiveness not verified in the checked scope. The follower handling file rotation does not establish scheduled rotation or retention enforcement.
- Detector and backend lockout state are memory-based; persistence across restarts not demonstrated.
- R2 threshold matches the observed behavior and reviewed source; formal group approval of IA-HD05 / threshold remains pending. R3 / WAF_BLOCKED detector verification is not established.
- Team deployment records confirm WAF On; PR #70 and PR #73 document FP-2 and OBS-1. WAF audit parts AZ do not establish absence of false positives. WAF upload retest is Khánh's evidence; no claim that the observed 422 was a WAF rejection. PR #70 was merged at 50eeeba; PR #68 subsequently integrated the updated final documentation at b9c9cb4.
- Backend image-to-source manifest remains unverified; runtime image ID and checkout SHA are separately evidenced. The later REOPEN_REJECTED display-label fix in PR #72 is not part of the tested final tag.
- Exact automatic lockout expiration, forced password change completion and full final JWT expiry/logout coverage remain unverified within this package. Earlier results are not substituted for final-build evidence. Full unauthorized log-access and no-secret assurances are not established by these selected samples alone.
- Image inventory is verified; full-resolution confidentiality review of all 27 images has not been independently established. Before publication, the owner must confirm no credentials, tokens, private addresses or unnecessary identifying data are visible. JSON parsing and selected-field redaction do not prove all screenshots are safe.
- R-01 remains OPEN pending IA Lead review, formal approval and handling of outstanding controls. See [review decisions](https://github.com/Tam3332/P01-IT-Helpdesk/blob/main/evidence/T6-01/REVIEW_DECISIONS_20261128.md).

## 8. Test status and handover

| Test / control | Status | Basis |
|---|---|---|
| SEC-TC-HD-02 | PARTIAL | Live R1 detection, lockout evidence and scoped login recovery PASS; remaining conditions above |
| SEC-TC-HD-04 | PARTIAL | Live R2, nine final business records, four business correlations and sample/schema checks PASS; remaining controls above |
| IA-HD04 / IA-HD05 | Partially verified | Evidence supports the checked scope; formal acceptance remains a group decision |
| R-01 | OPEN | Monitoring live gap addressed for R1/R2; operational gaps and sign-off remain |
| T6-03 / T6-10 | Evidence prepared for review | Documentation, publication and tracker status require owner/group review |

Synchronize only the owner's assigned sections in SecRS (02), SDD §7 (03), Test Plan §3/§6 (04), Deployment Guide §6 (05), and contribution/risk log (08). Coordinate document baselines with the group because PR #70 also updates 02/04. Do not overwrite newer versions or mark overall tests PASS / R-01 Closed based on scoped evidence.

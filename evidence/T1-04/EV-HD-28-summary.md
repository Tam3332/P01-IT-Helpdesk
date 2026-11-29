# EV-HD-28 — IA-HD07 Security Hardening Evidence

## 1. Environment
- Platform: Ubuntu VirtualBox VM
- Container platform: Docker
- Web server: Nginx
- Security requirement: IA-HD07

## 2. Security Validation

| Test Case | Validation | Result |
|---|---|---|
| SEC-TC-HD-08.1 | HTTPS and TLS configuration | Partially Verified |
| SEC-TC-HD-08.2 | HTTP Security Headers | Partially Verified |
| SEC-TC-HD-08.3 | Configuration secrets review | Finding - Remediation Required |
| SEC-TC-HD-08.4 | Container hardening and network ports | Partially Verified |
| SEC-TC-HD-08.5 | Nginx log inspection | Partially Verified |

## 3. Evidence Files
- ia-hd07-hardening-retest.txt
- ia-hd07-secrets-logs-ports-review.txt
- ia-hd07-network-review.txt
- ia-hd07-docker-network.txt

## 4. Findings
- Fixed password and JWT secret fallback values in Compose.
- UFW inactive.
- SSH listens on all IPv4/IPv6 interfaces.
- Dedicated Docker bridge network created but not yet used.
- Application/backend security validation pending.

## 5. Conclusion
IA-HD07 is partially verified in the laboratory.
Full acceptance requires remediation and integrated application testing.

---

## Retest update - 2026-11-29

This section supersedes the historical verification status
above for the local VM retest scope.

### Environment

- Version: v0.6-final
- Commit: 701c00c9d5b6103fb014b17dc4441c92ccf4e454
- Environment: Ubuntu VM
- HTTPS gateway port: 8443
- WAF: On
- Audit log parts: AZ

### Security hardening results

| Area | Expected | Actual | Status |
|---|---|---|---|
| TLS protocols | TLS 1.2 and 1.3 only | TLS 1.0/1.1 and SSLv2/v3 disabled | PASS |
| TLS cipher suites | Strong cipher suites only | CBC and static RSA suites remain enabled | PARTIAL PASS |
| Security headers | Required headers on frontend and API | Headers present; duplicate nosniff remains | PARTIAL PASS |
| Container privileges | All services non-root | 3/5 services strictly non-root; all non-privileged | FAIL |
| Network isolation | Only gateway published for application stack | Backend and database ports not published | PASS - LOCAL |
| Swagger and Actuator | No unauthenticated exposure | Direct paths 404; tested API-prefixed paths 401 | PASS - UNAUTHENTICATED |
| UFW | Active with restricted inbound access | Active; default deny incoming; HTTPS allowed | PASS - LOCAL |
| Secret permissions | Restricted access | TLS directory 700, key 400; .env remains 664 | PARTIAL PASS |
| Gitleaks | Zero findings | One generic-api-key finding; exit code 1 | FAIL |
| Trivy | No unresolved critical findings | 270 HIGH and 16 CRITICAL findings | FAIL |
| WAF runtime | Blocking mode enabled | On; nginx configuration test successful | PASS |
| Valid file upload | Files within application limit accepted | Controlled 3 and 9.5 MiB uploads accepted; UI accepted 10 MiB | PASS - TESTED CASES |

### Trivy comparison

| Stage | HIGH | CRITICAL | Total |
|---|---:|---:|---:|
| Historical v0.5 Before | 217 | 18 | 235 |
| Historical v0.5 Hardened | 0 | 2 | 2 |
| v0.6-rc1 | 204 | 18 | 222 |
| v0.6-final | 270 | 16 | 286 |

Final compared with rc1:

- HIGH: increased by 66.
- CRITICAL: decreased by 2.
- Total findings: increased by 64.
- Net increase is in the gateway image.
- Historical T6-11 baseline requires team confirmation.
- Different image identities and scan database dates
  limit direct causal comparison.

Detailed comparison:
../T6-11/Trivy_Before_After_Comparison.md

### WAF verification

- Runtime restored to On after controlled diagnostic testing.
- Audit configuration restored to AZ.
- Valid uploads initially encountered HTTP 403.
- Diagnostic evidence identified CRS rules 920350,
  920450 and 949110 in the tested blocked requests.
- Controlled requests without the Expect header succeeded.
- No permanent WAF rule exclusion was introduced.
- UI uploads of 3, 9.5 and 10 MiB succeeded.
- UI rejection of 10.5 and 12 MiB does not independently
  establish backend enforcement.
- Historical DetectionOnly audit correlation: 21/21.
- AZ audit records do not establish absence of rule matches.

### Backup and restore - R07

- Backup artifact checksums: 3/3 matched.
- Restored table count: 12.
- Users: 8 before and after.
- Tickets: 22 before and after.
- Attachments: 7 before and after.
- Upload archive integrity: PASS.
- Audit archive integrity: PASS.
- Isolated restore environment cleaned up.
- Live application remained healthy.

Status: PASS within the tested data recovery scope.

Full application recovery, measured RPO/RTO and
cross-component point-in-time consistency were not verified.

### Remaining limitations

- Remote Kali verification remains pending.
- Docker published-port firewall enforcement requires
  external verification.
- Authenticated Swagger/Actuator access was not tested.
- TLS cipher hardening remains incomplete.
- Strict non-root execution remains incomplete.
- .env permissions require remediation.
- Gitleaks finding classification and remediation remain open.
- Gitleaks CI has not been verified for the evidence PR.
- Trivy vulnerability database freshness is limited.
- Critical vulnerability remediation remains open.
- Full WAF regression and final acceptance remain pending.

### Evidence

- ../EV-HD-28_after_v06_rc1_public.zip
- ../EV-HD-28_after_v06_final.zip
- ../EV-WAF-Upload-v06-final.zip
- ../EV-Backup-Restore-v06-final-R07.zip
- ../T6-11/Trivy_Before_After_Comparison.md

### Updated conclusion

PARTIAL PASS - Local VM security hardening verification.

Retest execution completed for the documented cases.
Outstanding security findings and final acceptance remain open.

## Remote security retest supplement - v0.6-final (2026-11-29)

- Commit tested: 701c00c9d5b6103fb014b17dc4441c92ccf4e454
- Client: Kali Linux via private Tailscale network.
- Evidence: evidence/EV-Remote-v06-final.zip

| Control | Remote observation | Status |
|---|---|---|
| HTTPS connectivity | HTTP 200 on port 8443 | PASS |
| Remote port exposure | 22/8443 open; 80/443/5432/8080/9090 closed | PARTIAL PASS |
| TLS protocol hardening | TLS 1.2/1.3 enabled; legacy protocols disabled | PASS |
| TLS cipher hardening | CBC and static RSA suites accepted | PARTIAL PASS |
| Certificate trust | Lab certificate, curl -k used | NOT VERIFIED |
| Security headers | Duplicate API nosniff header | PARTIAL PASS |
| Swagger/Actuator | HTTP 404/401 on tested unauthenticated paths | PASS |
| Expired JWT | HTTP 401 | PASS |
| Attachment authorization | Cross-ticket and other Employee access denied | PASS |
| Backend audit | 13 extracted events, including 7 upload rejections and AUTHZ_DENIED | PASS |
| Post-test runtime | Four core containers healthy, nginx test successful | PASS |
| WAF configuration | On, PL1, thresholds 5/4, audit AZ | PASS |

Remote assessment: **PARTIAL PASS**.

Remaining limitations:
- SSH port 22 is reachable from the remote client.
- Public Internet exposure and SSH access policy were not verified.
- TLS cipher hardening and duplicate headers remain unresolved.
- HTTP 413 rejection was observed but its origin was not confirmed.
- Remote tests do not resolve existing vulnerability scan findings.
- Gitleaks CI, DB least privilege, retention/rotation and RPO/RTO
  remain outside the verified scope of this supplement.

Evidence package:
- 31 evidence files, README.md and SHA256SUMS.
- Internal checksum verification: 32/32 OK.
- ZIP integrity and transfer checksum: PASS.
- Network identifiers and personal filesystem paths were redacted.

ZIP SHA256:
27481b32e1cadad185585971878009835f1747687b29d8177022c16fd3043362

This supplement preserves the previous local hardening assessment.

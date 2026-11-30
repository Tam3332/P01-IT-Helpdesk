# EV-HD-23 — IA-HD03 Secure File Upload Test Results

## Environment
- Platform: Ubuntu VirtualBox VM
- Backend: Not deployed
- Execution status: NOT EXECUTED

## Test Results

| Test Case | Scenario | Expected Result | Actual Result | Status |
|---|---|---|---|---|
| SEC-TC-HD-03.1 | Valid file upload | Accepted if authorized | Not tested | NOT RUN |
| SEC-TC-HD-03.1 | Invalid extension | HTTP 400, no storage | Not tested | NOT RUN |
| SEC-TC-HD-03.1 | MIME/signature mismatch | HTTP 400, no storage | Not tested | NOT RUN |
| SEC-TC-HD-03.2 | File over 10 MB | HTTP 400, no storage | Not tested | NOT RUN |
| SEC-TC-HD-03.2 | Sixth attachment | HTTP 400, no storage | Not tested | NOT RUN |
| SEC-TC-HD-03.3 | Filename/path traversal | Cannot escape allowed storage | Not tested | NOT RUN |
| SEC-TC-HD-03.4 | Authorized download | File delivered | Not tested | NOT RUN |
| SEC-TC-HD-03.4 | Unauthorized download | HTTP 403 or 404 per access scope | Not tested | NOT RUN |
| SEC-TC-HD-03.4 | Wrong ticket attachment | HTTP 404 | Not tested | NOT RUN |
| SEC-TC-HD-03.5 | Upload to Closed ticket | HTTP 422 | Not tested | NOT RUN |
| SEC-TC-HD-03.5 | Sensitive data in logs | No password/JWT exposure | Not tested | NOT RUN |

## Test Data

- test-data/ia-hd03/valid.txt
- test-data/ia-hd03/fake.pdf
- test-data/ia-hd03/invalid.exe
- test-data/ia-hd03/over-10mb.txt

## Pending Dependencies

- Backend upload/download API endpoints
- Authentication and test accounts
- Tickets with appropriate permissions and states
- Approved download URL design
- Access to application logs and attachment storage checks

## Conclusion

IA-HD03 test cases and sample test data are prepared.
No backend security tests have been executed.

---

## Retest update - 2026-11-29

This section supersedes the historical execution status above
for the local VM retest scope.

### Environment

- Version: v0.6-final
- Commit: 701c00c9d5b6103fb014b17dc4441c92ccf4e454
- Environment: Ubuntu VM, HTTPS gateway
- WAF: On
- Audit log parts: AZ

### Actual results

| Test case | Expected | Actual | Status |
|---|---|---|---|
| SEC-TC-HD-03.1 | Valid file accepted, invalid files rejected | Valid PNG 201; invalid extension, MIME, signature and SVG 400; empty file 400 | PASS |
| SEC-TC-HD-03.2 | Size and count limits enforced | 10.5 MiB 400; 12 MiB gateway 413; sixth attachment 400 | PASS WITH NOTE |
| SEC-TC-HD-03.3 | Prevent path traversal | Gateway 403; ticket storage unchanged | PARTIAL PASS |
| SEC-TC-HD-03.4 | Authorized download only | Owner 200 with matching SHA256; unauthorized and cross-ticket requests 404 | PASS WITH LIMITATIONS |
| SEC-TC-HD-03.5 | Reject upload to CLOSED ticket | 422 TICKET_CLOSED; attachment list and storage unchanged | PASS |

### Audit verification

- FILE_UPLOAD_REJECTED: 8 events.
- Gateway correlation: 8/8 matched.
- Unauthorized download: AUTHZ_DENIED, HTTP 404.
- Post-test runtime: healthy, HTTPS 200, WAF On.
- Nginx configuration test: successful.

### Limitations

- Backend filename normalization was not directly verified
  on final because WAF rejected the traversal request.
- The 12 MiB request was rejected by the gateway with 413
  rather than backend HTTP 400.
- Initial ticket closure returned WAF HTTP 403.
  Explicit empty-body retry returned HTTP 200.
- Exact WAF rule for the closure rejection remains unverified.
- Download URL expiry/revocation remains pending design.
- Final download response headers were not independently verified.
- Concurrent attachment uploads and full malware detection
  were not tested.
- Remote Kali evidence remains pending.

### Evidence

- ../EV-HD-23_after_v06_final.zip
  (repository path: evidence/EV-HD-23_after_v06_final.zip)
- ZIP SHA256:
  5b1b1eccf4b1e08cf9ae2e3b0694a274d8225c0d0e8e10213440f2964eef33a8
- Internal checksum verification: 73/73.
- Archive file count: 74.

### Updated conclusion

PASS WITH LIMITATIONS - Local VM scope.

Final acceptance remains subject to team review.

## Remote retest supplement - v0.6-final (2026-11-29)

- Commit tested: 701c00c9d5b6103fb014b17dc4441c92ccf4e454
- Client: Kali Linux via Tailscale and HTTPS.
- WAF: On, PL1, inbound/outbound thresholds 5/4.
- Evidence: evidence/EV-Remote-v06-final.zip

| Remote test | Actual result | Status |
|---|---|---|
| Valid PNG upload | HTTP 201 | PASS |
| Invalid extension and signature | HTTP 400 FILE_TYPE_NOT_ALLOWED | PASS |
| Empty file | HTTP 400 VALIDATION_FAILED | PASS |
| File 10.5 MiB | HTTP 400 FILE_TOO_LARGE | PASS |
| File 12 MiB | HTTP 413 | PASS - rejection only |
| Attachment limit | Sixth file rejected, count remains 5 | PASS |
| Invalid upload side effects | Attachment count remains 0 | PASS |
| Owner download | HTTP 200, SHA256 and byte comparison match | PASS |
| Cross-ticket download | HTTP 404 ATTACHMENT_NOT_FOUND | PASS |
| Other Employee download | HTTP 404 TICKET_NOT_FOUND | PASS |
| Backend rejection audit | 7/7 observed rejection events recorded | PASS |
| Authorization audit | AUTHZ_DENIED, actor 2, HTTP 404 | PASS |
| Download headers | Attachment disposition present, duplicate nosniff | PARTIAL PASS |
| Post-test runtime | Four core containers healthy, WAF On | PASS |

Remote assessment: **PASS WITH LIMITATIONS**.

Limitations:
- HTTP 413 rejecting component was not independently verified.
- Remote MIME mismatch, SVG, path traversal, closed-ticket upload,
  concurrent upload and download URL expiry/revocation were not verified.
- HTTPS certificate trust was not verified because curl -k was used.
- Results apply to the tested private Tailscale environment.

This supplement preserves the previous local test results.

## IA review note - PR #76, 2026-11-30

Local and remote ZIP manifests were checked against their sanitized entries. Local rejection evidence has 8 FILE_UPLOAD_REJECTED records and 8 gateway correlations. Remote primary audit export has 12 records, and the separate oversized-rejection export has one more: 13 combined records, including 7 upload rejections. Do not read the 12-record primary file alone as all 13 records or count the separate record twice.

The remote files labelled expired-token tests show HTTP 401. The shared logs do not include sufficient token claim/provenance evidence to independently prove expiry as the specific rejection cause; full JWT lifecycle acceptance remains open. Observed HTTP responses, backend validation and gateway blocking are assessed separately. PASS WITH LIMITATIONS is retained; WAF-blocked traversal does not establish backend filename normalization.

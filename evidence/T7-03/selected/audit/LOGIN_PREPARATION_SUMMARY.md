# Application Audit – preparation only

Source: `audit/recent-login-events-redacted.jsonl`. Ten valid records (7 LOGIN_SUCCESS, 3 LOGIN_FAILED). Latest two records on 03/12/2026, UTC:

| Timestamp | Event | HTTP | Actor relationship |
|---|---|---:|---|
| 2026-12-03T13:22:51.213614572Z | LOGIN_FAILED | 401 | Same actor (alias PREP-A) |
| 2026-12-03T13:22:55.644702775Z | LOGIN_SUCCESS | 200 | Same actor (alias PREP-A) |

Actor identifier and other record fields omitted. This is a reviewer-derived projection, not original JSONL. These are preparation events, not the planned live test. The final metadata reports 2,004 application audit records; only ten selected records were supplied. No live result or recovery is established.

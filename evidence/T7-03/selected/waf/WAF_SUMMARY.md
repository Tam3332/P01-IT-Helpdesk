# WAF – supporting evidence only

Parsed 11,728 valid JSON records, 0 invalid. Interrupted transactions: 52; all returned HTTP 403. Messages present: 2/52; absent: 50/52.

| HTTP status | Count |
|---|---:|
| 200 | 1931 |
| 201 | 50 |
| 400 | 3441 |
| 401 | 105 |
| 403 | 872 |
| 404 | 384 |
| 422 | 23 |
| 429 | 4922 |

The source uses RelevantOnly; this is not a census of all requests. No inference that all 403 or 429 responses originate from the WAF. Raw URI, request details, rule details and identifiers are excluded from this package. No result for the planned SEC-DEMO-02 follows from this dataset.

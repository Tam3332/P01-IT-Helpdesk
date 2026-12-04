#!/bin/bash
# shim kiểm thử: lần xác minh (-c) báo lỗi như file bị sửa
for x in "$@"; do [ "$x" = "-c" ] && { echo "RESULTS.csv: FAILED" >&2; exit 1; }; done
exec /usr/bin/sha256sum "$@"

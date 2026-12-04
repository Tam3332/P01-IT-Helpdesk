#!/usr/bin/env bash
# FP-2 candidate rev2 – execution/regression test trong môi trường CÔ LẬP (v3, theo review Nhi 04/12 22:11).
# Matrix giữ nguyên: 35 ca / 70 HTTP request. Candidate rev2 SHA256 dc63c685….
# - Mạng docker --internal riêng; không network/port/volume/compose của lab; không restart gateway chính.
# - Gateway: pinned CRS image, env giống docker-compose lab (On, PL1 blocking+detection, 5/4, ALLOWED_METHODS);
#   chỉ khác audit (On + parts ABHZ ra stdout của container cô lập) để có rule ID theo từng request.
# - 201/200 = mock upstream nhận request sau WAF, KHÔNG phải application acceptance.
# Chạy từ thư mục gốc repo (đã checkout PR #103 rev2):  bash <dir>/fp2-exec-test-rev2.sh   (fp2_lib.py cùng thư mục)
set -euo pipefail
umask 077
DOCKER="${DOCKER:-sudo docker}"
IMG='owasp/modsecurity-crs@sha256:c95914e1855c41791e6745c2a63864a218f99e04948b64d8b31cb7b29b1ba5b3'
PYIMG="${PYIMG:-python:3.12-alpine}"
PROP='evidence/T7-FP2-OBS1/proposal-20261204'
CAND="$PROP/modsecurity-override.conf.template.example"
EXPECTED_CAND_SHA='dc63c6855d6240365714a91e9c1223604ef20a7d085e14e82019166748cf2b6f'
SCRIPT_PATH=$(readlink -f "$0"); LIB_SRC="${LIB_SRC:-$(dirname "$SCRIPT_PATH")/fp2_lib.py}"
TS=$(date -u +%Y%m%dT%H%M%SZ)
PRIV_PARENT="${PRIV_PARENT:-$HOME/p01-private/fp2-exec}"
mkdir -p "$PRIV_PARENT"; chmod 700 "$PRIV_PARENT"
WORK="$PRIV_PARENT/rev2-$TS"; mkdir -m 700 "$WORK"            # kết quả riêng tư (700/600)
SHARE="$WORK/share"; mkdir "$SHARE"                            # chỉ đầu vào KHÔNG bí mật để container đọc
NET="fp2exec-$TS"
CONTAINER_IDS=(); NETWORK_ID=""                                # chỉ đăng ký SAU khi tạo thành công
UID_GID="$(id -u):$(id -g)"

log(){ echo "[$(date -u +%H:%M:%SZ)] $*" | tee -a "$WORK/RUN.log"; }
die(){ log "STOP: $*"; echo "STOP: $*" > "$WORK/STOP.txt"; exit 1; }
d(){ $DOCKER "$@" 2>>"$WORK/RUN.log"; }                          # stderr của docker vào RUN.log

final_checksums(){
  ( cd "$WORK" && find . -path ./share -prune -o -path ./private -prune -o -type f ! -name SHA256SUMS.txt -print | sort | xargs -r sha256sum > SHA256SUMS.txt )
  ( cd "$WORK" && find ./private -type f 2>/dev/null | sort | xargs -r sha256sum > private_SHA256SUMS.txt ) || true
  ( cd "$WORK" && sha256sum private_SHA256SUMS.txt >> SHA256SUMS.txt ) || true
}
cleanup(){
  local rc=$?; set +e
  { echo "cleanup_utc=$(date -u +%FT%TZ) exit_code_truoc_cleanup=$rc"
    for id in "${CONTAINER_IDS[@]:-}"; do [ -z "$id" ] && continue
      $DOCKER rm -f "$id" >/dev/null 2>>"$WORK/RUN.log"
      if $DOCKER inspect "$id" >/dev/null 2>&1; then echo "container $id: CON TON TAI – FAIL"; else echo "container $id: da xoa – OK"; fi
    done
    # dự phòng: container mang ĐÚNG tên của lượt này nhưng chưa có ID (vd. run -d tạo xong mà start lỗi)
    for nm in fp2exec-mock-baseline-$TS fp2exec-gw-baseline-$TS fp2exec-mock-candidate-$TS fp2exec-gw-candidate-$TS; do
      if $DOCKER inspect "$nm" >/dev/null 2>&1; then
        $DOCKER rm -f "$nm" >/dev/null 2>>"$WORK/RUN.log"
        if $DOCKER inspect "$nm" >/dev/null 2>&1; then echo "container $nm (theo tên, chưa đăng ký ID): CON TON TAI – FAIL"; else echo "container $nm (theo tên, chưa đăng ký ID): da xoa – OK"; fi
      fi
    done
    if [ -n "$NETWORK_ID" ]; then
      $DOCKER network rm "$NETWORK_ID" >/dev/null 2>>"$WORK/RUN.log"
      if $DOCKER network inspect "$NETWORK_ID" >/dev/null 2>&1; then echo "network $NETWORK_ID: CON TON TAI – FAIL"; else echo "network $NETWORK_ID: da xoa – OK"; fi
    fi
    echo "con_sot_theo_ten_luot_nay: $($DOCKER ps -aq --filter "name=fp2exec-.*-$TS" | wc -l) container, $($DOCKER network ls -q --filter "name=$NET" | wc -l) network"
  } > "$WORK/CLEANUP.txt"
  grep -q "FAIL" "$WORK/CLEANUP.txt" && echo "CLEANUP_RESULT=FAIL" >> "$WORK/CLEANUP.txt" || echo "CLEANUP_RESULT=PASS" >> "$WORK/CLEANUP.txt"
  echo "[$(date -u +%H:%M:%SZ)] cleanup: $(tail -1 "$WORK/CLEANUP.txt")" >> "$WORK/RUN.log"
  final_checksums                                               # sau cùng: không file nào được ghi thêm sau bước này
  echo "cleanup: $(tail -1 "$WORK/CLEANUP.txt"); checksum cuối: $WORK/SHA256SUMS.txt; exit=$rc"
  exit $rc
}
trap cleanup EXIT

# ---------------- preflight ----------------
log "preflight"
[ -f "$CAND" ] || die "không thấy $CAND (chạy từ thư mục gốc repo đã checkout PR #103)"
[ -f "$LIB_SRC" ] || die "không thấy fp2_lib.py cạnh script"
GOT=$(sha256sum "$CAND" | cut -d' ' -f1)
[ "$GOT" = "$EXPECTED_CAND_SHA" ] || die "candidate SHA256 $GOT ≠ $EXPECTED_CAND_SHA"
( cd "$PROP" && sha256sum -c fixture_SHA256SUMS.txt ) > "$WORK/fixture_check.txt" 2>&1 || die "fixture checksum không khớp"
d image inspect "$IMG"   >/dev/null || die "thiếu pinned image (không pull)"
d image inspect "$PYIMG" >/dev/null || die "thiếu image $PYIMG (đặt PYIMG=...; không pull)"
IMG_ID=$(d image inspect -f '{{.Id}}' "$IMG"); PY_ID=$(d image inspect -f '{{.Id}}' "$PYIMG")

mkdir "$SHARE/fixtures"; cp "$PROP"/fixtures/FP2-D0*.json "$SHARE/fixtures/"
printf '# Use this file if you need to override specific parts that are not in environment variables\n' > "$SHARE/baseline.template"
cp "$CAND" "$SHARE/candidate.template"; cp "$LIB_SRC" "$SHARE/fp2_lib.py"; cp "$SCRIPT_PATH" "$WORK/script-copy.sh"
chmod 755 "$SHARE" "$SHARE/fixtures"; chmod 644 "$SHARE"/*.template "$SHARE"/fp2_lib.py "$SHARE"/fixtures/*   # chỉ dữ liệu công khai (đã có trong repo)
{ echo "utc_start=$TS"; echo "gateway_image=$IMG"; echo "gateway_image_id=$IMG_ID"; echo "python_image=$PYIMG"; echo "python_image_id=$PY_ID"
  echo "candidate_sha256=$GOT"; echo "script_sha256=$(sha256sum "$SCRIPT_PATH" | cut -d' ' -f1)"; echo "lib_sha256=$(sha256sum "$LIB_SRC" | cut -d' ' -f1)"
} > "$WORK/MANIFEST.txt"
( cd "$SHARE" && sha256sum baseline.template candidate.template fp2_lib.py fixtures/* ) > "$WORK/input_SHA256SUMS.txt"

mkdir "$WORK/out_tmp"; chmod 700 "$WORK/out_tmp"
d run --rm --pull never --network none --user "$UID_GID" -v "$SHARE:/w:ro" -v "$WORK/out_tmp:/o" "$PYIMG" python /w/fp2_lib.py plan /o/TEST_MATRIX.csv
mv "$WORK/out_tmp/TEST_MATRIX.csv" "$WORK/"
N=$(( $(wc -l < "$WORK/TEST_MATRIX.csv") - 1 ))
[ "$N" = 35 ] || die "matrix có $N ca, kỳ vọng 35"
log "test matrix: $N ca, $((2*N)) HTTP request (baseline $N + candidate $N)"
NETWORK_ID=$(d network create --internal "$NET") || die "không tạo được network cô lập"

# ---------------- chạy 1 biến thể ----------------
run_variant(){
  local v=$1 tpl=$2 mk gw ok=0
  log "== $v"
  mk=$(d run -d --pull never --name "fp2exec-mock-$v-$TS" --network "$NETWORK_ID" --network-alias mock \
        -v "$SHARE:/w:ro" "$PYIMG" python /w/fp2_lib.py serve) || die "$v: không tạo được mock"
  CONTAINER_IDS+=("$mk")
  gw=$(d run -d --pull never --name "fp2exec-gw-$v-$TS" --network "$NETWORK_ID" --network-alias gw \
        -e BACKEND=http://mock:8080 -e MODSEC_RULE_ENGINE=On -e BLOCKING_PARANOIA=1 -e DETECTION_PARANOIA=1 \
        -e ANOMALY_INBOUND=5 -e ANOMALY_OUTBOUND=4 -e ALLOWED_METHODS="GET HEAD POST OPTIONS PUT PATCH DELETE" \
        -e MODSEC_AUDIT_ENGINE=On -e MODSEC_AUDIT_LOG_FORMAT=JSON -e MODSEC_AUDIT_LOG_TYPE=Serial \
        -e MODSEC_AUDIT_LOG=/dev/stdout -e MODSEC_AUDIT_LOG_PARTS=ABHZ \
        -v "$tpl:/etc/nginx/templates/modsecurity.d/modsecurity-override.conf.template:ro" "$IMG") || die "$v: không tạo được gateway"
  CONTAINER_IDS+=("$gw")
  echo "$v mock=$mk gateway=$gw" >> "$WORK/RESOURCE_IDS.txt"
  for i in $(seq 1 30); do
    [ "$($DOCKER inspect -f '{{.State.Running}}' "$gw" 2>/dev/null)" = "true" ] && $DOCKER exec "$gw" nginx -t >/dev/null 2>&1 && { ok=1; break; }; sleep 1; done
  if ! $DOCKER exec "$gw" nginx -t > "$WORK/$v.nginx-t.txt" 2>&1; then echo "nginx_t_exit=1" >> "$WORK/$v.nginx-t.txt"; $DOCKER logs "$gw" > "$WORK/$v.gateway-log.txt" 2>&1; die "$v: nginx -t thất bại"; fi
  echo "nginx_t_exit=0" >> "$WORK/$v.nginx-t.txt"
  [ $ok = 1 ] || die "$v: gateway không sẵn sàng sau 30s"
  # override render đúng đầu vào
  $DOCKER exec "$gw" cat /etc/modsecurity.d/modsecurity-override.conf > "$WORK/$v.override-rendered.txt"
  cmp -s "$WORK/$v.override-rendered.txt" "$tpl" || die "$v: override render khác file đầu vào"
  # chế độ WAF + audit (chỉ dòng không phải comment)
  $DOCKER exec "$gw" sh -c 'grep -hE "^[[:space:]]*(SecRuleEngine|SecAuditEngine|SecAuditLogParts|SecAuditLogFormat|SecAuditLogType|SecAuditLog )" /etc/modsecurity.d/modsecurity.conf; grep -rhE "^[[:space:]]*[^#[:space:]]" /etc/modsecurity.d /opt/owasp-crs 2>/dev/null | grep -oE "tx\.(blocking_paranoia_level|detection_paranoia_level|inbound_anomaly_score_threshold|outbound_anomaly_score_threshold)=[0-9]+"' \
    | sed -E 's/^[[:space:]]+//; s/[[:space:]]+/ /g' | sort -u > "$WORK/$v.mode.txt"
  for want in "SecRuleEngine On" "SecAuditEngine On" "SecAuditLogParts ABHZ" "SecAuditLogFormat JSON" "SecAuditLog /dev/stdout"; do
    grep -qx "$want" "$WORK/$v.mode.txt" || die "$v: không xác minh được '$want' (xem $v.mode.txt)"; done
  for kv in blocking_paranoia_level=1 detection_paranoia_level=1 inbound_anomaly_score_threshold=5 outbound_anomaly_score_threshold=4; do
    k=${kv%%=*}
    grep -qx "tx.$kv" "$WORK/$v.mode.txt" || die "$v: không thấy tx.$kv"
    [ "$(grep -c "^tx.$k=" "$WORK/$v.mode.txt")" = 1 ] || die "$v: tx.$k có nhiều giá trị (xem $v.mode.txt)"
  done
  # gửi request
  $DOCKER exec "$mk" python /w/fp2_lib.py client "$v" "/tmp/$v.client.csv" /w/fixtures 2>>"$WORK/RUN.log" || die "$v: client lỗi"
  $DOCKER cp "$mk:/tmp/$v.client.csv" - 2>>"$WORK/RUN.log" | tar -xOf - > "$WORK/$v.client.csv" || die "$v: không lấy được client.csv"
  [ "$(( $(wc -l < "$WORK/$v.client.csv") - 1 ))" = 35 ] || die "$v: client.csv không đủ 35 dòng"
  sleep 2; $DOCKER logs "$gw" > "$WORK/$v.gateway-log.txt" 2>&1
}
run_variant baseline  "$SHARE/baseline.template"
run_variant candidate "$SHARE/candidate.template"

# ---------------- phân tích ----------------
mkdir "$WORK/private"; chmod 700 "$WORK/private"
for v in baseline candidate; do
  grep -o '{"transaction".*' "$WORK/$v.gateway-log.txt" > "$WORK/private/$v.audit-native.jsonl" || true
  mv "$WORK/$v.gateway-log.txt" "$WORK/private/$v.gateway-log.txt"
done
cp "$WORK/MANIFEST.txt" "$WORK/out_tmp/SUMMARY.txt"
for v in baseline candidate; do cp "$WORK/$v.client.csv" "$WORK/out_tmp/"; cp "$WORK/private/$v.gateway-log.txt" "$WORK/out_tmp/"; done
chmod 600 "$WORK/out_tmp"/*
d run --rm --pull never --network none --user "$UID_GID" -v "$SHARE:/w:ro" -v "$WORK/out_tmp:/o" "$PYIMG" python /w/fp2_lib.py analyze /o || die "analyze lỗi"
mv "$WORK/out_tmp/RESULTS.csv" "$WORK/out_tmp/SUMMARY.txt" "$WORK/out_tmp/audit-sanitized.json" "$WORK/"
rm -f "$WORK/out_tmp"/*.gateway-log.txt "$WORK/out_tmp"/*.client.csv; rmdir "$WORK/out_tmp"
cat "$WORK/SUMMARY.txt"
log "audit gốc + log gateway (riêng tư, KHÔNG đưa lên GitHub): $WORK/private/ ; bản đưa lên: audit-sanitized.json, RESULTS.csv, SUMMARY.txt"
log "xong phần test; cleanup + checksum cuối chạy trong trap"

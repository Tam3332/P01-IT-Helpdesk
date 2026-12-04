#!/usr/bin/env bash
# FP-2 candidate rev2 – execution/regression test trong môi trường CÔ LẬP (v6, theo review Nhi 05/12 00:07).
# Matrix giữ nguyên: 35 ca / 70 HTTP request. Candidate rev2 SHA256 dc63c685…. fp2_lib.py không đổi.
# - Mỗi biến thể (baseline, candidate) có network --internal RIÊNG; baseline được xoá và xác minh đã mất
#   trước khi candidate khởi chạy → không thể trùng alias gw/mock giữa hai biến thể.
# - Không network/port/volume/compose của lab; không restart gateway chính.
# - Gateway: pinned CRS image, env giống docker-compose lab (On, PL1 blocking+detection, 5/4, ALLOWED_METHODS);
#   chỉ khác audit (On + parts ABHZ ra stdout của container cô lập) để có rule ID theo từng request.
# - Mọi lệnh docker có timeout; readiness bị chặn cứng theo deadline 60s kể cả khi Docker CLI treo.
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
NET_PREFIX="fp2exec-$TS"
CONTAINER_IDS=(); NETWORK_IDS=()                               # chỉ đăng ký SAU khi tạo thành công
UID_GID="$(id -u):$(id -g)"
READY_TIMEOUT=60      # giây, deadline cứng; mỗi lệnh docker trong readiness bị kill sau tối đa 1s grace
KILL_GRACE=1
DOCKER_TO=20          # timeout mặc định mỗi lệnh docker
CLIENT_TO=420         # 35 request × tối đa 10s + dư

log(){ echo "[$(date -u +%H:%M:%SZ)] $*" | tee -a "$WORK/RUN.log" || true; }
die(){ local m="STOP: $*"; printf '%s\n' "$m" > "$WORK/STOP.txt" 2>/dev/null || true; log "$m"; exit 1; }
# docker có timeout; stderr vào RUN.log
d(){ timeout -k 2 "$DOCKER_TO" $DOCKER "$@" 2>>"$WORK/RUN.log"; }
# lưu log container – KHÔNG BAO GIỜ làm script dừng trước die/cleanup
save_logs(){ local c=$1 f=$2 rc=0
  timeout -k 2 "$DOCKER_TO" $DOCKER logs "$c" > "$f" 2>&1 || rc=$?
  [ "$rc" = 0 ] || echo "[save_logs] docker logs $c thất bại hoặc quá thời gian (exit $rc)" >> "$f" 2>/dev/null || true
  return 0; }
# xác minh đã mất: 0 = không còn, 1 = còn, 2 = không xác minh được (CLI lỗi/treo)
gone_container(){ local out; out=$(timeout -k 2 "$DOCKER_TO" $DOCKER ps -a -q --no-trunc --filter "id=$1" 2>>"$WORK/RUN.log") || return 2; [ -z "$out" ] && return 0 || return 1; }
gone_network(){   local out; out=$(timeout -k 2 "$DOCKER_TO" $DOCKER network ls -q --no-trunc --filter "id=$1" 2>>"$WORK/RUN.log") || return 2; [ -z "$out" ] && return 0 || return 1; }
verdict_txt(){ case $1 in 0) echo "da xoa – OK";; 1) echo "CON TON TAI – FAIL";; *) echo "KHONG XAC MINH DUOC – FAIL";; esac; }
remove_container(){ local id=$1 r; timeout -k 2 "$DOCKER_TO" $DOCKER rm -f "$id" >/dev/null 2>>"$WORK/RUN.log" || true; gone_container "$id" && r=0 || r=$?; return $r; }
remove_network(){   local id=$1 r; timeout -k 2 "$DOCKER_TO" $DOCKER network rm "$id" >/dev/null 2>>"$WORK/RUN.log" || true; gone_network "$id" && r=0 || r=$?; return $r; }

# tạo + xác minh checksum; trả 0 chỉ khi tạo VÀ sha256sum -c đều thành công.
# CHECKSUM_STATUS.txt được ghi SAU cùng nên không nằm trong SHA256SUMS.txt (ghi chú trong file đó).
final_checksums(){
  ( cd "$WORK" && find ./private -type f 2>/dev/null | sort | xargs -r sha256sum > private_SHA256SUMS.txt ) || return 1
  ( cd "$WORK" && find . -path ./share -prune -o -path ./private -prune -o -type f ! -name SHA256SUMS.txt ! -name CHECKSUM_STATUS.txt -print | sort | xargs -r sha256sum > SHA256SUMS.txt ) || return 1
  [ -s "$WORK/SHA256SUMS.txt" ] || return 1
  ( cd "$WORK" && sha256sum -c --quiet SHA256SUMS.txt && { [ ! -s private_SHA256SUMS.txt ] || sha256sum -c --quiet private_SHA256SUMS.txt; } ) >/dev/null 2>&1 || return 1
  return 0
}
cleanup(){
  local rc=$?; set +e
  [ "$rc" != 0 ] && [ ! -f "$WORK/STOP.txt" ] && echo "STOP: dừng ngoài die (exit $rc) – xem RUN.log" > "$WORK/STOP.txt"
  local fail=0 r id line nm
  {
    echo "cleanup_utc=$(date -u +%FT%TZ) exit_code_truoc_cleanup=$rc"
    for id in "${CONTAINER_IDS[@]:-}"; do [ -z "$id" ] && continue
      remove_container "$id"; r=$?; [ $r = 0 ] || fail=1; echo "container $id: $(verdict_txt $r)"; done
    # dự phòng: container mang ĐÚNG tên của lượt này nhưng chưa đăng ký ID (vd. run -d tạo xong mà start lỗi)
    if line=$(timeout -k 2 "$DOCKER_TO" $DOCKER ps -a --no-trunc --filter "name=$TS" --format '{{.ID}} {{.Names}}' 2>>"$WORK/RUN.log"); then
      while read -r id nm; do [ -z "$id" ] && continue
        case "$nm" in fp2exec-mock-baseline-$TS|fp2exec-gw-baseline-$TS|fp2exec-mock-candidate-$TS|fp2exec-gw-candidate-$TS)
          remove_container "$id"; r=$?; [ $r = 0 ] || fail=1; echo "container $id ($nm, theo tên, chưa đăng ký ID): $(verdict_txt $r)";; esac
      done <<< "$line"
    else echo "liệt kê container theo tên: KHONG XAC MINH DUOC – FAIL"; fail=1; fi
    for id in "${NETWORK_IDS[@]:-}"; do [ -z "$id" ] && continue
      remove_network "$id"; r=$?; [ $r = 0 ] || fail=1; echo "network $id: $(verdict_txt $r)"; done
    # dự phòng: network mang ĐÚNG tên của lượt này nhưng chưa đăng ký ID (vd. network create timeout trước khi trả ID)
    if line=$(timeout -k 2 "$DOCKER_TO" $DOCKER network ls --no-trunc --filter "name=$NET_PREFIX" --format '{{.ID}} {{.Name}}' 2>>"$WORK/RUN.log"); then
      while read -r id nm; do [ -z "$id" ] && continue
        case "$nm" in "$NET_PREFIX-baseline"|"$NET_PREFIX-candidate")
          remove_network "$id"; r=$?; [ $r = 0 ] || fail=1; echo "network $id ($nm, theo tên, chưa đăng ký ID): $(verdict_txt $r)";; esac
      done <<< "$line"
    else echo "liệt kê network theo tên: KHONG XAC MINH DUOC – FAIL"; fail=1; fi
    # kiểm tra tồn dư cuối cùng: lệnh phải chạy thành công VÀ kết quả bằng 0
    local nc nn
    if nc=$(timeout -k 2 "$DOCKER_TO" $DOCKER ps -a -q --filter "name=fp2exec-.*-$TS" 2>>"$WORK/RUN.log") && \
       nn=$(timeout -k 2 "$DOCKER_TO" $DOCKER network ls -q --filter "name=$NET_PREFIX" 2>>"$WORK/RUN.log"); then
      nc=$(printf '%s' "$nc" | grep -c . || true); nn=$(printf '%s' "$nn" | grep -c . || true)
      echo "ton_du_cuoi: $nc container, $nn network"; { [ "$nc" = 0 ] && [ "$nn" = 0 ]; } || fail=1
    else echo "ton_du_cuoi: KHONG XAC MINH DUOC – FAIL"; fail=1; fi
    [ $fail = 0 ] && echo "CLEANUP_RESULT=PASS" || echo "CLEANUP_RESULT=FAIL"
  } > "$WORK/CLEANUP.txt" 2>&1
  local cres; cres=$(tail -1 "$WORK/CLEANUP.txt" 2>/dev/null)
  [ "$cres" = "CLEANUP_RESULT=PASS" ] || { [ "$rc" = 0 ] && rc=3; }          # cleanup FAIL → exit ≠ 0 dù test đã xong
  echo "[$(date -u +%H:%M:%SZ)] cleanup: $cres; exit tạm=$rc" >> "$WORK/RUN.log"
  local csum="PASS"
  final_checksums || { csum="FAIL"; [ "$rc" = 0 ] && rc=4; }                # checksum tạo/xác minh lỗi → exit ≠ 0
  { echo "checksum_utc=$(date -u +%FT%TZ)"; echo "CHECKSUM_RESULT=$csum"; echo "final_exit=$rc"
    echo "# file này ghi sau SHA256SUMS.txt nên không nằm trong đó"; } > "$WORK/CHECKSUM_STATUS.txt" 2>/dev/null
  if [ "$rc" = 0 ]; then echo "THANH CONG: test xong, $cres, CHECKSUM_RESULT=PASS – $WORK"
  else echo "KHONG THANH CONG (exit=$rc): $( [ -f "$WORK/STOP.txt" ] && cat "$WORK/STOP.txt" ) | $cres | CHECKSUM_RESULT=$csum – $WORK"; fi
  exit $rc
}
trap cleanup EXIT

# ---------------- preflight ----------------
log "preflight"
command -v timeout >/dev/null || die "thiếu lệnh timeout (coreutils)"
[ -f "$CAND" ] || die "không thấy $CAND (chạy từ thư mục gốc repo đã checkout PR #103)"
[ -f "$LIB_SRC" ] || die "không thấy fp2_lib.py cạnh script"
GOT=$(sha256sum "$CAND" | cut -d' ' -f1)
[ "$GOT" = "$EXPECTED_CAND_SHA" ] || die "candidate SHA256 $GOT ≠ $EXPECTED_CAND_SHA"
( cd "$PROP" && sha256sum -c fixture_SHA256SUMS.txt ) > "$WORK/fixture_check.txt" 2>&1 || die "fixture checksum không khớp"
d image inspect "$IMG"   >/dev/null || die "thiếu pinned image (không pull)"
d image inspect "$PYIMG" >/dev/null || die "thiếu image $PYIMG (đặt PYIMG=...; không pull)"
IMG_ID=$(d image inspect -f '{{.Id}}' "$IMG") || die "không đọc được image ID"
PY_ID=$(d image inspect -f '{{.Id}}' "$PYIMG") || die "không đọc được image ID python"

mkdir "$SHARE/fixtures"; cp "$PROP"/fixtures/FP2-D0*.json "$SHARE/fixtures/"
printf '# Use this file if you need to override specific parts that are not in environment variables\n' > "$SHARE/baseline.template"
cp "$CAND" "$SHARE/candidate.template"; cp "$LIB_SRC" "$SHARE/fp2_lib.py"; cp "$SCRIPT_PATH" "$WORK/script-copy.sh"
chmod 755 "$SHARE" "$SHARE/fixtures"; chmod 644 "$SHARE"/*.template "$SHARE"/fp2_lib.py "$SHARE"/fixtures/*   # chỉ dữ liệu công khai (đã có trong repo)
{ echo "utc_start=$TS"; echo "gateway_image=$IMG"; echo "gateway_image_id=$IMG_ID"; echo "python_image=$PYIMG"; echo "python_image_id=$PY_ID"
  echo "candidate_sha256=$GOT"; echo "script_sha256=$(sha256sum "$SCRIPT_PATH" | cut -d' ' -f1)"; echo "lib_sha256=$(sha256sum "$LIB_SRC" | cut -d' ' -f1)"
  echo "ready_timeout_s=$READY_TIMEOUT kill_grace_s=$KILL_GRACE docker_timeout_s=$DOCKER_TO client_timeout_s=$CLIENT_TO"
} > "$WORK/MANIFEST.txt"
( cd "$SHARE" && sha256sum baseline.template candidate.template fp2_lib.py fixtures/* ) > "$WORK/input_SHA256SUMS.txt"

mkdir "$WORK/out_tmp" "$WORK/private"; chmod 700 "$WORK/out_tmp" "$WORK/private"   # private: log riêng tư (cả khi STOP)
d run --rm --pull never --network none --user "$UID_GID" -v "$SHARE:/w:ro" -v "$WORK/out_tmp:/o" "$PYIMG" python /w/fp2_lib.py plan /o/TEST_MATRIX.csv || die "không sinh được test matrix"
mv "$WORK/out_tmp/TEST_MATRIX.csv" "$WORK/"
N=$(( $(wc -l < "$WORK/TEST_MATRIX.csv") - 1 ))
[ "$N" = 35 ] || die "matrix có $N ca, kỳ vọng 35"
log "test matrix: $N ca, $((2*N)) HTTP request (baseline $N + candidate $N)"

# readiness: mỗi lệnh docker bị giới hạn bởi thời gian CÒN LẠI tới deadline → tổng ≤ READY_TIMEOUT (+1s kill)
READY_DEADLINE=0
rcall(){ local rem=$(( READY_DEADLINE - $(date +%s) )); [ "$rem" -le 0 ] && return 124; [ "$rem" -gt 5 ] && rem=5; timeout -k "$KILL_GRACE" "$rem" $DOCKER "$@"; }

# ---------------- chạy 1 biến thể (network riêng, xoá sạch ở cuối) ----------------
run_variant(){
  local v=$1 tpl=$2 net mk gw ok=0 r
  log "== $v"
  net=$(d network create --internal "$NET_PREFIX-$v") || die "$v: không tạo được network cô lập"
  NETWORK_IDS+=("$net")
  mk=$(d run -d --pull never --name "fp2exec-mock-$v-$TS" --network "$net" --network-alias mock \
        -v "$SHARE:/w:ro" "$PYIMG" python /w/fp2_lib.py serve) || die "$v: không tạo được mock"
  CONTAINER_IDS+=("$mk")
  gw=$(d run -d --pull never --name "fp2exec-gw-$v-$TS" --network "$net" --network-alias gw \
        -e BACKEND=http://mock:8080 -e MODSEC_RULE_ENGINE=On -e BLOCKING_PARANOIA=1 -e DETECTION_PARANOIA=1 \
        -e ANOMALY_INBOUND=5 -e ANOMALY_OUTBOUND=4 -e ALLOWED_METHODS="GET HEAD POST OPTIONS PUT PATCH DELETE" \
        -e MODSEC_AUDIT_ENGINE=On -e MODSEC_AUDIT_LOG_FORMAT=JSON -e MODSEC_AUDIT_LOG_TYPE=Serial \
        -e MODSEC_AUDIT_LOG=/dev/stdout -e MODSEC_AUDIT_LOG_PARTS=ABHZ \
        -v "$tpl:/etc/nginx/templates/modsecurity.d/modsecurity-override.conf.template:ro" "$IMG") || die "$v: không tạo được gateway"
  CONTAINER_IDS+=("$gw")
  echo "$v network=$net mock=$mk gateway=$gw" >> "$WORK/RESOURCE_IDS.txt"

  # readiness KHÔNG dùng HTTP probe (không phát sinh request ngoài matrix). Sẵn sàng khi đủ cả 3:
  #  (1) log entrypoint có "Configuration complete; ready for start up"
  #  (2) PID 1 là "nginx: master process" (entrypoint đã exec xong sang nginx)
  #  (3) có ít nhất 1 "nginx: worker process"
  local rlog="$WORK/$v.readiness.log" t0 now state ep pid1 workers
  t0=$(date +%s); READY_DEADLINE=$(( t0 + READY_TIMEOUT ))
  echo "# $v readiness: deadline cứng ${READY_TIMEOUT}s; mỗi lệnh docker ≤ min(5s, thời gian còn lại) + kill grace ${KILL_GRACE}s; READY chỉ khi state=running, đủ 3 điều kiện và chưa quá deadline" > "$rlog"
  while :; do
    state=$(rcall inspect -f '{{.State.Status}}/{{.State.ExitCode}}' "$gw" 2>/dev/null) || state="unknown(exit $?)"
    ep=$(rcall logs "$gw" 2>&1 | grep -c "Configuration complete; ready for start up" || true)
    pid1=$(rcall exec "$gw" sh -c 'tr "\0" " " < /proc/1/cmdline' 2>/dev/null | sed 's/ *$//' || true)
    workers=$(rcall exec "$gw" sh -c 'for p in /proc/[0-9]*; do tr "\0" " " < "$p/cmdline" 2>/dev/null; echo; done | grep -c "^nginx: worker process"' 2>/dev/null || true)
    now=$(( $(date +%s) - t0 ))
    printf '%s t=%ss state=%s entrypoint_done=%s pid1="%s" workers=%s\n' "$(date -u +%FT%TZ)" "$now" "$state" "${ep:-0}" "$pid1" "${workers:-0}" >> "$rlog"
    case "$state" in
      running/*|unknown*) ;;                                     # unknown = CLI lỗi/treo → thử tiếp tới deadline
      *) save_logs "$gw" "$WORK/private/$v.gateway-log.txt"; die "$v: gateway không chạy ($state) – xem $v.readiness.log";;
    esac
    if [[ "$state" == running/* ]] && [ "${ep:-0}" -ge 1 ] 2>/dev/null && [[ "$pid1" == "nginx: master process"* ]] \
       && [ "${workers:-0}" -ge 1 ] 2>/dev/null && [ "$(date +%s)" -lt "$READY_DEADLINE" ]; then
      ok=1; echo "READY t=${now}s" >> "$rlog"; break; fi
    if [ "$(date +%s)" -ge "$READY_DEADLINE" ]; then
      echo "TIMEOUT t=$(( $(date +%s) - t0 ))s" >> "$rlog"; save_logs "$gw" "$WORK/private/$v.gateway-log.txt"
      die "$v: gateway chưa sẵn sàng sau ${READY_TIMEOUT}s (log: $v.readiness.log, private/$v.gateway-log.txt)"
    fi
    sleep 1
  done
  [ "$ok" = 1 ] || die "$v: readiness không đạt"

  # nginx -t chính thức – chỉ chạy SAU khi đã sẵn sàng
  if ! d exec "$gw" nginx -t > "$WORK/$v.nginx-t.txt" 2>&1; then
    echo "nginx_t_exit=1" >> "$WORK/$v.nginx-t.txt"; save_logs "$gw" "$WORK/private/$v.gateway-log.txt"; die "$v: nginx -t thất bại"
  fi
  echo "nginx_t_exit=0" >> "$WORK/$v.nginx-t.txt"
  # override render đúng đầu vào
  d exec "$gw" cat /etc/modsecurity.d/modsecurity-override.conf > "$WORK/$v.override-rendered.txt" || die "$v: không đọc được override đã render"
  cmp -s "$WORK/$v.override-rendered.txt" "$tpl" || die "$v: override render khác file đầu vào"
  # chế độ WAF + audit (chỉ dòng không phải comment)
  d exec "$gw" sh -c 'grep -hE "^[[:space:]]*(SecRuleEngine|SecAuditEngine|SecAuditLogParts|SecAuditLogFormat|SecAuditLogType|SecAuditLog )" /etc/modsecurity.d/modsecurity.conf; grep -rhE "^[[:space:]]*[^#[:space:]]" /etc/modsecurity.d /opt/owasp-crs 2>/dev/null | grep -oE "tx\.(blocking_paranoia_level|detection_paranoia_level|inbound_anomaly_score_threshold|outbound_anomaly_score_threshold)=[0-9]+"' \
    | sed -E 's/^[[:space:]]+//; s/[[:space:]]+/ /g' | sort -u > "$WORK/$v.mode.txt" || die "$v: không đọc được cấu hình WAF"
  for want in "SecRuleEngine On" "SecAuditEngine On" "SecAuditLogParts ABHZ" "SecAuditLogFormat JSON" "SecAuditLogType Serial" "SecAuditLog /dev/stdout"; do
    grep -qx "$want" "$WORK/$v.mode.txt" || die "$v: không xác minh được '$want' (xem $v.mode.txt)"; done
  for kv in blocking_paranoia_level=1 detection_paranoia_level=1 inbound_anomaly_score_threshold=5 outbound_anomaly_score_threshold=4; do
    k=${kv%%=*}
    grep -qx "tx.$kv" "$WORK/$v.mode.txt" || die "$v: không thấy tx.$kv"
    [ "$(grep -c "^tx.$k=" "$WORK/$v.mode.txt")" = 1 ] || die "$v: tx.$k có nhiều giá trị (xem $v.mode.txt)"
  done

  # gửi request (chỉ trong network riêng của biến thể này)
  timeout -k 5 "$CLIENT_TO" $DOCKER exec "$mk" python /w/fp2_lib.py client "$v" "/tmp/$v.client.csv" /w/fixtures 2>>"$WORK/RUN.log" || { save_logs "$gw" "$WORK/private/$v.gateway-log.txt"; die "$v: client lỗi hoặc quá ${CLIENT_TO}s"; }
  d cp "$mk:/tmp/$v.client.csv" - | tar -xOf - > "$WORK/$v.client.csv" || die "$v: không lấy được client.csv"
  [ "$(( $(wc -l < "$WORK/$v.client.csv") - 1 ))" = 35 ] || die "$v: client.csv không đủ 35 dòng"
  sleep 2; save_logs "$gw" "$WORK/private/$v.gateway-log.txt"
  grep -q '{"transaction"' "$WORK/private/$v.gateway-log.txt" || die "$v: log gateway không có bản ghi audit (docker logs lỗi?)"

  # xoá tài nguyên của biến thể này và xác minh đã mất trước khi sang biến thể sau
  for id in "$gw" "$mk"; do remove_container "$id" && r=0 || r=$?; echo "$v container $id: $(verdict_txt $r)" >> "$WORK/VARIANT_CLEANUP.txt"; [ $r = 0 ] || die "$v: không xoá/xác minh được container $id"; done
  remove_network "$net" && r=0 || r=$?; echo "$v network $net: $(verdict_txt $r)" >> "$WORK/VARIANT_CLEANUP.txt"; [ $r = 0 ] || die "$v: không xoá/xác minh được network $net"
  log "$v xong, tài nguyên của $v đã xoá và xác minh"
}
run_variant baseline  "$SHARE/baseline.template"
run_variant candidate "$SHARE/candidate.template"

# ---------------- phân tích ----------------
for v in baseline candidate; do
  grep -o '{"transaction".*' "$WORK/private/$v.gateway-log.txt" > "$WORK/private/$v.audit-native.jsonl" || true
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

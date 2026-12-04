#!/usr/bin/env bash
# FP-2 candidate syntax test – container cô lập, không network/port/volume lab
set -u
IMG='owasp/modsecurity-crs@sha256:c95914e1855c41791e6745c2a63864a218f99e04948b64d8b31cb7b29b1ba5b3'
SRC='evidence/T7-FP2-OBS1/proposal-20261204/modsecurity-override.conf.template.example'
TS=$(date -u +%Y%m%dT%H%M%SZ)
WORK="$HOME/p01-private/fp2-syntax-$TS"
mkdir -p "$WORK"; chmod 700 "$WORK"

# 3 bản override
printf '# Use this file if you need to override specific parts that are not in environment variables\n' > "$WORK/baseline.template"
cp "$SRC" "$WORK/candidate.template"
# Negative control 1
printf '%s\n' '# NEGATIVE CONTROL 1 - invalid directive' 'SecRuleXInvalidDirective On' > "$WORK/broken_directive.template"

# Negative control 2
{
  cat "$SRC"
  echo
  echo '# NEGATIVE CONTROL 2 - duplicate id 10001'
  echo 'SecRule REQUEST_METHOD "@streq POST" "id:10001,phase:1,pass,nolog"'
} > "$WORK/broken_dupid.template"

chmod 644 "$WORK"/*.template
sha256sum "$WORK"/*.template "$SRC" > "$WORK/input_SHA256SUMS.txt"

run_case () {
  local name=$1 tpl=$2
  local cname="fp2-syntax-$name-$TS"
  sudo docker run --pull never -d --name "$cname" --network none \
    -e MODSEC_RULE_ENGINE=On -e PARANOIA=1 -e BLOCKING_PARANOIA=1 \
    -e ANOMALY_INBOUND=5 -e ANOMALY_OUTBOUND=4 \
    -v "$tpl:/etc/nginx/templates/modsecurity.d/modsecurity-override.conf.template:ro" \
    "$IMG" nginx -g 'daemon off;' > "$WORK/$name.container_id" 2>"$WORK/$name.run_err.txt"
  sleep 5
  {
    echo "== case=$name image=$IMG utc=$(date -u +%FT%TZ)"
    echo "== container state:"; sudo docker inspect -f '{{.State.Status}} exit={{.State.ExitCode}}' "$cname"
    echo "== nginx -t:"; sudo docker exec "$cname" nginx -t 2>&1; echo "nginx_t_exit=$?"
    echo "== rendered override:"; sudo docker exec "$cname" cat /etc/modsecurity.d/modsecurity-override.conf 2>&1
    echo "== include order in setup.conf:"; sudo docker exec "$cname" grep -n -i include /etc/modsecurity.d/setup.conf 2>&1 | head -20
    echo "== container logs (tail):"; sudo docker logs --tail 40 "$cname" 2>&1
  } > "$WORK/$name.txt" 2>&1
  sudo docker rm -f "$cname" >/dev/null 2>&1
}

run_case baseline  "$WORK/baseline.template"
run_case candidate "$WORK/candidate.template"
run_case broken_directive "$WORK/broken_directive.template"
run_case broken_dupid "$WORK/broken_dupid.template"

grep -H -E "nginx_t_exit=|container state" -A1 "$WORK"/{baseline,candidate,broken_directive,broken_dupid}.txt | grep -E "nginx_t_exit=|exit=" > "$WORK/SUMMARY.txt"
sha256sum "$WORK"/*.txt > "$WORK/output_SHA256SUMS.txt"
echo "Xong: $WORK"; cat "$WORK/SUMMARY.txt"

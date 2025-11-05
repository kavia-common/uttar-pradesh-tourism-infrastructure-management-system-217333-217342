#!/usr/bin/env bash
set -euo pipefail
# Validation: Build, start, probe health/root, then stop cleanly
WORKSPACE="/home/kavia/workspace/code-generation/uttar-pradesh-tourism-infrastructure-management-system-217333-217342/project_backend"
cd "$WORKSPACE"
# prereq: mvn
if ! command -v mvn >/dev/null 2>&1; then echo "mvn missing - run env_install" >&2; exit 51; fi
# source persisted env if present
[ -f /etc/profile.d/project_backend_env.sh ] && . /etc/profile.d/project_backend_env.sh || true
# build (skip tests)
mvn -q -DskipTests package
JAR=$(ls target/*.jar 2>/dev/null | head -n1 || true)
[ -n "${JAR:-}" ] || (echo "jar not found" >&2; exit 52)
PORT=${PORT:-8080}
VALIDATION_TIMEOUT=${VALIDATION_TIMEOUT:-60}
# safe JAVA_OPTS parsing
JAVA_OPTS_VAL="${JAVA_OPTS:-'-Xmx512m -Dfile.encoding=UTF-8'}"
IFS=' ' read -r -a JAVA_OPTS_ARR <<< "$JAVA_OPTS_VAL"
# start app detached and capture PID
nohup java "${JAVA_OPTS_ARR[@]}" -jar "$JAR" 2>&1 | tee -a "$WORKSPACE"/app.log >/dev/null &
APP_PID=$!
echo "$APP_PID" > "$WORKSPACE"/app.pid
_cleanup(){ 
  if kill -0 "$APP_PID" >/dev/null 2>&1; then
    kill -TERM "$APP_PID" >/dev/null 2>&1 || true; sleep 2
    if kill -0 "$APP_PID" >/dev/null 2>&1; then kill -KILL "$APP_PID" >/dev/null 2>&1 || true; fi
  fi
  rm -f "$WORKSPACE"/app.pid || true
}
trap _cleanup EXIT INT TERM
TMP=$(mktemp)
URLS=("http://127.0.0.1:${PORT}/actuator/health" "http://127.0.0.1:${PORT}/")
elapsed=0; delay=1; OK=0
while [ $elapsed -lt $VALIDATION_TIMEOUT ]; do
  for url in "${URLS[@]}"; do
    http_code=$(curl -sS -o "$TMP" -w "%{http_code}" --max-time 5 "$url" 2>/dev/null || echo 000)
    if [ "$http_code" = "200" ]; then
      body=$(head -c200 "$TMP" | tr -d '\n' || true)
      printf "PROBE_OK url=%s code=%s body=%s\n" "$url" "$http_code" "$body"
      OK=1; break 2
    fi
    if [ "$http_code" = "401" ] || [ "$http_code" = "403" ]; then
      body=$(head -c200 "$TMP" | tr -d '\n' || true)
      printf "PROBE_AUTH url=%s code=%s body=%s\n" "$url" "$http_code" "$body"
    fi
  done
  sleep $delay; elapsed=$((elapsed+delay)); delay=$((delay*2)); [ $delay -gt 8 ] && delay=8
done
rm -f "$TMP" || true
if [ $OK -ne 1 ]; then echo "probe failed after timeout" >&2; exit 54; fi
# cleanup and graceful shutdown
_cleanup
printf "VALIDATION_OK\n"

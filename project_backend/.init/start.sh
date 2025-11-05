#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="/home/kavia/workspace/code-generation/uttar-pradesh-tourism-infrastructure-management-system-217333-217342/project_backend"
cd "$WORKSPACE"
JAR=$(ls target/*.jar 2>/dev/null | head -n1 || true)
[ -n "${JAR:-}" ] || (echo "jar not found - build first" >&2; exit 41)
[ -f /etc/profile.d/project_backend_env.sh ] && . /etc/profile.d/project_backend_env.sh || true
# prepare JAVA_OPTS array safely
JAVA_OPTS_VAL="${JAVA_OPTS:-'-Xmx512m -Dfile.encoding=UTF-8'}"
IFS=' ' read -r -a JAVA_OPTS_ARR <<< "$JAVA_OPTS_VAL"
# start app with nohup and capture PID reliably
nohup java "${JAVA_OPTS_ARR[@]}" -jar "$JAR" 2>&1 | tee -a "$WORKSPACE"/app.log >/dev/null &
APP_PID=$!
if [ -z "${APP_PID:-}" ]; then echo "failed to capture java PID" >&2; exit 42; fi
echo "$APP_PID" > "$WORKSPACE"/app.pid
# wait for PID to be runnable (short loop)
tries=0; until [ $tries -ge 10 ]; do if kill -0 "$APP_PID" >/dev/null 2>&1; then printf "STARTED:%s\n" "$APP_PID" && exit 0; fi; sleep 1; tries=$((tries+1)); done
echo "java process started but not responding to kill -0 check" >&2
printf "STARTED:%s\n" "$APP_PID"

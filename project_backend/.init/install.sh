#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="/home/kavia/workspace/code-generation/uttar-pradesh-tourism-infrastructure-management-system-217333-217342/project_backend"
# require sudo usable
if ! sudo -n true >/dev/null 2>&1; then echo "sudo unavailable or requires password" >&2; exit 11; fi
# robust java detection: try java -version, javac -version, parse major from various formats
have_java=0
parse_major(){ printf "%s" "$1" | sed -E 's/^([0-9]+).*/\1/'; }
if command -v java >/dev/null 2>&1; then JAVA_RAW=$(java -version 2>&1 | tr -d '\r' | sed -n '1p' || true); JAVA_VER=$(printf "%s" "$JAVA_RAW" | sed -E 's/.*version[ \" ]*([0-9]+(\.[0-9]+)*).*/\1/;t; s/^([^ ]+).*/\1/')
fi
if [ -z "${JAVA_VER:-}" ] && command -v javac >/dev/null 2>&1; then JAVAC_RAW=$(javac -version 2>&1 || true); JAVA_VER=$(printf "%s" "$JAVAC_RAW" | sed -E 's/.*([0-9]+(\.[0-9]+)*).*/\1/') || true; fi
JAVA_MAJOR=0
if [ -n "${JAVA_VER:-}" ]; then JAVA_MAJOR=$(parse_major "$JAVA_VER" || echo 0); fi
if [ "${JAVA_MAJOR:-0}" -ge 17 ]; then have_java=1; fi
# check maven
have_mvn=0
if command -v mvn >/dev/null 2>&1; then MVN_RAW=$(mvn -v 2>/dev/null | awk 'NR==1{print $3}'); MVN_MAJOR=$(echo "${MVN_RAW:-0}" | sed -E 's/^([0-9]+).*/\1/'); if [ "${MVN_MAJOR:-0}" -ge 3 ]; then have_mvn=1; fi; fi
sudo apt-get update -qq >/dev/null
if [ $have_java -ne 1 ]; then sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends openjdk-17-jdk >/dev/null || (echo "failed to install openjdk-17-jdk" >&2; exit 12); fi
if [ $have_mvn -ne 1 ]; then sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends maven >/dev/null || (echo "failed to install maven" >&2; exit 13); fi
# validate on PATH
command -v java >/dev/null 2>&1 || (echo "java missing after install" >&2; exit 14)
command -v mvn >/dev/null 2>&1 || (echo "mvn missing after install" >&2; exit 15)
# create atomic /etc/profile.d file
PROF=/etc/profile.d/project_backend_env.sh
TMP=$(mktemp)
cat > "$TMP" <<'ENV'
#!/usr/bin/env sh
# project_backend persistent environment
JAVA_OPTS_DEFAULT='-Xmx512m -Dfile.encoding=UTF-8'
: "${JAVA_OPTS:=$JAVA_OPTS_DEFAULT}"
export JAVA_OPTS
export SPRING_PROFILES_ACTIVE='dev'
export DATABASE_URL='jdbc:h2:mem:devdb;DB_CLOSE_DELAY=-1'
# Note: Maven installed via system package; if mvn is in non-standard location, add PATH here
ENV
sudo mv "$TMP" "$PROF"
sudo chmod 0644 "$PROF"
if ! sudo test -r "$PROF"; then echo "/etc/profile.d file not readable" >&2; exit 16; fi
# source for current session if possible (non-fatal)
# shellcheck disable=SC1091
[ -f "$PROF" ] && . "$PROF" || true
printf "ENV_OK\n"

#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="/home/kavia/workspace/code-generation/uttar-pradesh-tourism-infrastructure-management-system-217333-217342/project_backend"
cd "$WORKSPACE"
if [ "${SKIP_TESTS:-0}" = "1" ]; then printf "TESTS_SKIPPED\n" && exit 0; fi
if ! command -v mvn >/dev/null 2>&1; then echo "mvn not found - run env_install" >&2; exit 31; fi
# source env to ensure test JVM options if any
[ -f /etc/profile.d/project_backend_env.sh ] && . /etc/profile.d/project_backend_env.sh || true
if mvn -q test; then printf "TESTS_OK\n"; else printf "TESTS_FAILED\n"; fi
# do not exit non-zero to allow continued validation

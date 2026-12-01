#!/usr/bin/env bash
# Checks that the example state is in place. Grades nothing.
set -euo pipefail
test "$(curl -fsS http://127.0.0.1:8080/)" = "Bridge status: all systems normal"
command -v nc >/dev/null
command -v tcpdump >/dev/null
test "$(printf 'ping\n' | nc -N -w 2 127.0.0.1 9007)" = ping

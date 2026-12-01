#!/usr/bin/env bash
# Checks that the example state is in place. Grades nothing.
set -euo pipefail
test "$(curl -fsS http://127.0.0.1:8080/)" = "Bridge status: all systems normal"
command -v nc >/dev/null
test "$(curl -fsS http://192.168.156.10:8081/)" = "Bridge API: ready"

#!/usr/bin/env bash
# Runs inside the playground VM as the astrona user (Listening Services). astrona copies
# only this file into the VM, so the helper functions are inlined below.
set -euo pipefail
getent passwd student >/dev/null || { printf 'The VM has no student user\n' >&2; exit 1; }

# Helper functions from scripts/ci/lab-files/vm-helpers.sh.
student_home=/home/student

# Run a command as student, with student's HOME.
as_student() {
  sudo -u student -H "$@"
}

# Write standard input to a file that student owns, creating its folders:
# student_file <path> [mode]
student_file() {
  local path="$1" mode="${2:-0644}"
  as_student mkdir -p "$(dirname "$path")"
  as_student tee "$path" >/dev/null
  as_student chmod "$mode" "$path"
}

# Write standard input to a file that root owns: root_file <path> [mode]
root_file() {
  local path="$1" mode="${2:-0644}"
  sudo mkdir -p "$(dirname "$path")"
  sudo tee "$path" >/dev/null
  sudo chmod "$mode" "$path"
}

# --- The playground -------------------------------------------------------
command -v nc >/dev/null || { printf "nc is missing\n" >&2; exit 1; }
# The example web server bridge-web: python3 serves one page on
# 127.0.0.1:8080 only, as the systemd service bridge-web.
printf 'Bridge status: all systems normal\n' | root_file /srv/bridge-web/index.html
root_file /etc/systemd/system/bridge-web.service <<'UNIT'
[Unit]
Description=bridge-web, the example web server of the playground
After=network.target

[Service]
DynamicUser=yes
ExecStart=/usr/bin/python3 -m http.server 8080 --bind 127.0.0.1 --directory /srv/bridge-web
Restart=always

[Install]
WantedBy=multi-user.target
UNIT
sudo systemctl daemon-reload
sudo systemctl enable --quiet bridge-web
sudo systemctl restart bridge-web
# A practice interface lab0 (a dummy interface, joined to no network) with a
# second address of the host, 192.168.156.10/24, so the pages can connect to
# the host from an address that is not loopback.
sudo ip link del lab0 2>/dev/null || true
sudo ip link add lab0 type dummy
sudo ip link set lab0 address 02:00:00:00:01:56
sudo ip address add 192.168.156.10/24 dev lab0
sudo ip link set lab0 up
# The second example web server bridge-api: python3 serves one page on
# 0.0.0.0:8081, every address of the host, as the systemd service bridge-api.
printf 'Bridge API: ready\n' | root_file /srv/bridge-api/index.html
root_file /etc/systemd/system/bridge-api.service <<'UNIT'
[Unit]
Description=bridge-api, the second example web server of the playground
After=network.target

[Service]
DynamicUser=yes
ExecStart=/usr/bin/python3 -m http.server 8081 --bind 0.0.0.0 --directory /srv/bridge-api
Restart=always

[Install]
WantedBy=multi-user.target
UNIT
sudo systemctl daemon-reload
sudo systemctl enable --quiet bridge-api
sudo systemctl restart bridge-api
# Fail the start when bridge-web does not answer as the module pages show.
for attempt in $(seq 1 30); do
  if [[ "$(curl -fsS http://127.0.0.1:8080/ 2>/dev/null)" == "Bridge status: all systems normal" ]]; then
    break
  fi
  sleep 1
done
[[ "$(curl -fsS http://127.0.0.1:8080/ 2>/dev/null)" == "Bridge status: all systems normal" ]] || { printf 'bridge-web did not start\n' >&2; exit 1; }
# Fail the start when bridge-api does not answer as the module pages show.
for attempt in $(seq 1 30); do
  if [[ "$(curl -fsS http://192.168.156.10:8081/ 2>/dev/null)" == "Bridge API: ready" ]]; then
    break
  fi
  sleep 1
done
[[ "$(curl -fsS http://192.168.156.10:8081/ 2>/dev/null)" == "Bridge API: ready" ]] || { printf 'bridge-api did not start\n' >&2; exit 1; }

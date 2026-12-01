#!/usr/bin/env bash
# Runs inside the lab VM from /opt/astrona-lab, as the astrona user.
# Builds the starting state of the lab.
set -euo pipefail
lab="ats-156-lab-010-03-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM %s\n' "$lab" >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
source "$lab_directory/bootstrap/helpers.sh"
workspace=/home/student/report-156-010-03-01
vm=$(cat /etc/astrona-lab-vm)
if [[ "$vm" == relay ]]; then
  # relay runs the web server relay-status. Its configuration file binds it
  # to the loopback address only, on a port that differs in every attempt.
  sudo systemctl stop relay-status 2>/dev/null || true
  port=$((8000 + RANDOM % 1000))
  while [[ -n "$(ss -Htln "sport = :$port")" ]]; do
    port=$((8000 + RANDOM % 1000))
  done
  printf 'Relay status: online\n' | root_file /srv/relay-status/index.html
  root_file /etc/default/relay-status <<CONFIGURATION
# Address and port of the relay-status web server.
BIND=127.0.0.1
PORT=$port
CONFIGURATION
  root_file /etc/systemd/system/relay-status.service <<'UNIT'
[Unit]
Description=relay-status, the status page of the relay host
After=network.target

[Service]
DynamicUser=yes
EnvironmentFile=/etc/default/relay-status
ExecStart=/usr/bin/python3 -m http.server ${PORT} --bind ${BIND} --directory /srv/relay-status
Restart=always

[Install]
WantedBy=multi-user.target
UNIT
  printf '%s\n' "$port" | root_file /var/lib/astrona-lab/port 0600
  sudo systemctl daemon-reload
  sudo systemctl enable --quiet relay-status
  sudo systemctl restart relay-status
  # Fail the start when the page does not answer on the loopback address.
  for attempt in $(seq 1 30); do
    [[ "$(curl -fsS "http://127.0.0.1:$port/" 2>/dev/null)" == "Relay status: online" ]] && break
    sleep 1
  done
  [[ "$(curl -fsS "http://127.0.0.1:$port/")" == "Relay status: online" ]]
  [[ -n "$(ss -Htln "src 127.0.0.1 and sport = :$port")" ]]
else
  # scout is the learner's workstation and the grading VM.
  command -v curl >/dev/null && command -v nc >/dev/null
  new_workspace "$workspace"
fi

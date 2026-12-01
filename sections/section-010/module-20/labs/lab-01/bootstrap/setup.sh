#!/usr/bin/env bash
# Runs inside the lab VM from /opt/astrona-lab, as the astrona user.
# Builds the starting state of the lab.
set -euo pipefail
lab="ats-156-lab-010-02-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM %s\n' "$lab" >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
source "$lab_directory/bootstrap/helpers.sh"
workspace=/home/student/report-156-010-02-01
# The image ships ss (iproute2) and nc (netcat-openbsd); fail when one is missing.
command -v ss >/dev/null && command -v nc >/dev/null
state=/var/lib/astrona-lab/services
# Pick a free port in a range: free_port <first> <count> <tcp|udp>
free_port() {
  local first="$1" count="$2" protocol="$3" port
  while true; do
    port=$((first + RANDOM % count))
    if [[ "$protocol" == tcp ]]; then
      [[ -z "$(ss -Htln "sport = :$port")" ]] && break
    else
      [[ -z "$(ss -Huln "sport = :$port")" ]] && break
    fi
  done
  printf '%s\n' "$port"
}
sudo systemctl stop beacon telemetry 2>/dev/null || true
beacon_port=$(free_port 6000 1000 tcp)
telemetry_port=$(free_port 5000 1000 udp)
beacon_code=$(od -An -N4 -tx1 /dev/urandom | tr -d ' \n')
root_file /usr/local/bin/beacon 0755 <<'PROGRAM'
#!/usr/bin/python3
"""beacon: a small TCP service. To each client it sends one line with the
beacon code, then closes the connection: beacon <address> <port> <code file>"""
import socket
import sys

address, port, code_file = sys.argv[1], int(sys.argv[2]), sys.argv[3]
with open(code_file) as handle:
    code = handle.read().strip()
server = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
server.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
server.bind((address, port))
server.listen()
while True:
    client, _ = server.accept()
    with client:
        client.sendall(f'beacon code {code}\n'.encode())
PROGRAM
root_file /usr/local/bin/telemetry 0755 <<'PROGRAM'
#!/usr/bin/python3
"""telemetry: a small UDP service. It appends each datagram it receives to
a log file and answers with "ack: <text>": telemetry <address> <port> <log file>"""
import socket
import sys

address, port, log_file = sys.argv[1], int(sys.argv[2]), sys.argv[3]
server = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
server.bind((address, port))
while True:
    data, sender = server.recvfrom(2048)
    text = data.decode(errors='replace').strip()
    with open(log_file, 'a') as handle:
        handle.write(text + '\n')
    server.sendto(f'ack: {text}\n'.encode(), sender)
PROGRAM
# The code is readable by root only; systemd hands a copy to the service.
printf '%s\n' "$beacon_code" | root_file /etc/beacon/code 0600
root_file /etc/systemd/system/beacon.service <<UNIT
[Unit]
Description=beacon, the TCP lab service that sends a code to each client
After=network.target

[Service]
DynamicUser=yes
LoadCredential=code:/etc/beacon/code
ExecStart=/usr/local/bin/beacon 127.0.0.1 $beacon_port %d/code
Restart=always

[Install]
WantedBy=multi-user.target
UNIT
root_file /etc/systemd/system/telemetry.service <<UNIT
[Unit]
Description=telemetry, the UDP lab service that logs each datagram
After=network.target

[Service]
DynamicUser=yes
StateDirectory=telemetry
StateDirectoryMode=0700
ExecStartPre=/usr/bin/truncate -s 0 /var/lib/telemetry/received.log
ExecStart=/usr/local/bin/telemetry 127.0.0.1 $telemetry_port /var/lib/telemetry/received.log
Restart=always

[Install]
WantedBy=multi-user.target
UNIT
root_file "$state" 0600 <<STATE
tcp=$beacon_port
udp=$telemetry_port
code=$beacon_code
STATE
sudo systemctl daemon-reload
sudo systemctl enable --quiet beacon telemetry
sudo systemctl restart beacon telemetry
new_workspace "$workspace"
# Fail the start when a service does not answer as the task describes.
# Both services need a moment to start; wait for each one to listen.
for attempt in $(seq 1 30); do
  if [[ "$(nc -w 2 127.0.0.1 "$beacon_port" </dev/null 2>/dev/null)" == "beacon code $beacon_code" ]] &&
    [[ -n "$(ss -Huln "sport = :$telemetry_port")" ]]; then
    break
  fi
  sleep 1
done
[[ "$(nc -w 2 127.0.0.1 "$beacon_port" </dev/null)" == "beacon code $beacon_code" ]]
[[ -n "$(ss -Huln "sport = :$telemetry_port")" ]]
sudo truncate -s 0 /var/lib/telemetry/received.log

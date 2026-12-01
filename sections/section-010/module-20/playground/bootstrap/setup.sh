#!/usr/bin/env bash
# Runs inside the playground VM as the astrona user (TCP And UDP). astrona copies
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
command -v tcpdump >/dev/null || { printf "tcpdump is missing\n" >&2; exit 1; }
# The example echo service: one small Python program that answers on TCP
# and on UDP port 9007 of 127.0.0.1. Over TCP it sends back every line it
# receives; over UDP it sends back every datagram.
root_file /usr/local/bin/echo-service 0755 <<'PROGRAM'
#!/usr/bin/python3
"""echo-service: answers on one TCP and one UDP port with the same number.
TCP: sends back each line it receives. UDP: sends back each datagram.
echo-service <address> <port>"""
import socket
import sys
import threading

address, port = sys.argv[1], int(sys.argv[2])


def serve_tcp_client(client):
    with client:
        while data := client.recv(2048):
            client.sendall(data)


def serve_tcp():
    server = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    server.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    server.bind((address, port))
    server.listen()
    while True:
        client, _ = server.accept()
        threading.Thread(target=serve_tcp_client, args=(client,), daemon=True).start()


threading.Thread(target=serve_tcp, daemon=True).start()
udp = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
udp.bind((address, port))
while True:
    data, sender = udp.recvfrom(2048)
    udp.sendto(data, sender)
PROGRAM
root_file /etc/systemd/system/echo-service.service <<'UNIT'
[Unit]
Description=echo-service, the example TCP and UDP echo service of the playground
After=network.target

[Service]
DynamicUser=yes
ExecStart=/usr/local/bin/echo-service 127.0.0.1 9007
Restart=always

[Install]
WantedBy=multi-user.target
UNIT
sudo systemctl daemon-reload
sudo systemctl enable --quiet echo-service
sudo systemctl restart echo-service
# Fail the start when bridge-web does not answer as the module pages show.
for attempt in $(seq 1 30); do
  if [[ "$(curl -fsS http://127.0.0.1:8080/ 2>/dev/null)" == "Bridge status: all systems normal" ]]; then
    break
  fi
  sleep 1
done
[[ "$(curl -fsS http://127.0.0.1:8080/ 2>/dev/null)" == "Bridge status: all systems normal" ]] || { printf 'bridge-web did not start\n' >&2; exit 1; }
# Fail the start when the echo service does not answer over TCP.
for attempt in $(seq 1 30); do
  if [[ "$(printf 'ping\n' | nc -N -w 2 127.0.0.1 9007 2>/dev/null)" == ping ]]; then
    break
  fi
  sleep 1
done
[[ "$(printf 'ping\n' | nc -N -w 2 127.0.0.1 9007 2>/dev/null)" == ping ]] || { printf 'echo-service did not start\n' >&2; exit 1; }

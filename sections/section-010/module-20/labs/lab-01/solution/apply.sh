#!/usr/bin/env bash
# The reference solution. Runs inside the lab VM from /opt/astrona-lab, as
# the astrona user; every command the learner types runs as student.
set -euo pipefail
lab="ats-156-lab-010-02-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM %s\n' "$lab" >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
source "$lab_directory/bootstrap/helpers.sh"
workspace=/home/student/report-156-010-02-01
tcp_port=$(sudo ss -Htlnp | awk '/"beacon"/ { sub(/.*:/, "", $4); print $4 }')
udp_port=$(sudo ss -Hulnp | awk '/"telemetry"/ { sub(/.*:/, "", $4); print $4 }')
read -r _ _ beacon_code <<<"$(nc 127.0.0.1 "$tcp_port" </dev/null)"
student_file "$workspace/report.txt" <<REPORT
tcp=$tcp_port
udp=$udp_port
code=$beacon_code
REPORT
as_student sh -c "echo 'scout online' | nc -u -w 1 127.0.0.1 $udp_port" >/dev/null

#!/usr/bin/env bash
# The reference solution. Runs inside the lab VM from /opt/astrona-lab, as
# the astrona user; every command the learner types runs as student.
set -euo pipefail
lab="ats-156-lab-010-01-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM %s\n' "$lab" >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
source "$lab_directory/bootstrap/helpers.sh"
workspace=/home/student/ports-156-010-01-01
read -r _ telemetry_entry <<<"$(getent services scout-telemetry)"
unknown_port=$(as_student cat "$workspace/unknown-port.txt")
read -r service_name _ <<<"$(getent services "$unknown_port")"
student_file "$workspace/ports.txt" <<ANSWERS
ssh=22
dns=53
http=80
https=443
telemetry=${telemetry_entry%%/*}
service=$service_name
ANSWERS

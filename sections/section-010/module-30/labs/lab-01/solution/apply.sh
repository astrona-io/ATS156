#!/usr/bin/env bash
# The reference solution. Runs inside the lab VM from /opt/astrona-lab, as
# the astrona user; every command the learner types runs as student.
set -euo pipefail
lab="ats-156-lab-010-03-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM %s\n' "$lab" >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
source "$lab_directory/bootstrap/helpers.sh"
workspace=/home/student/report-156-010-03-01
# Runs on scout, the grading VM; it changes relay over SSH like the learner.
wait_for_vm relay
listen=$(on_vm relay 'sudo ss -Htlnp' | awk '/"python3"/ { print $4; exit }')
student_file "$workspace/report.txt" <<REPORT
listen=$listen
REPORT
on_vm relay 'sudo sed -i "s/^BIND=.*/BIND=0.0.0.0/" /etc/default/relay-status'
on_vm relay 'sudo systemctl restart relay-status'
port=${listen##*:}
for attempt in $(seq 1 30); do
  curl -fsS "http://10.10.56.20:$port/" >/dev/null 2>&1 && break
  sleep 1
done

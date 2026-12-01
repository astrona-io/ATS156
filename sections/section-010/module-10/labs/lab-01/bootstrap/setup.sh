#!/usr/bin/env bash
# Runs inside the lab VM from /opt/astrona-lab, as the astrona user.
# Builds the starting state of the lab.
set -euo pipefail
lab="ats-156-lab-010-01-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM %s\n' "$lab" >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
source "$lab_directory/bootstrap/helpers.sh"
workspace=/home/student/ports-156-010-01-01
state=/var/lib/astrona-lab/ports
# The lab service scout-telemetry: a new line in /etc/services with a TCP
# port that differs in every attempt and that no other service uses.
sudo sed -i '/^scout-telemetry[[:space:]]/d' /etc/services
telemetry_port=$((40000 + RANDOM % 9000))
while getent services "$telemetry_port/tcp" >/dev/null; do
  telemetry_port=$((40000 + RANDOM % 9000))
done
printf 'scout-telemetry\t%s/tcp\t\t\t# Lab service of %s\n' "$telemetry_port" "$lab" |
  sudo tee -a /etc/services >/dev/null
# One registered port from the netbase list, picked at random, for the
# learner to name. The accepted answers are its name and its aliases.
candidate_ports=(25 389 873 993 3306 5432 6379 9418)
unknown_port=${candidate_ports[RANDOM % ${#candidate_ports[@]}]}
read -r -a unknown_entry <<<"$(getent services "$unknown_port/tcp")"
unknown_names="${unknown_entry[0]} ${unknown_entry[*]:2}"
root_file "$state" 0600 <<STATE
telemetry=$telemetry_port
unknown=$unknown_port
names=${unknown_names% }
STATE
new_workspace "$workspace"
printf '%s/tcp\n' "$unknown_port" | student_file "$workspace/unknown-port.txt"
# Fail the start when the lab service or the port to name is missing.
[[ "$(getent services scout-telemetry)" == *" $telemetry_port/tcp"* ]]
[[ -n "${unknown_entry[0]}" ]]

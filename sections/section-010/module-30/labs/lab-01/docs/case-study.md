# Starting Environment

The lab has two Ubuntu 24.04 VMs on the lab network `10.10.56.0/24`. `scout` (`10.10.56.10`) is your workstation, and `ssh relay` opens a shell on `relay` (`10.10.56.20`) with no password. On `relay`, the systemd service `relay-status` runs `python3 -m http.server` and reads its bind address and port from `/etc/default/relay-status`. It listens on the loopback address only, on a port between 8000 and 8999 that differs in every attempt. The work folder `~/report-156-010-03-01` on `scout` is empty.

Report the address the service listens on, then make its status page reachable from `scout`.

# Make A Local-Only Service Reachable From Another Host

Two hosts share the lab network `10.10.56.0/24`: `scout` (`10.10.56.10`), where you work, and `relay` (`10.10.56.20`). On `relay`, the systemd service `relay-status` serves a status page, but `scout` cannot reach it. Your work folder on `scout` is `~/report-156-010-03-01`.

1. In `report.txt` in your work folder on `scout`, write the address and port that `relay-status` listens on at the start, as `listen=<address>:<port>`.
2. Make `scout` get the status page from `10.10.56.20` on the same port.
3. Keep the fix in the configuration of `relay-status`, so the service stays enabled, running and off the loopback address after a restart.

You are done when `astrona submit --watch` on `scout` shows every check passing. Keep the port of `relay-status`, do not run a second web server, and never stop `sshd` or block port 22 on either host.

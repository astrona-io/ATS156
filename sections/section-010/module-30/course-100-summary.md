# Summary

Every service that waits for clients owns a listening socket in the kernel. `sudo ss -tulpn` lists all of them: TCP sockets in the state `LISTEN`, UDP sockets in the state `UNCONN`, with the local address, the port and the program. The `Process` column needs `sudo` for services that run as other users. A filter such as `"sport = :8080"` keeps the list short and matches the port exactly.

The local address of a listening socket decides who can connect. `127.0.0.1` accepts connections from the same host only. `0.0.0.0` accepts them on every IPv4 address of the host, and one interface address accepts them on that address only. `*` covers every IPv4 and IPv6 address.

A service that answers on `127.0.0.1` but gives "Connection refused" on its network address is bound to loopback. To fix it, change the bind address in its configuration or in a systemd drop-in file, restart the service, and check the new socket with `ss -tln`. `systemctl revert` removes a drop-in file again. Bind a service to the network only when other hosts must reach it.

Key facts to remember:

- `sudo ss -tulpn` lists every listening socket with its program.
- `127.0.0.1` is local only; `0.0.0.0` is every IPv4 address.
- "Connection refused" from a reachable host means nothing listens on that address and port.
- A configuration change takes effect only after a restart.

<!-- astrona:playground:destroy -->

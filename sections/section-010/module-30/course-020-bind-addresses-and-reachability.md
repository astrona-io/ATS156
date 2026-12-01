# Bind Addresses And Reachability

A common report goes like this: "The service runs, `curl` on the server works, but nobody else can connect." Very often the service is bound to `127.0.0.1`. This page shows what each bind address means, how the problem looks from a client, and how to change the address of a systemd service and undo the change.

## What a bind address is

When a server creates its listening socket, it binds the socket to an IP address and a port. The bind address decides which packets the socket accepts. A packet must arrive on that address, and on that port, to reach the program.

- `127.0.0.1` is the loopback address. Only programs on the same host can reach it, because traffic to it never leaves the host.
- `0.0.0.0` means every IPv4 address of the host: loopback, the network card and every other interface.
- One interface address, such as `192.168.156.10`, accepts only packets sent to that address.
- `*` in `ss` output means every IPv4 and IPv6 address. A program shows it when it binds to the IPv6 address `::` and also accepts IPv4.

![Diagram: bridge-web bound to 127.0.0.1:8080 accepts only connections on loopback; bridge-api bound to 0.0.0.0:8081 accepts connections on loopback and on 192.168.156.10](images/bind-addresses.svg)

## See the difference from a client

The playground has a practice interface `lab0` with the address `192.168.156.10`. A connection to that address does not use loopback, so it behaves like a connection from another host on that network. First, fetch the page of `bridge-web` on the loopback address. `curl` sends an HTTP request and prints the answer; `-s` hides the progress bar:

```sh
curl -s http://127.0.0.1:8080/
```

```text
Bridge status: all systems normal
```

The service runs and answers. Now ask for the same port on the address of `lab0`. `-S` makes `curl` print errors even with `-s`:

```sh
curl -sS http://192.168.156.10:8080/
```

```text
curl: (7) Failed to connect to 192.168.156.10 port 8080 after 0 ms: Couldn't connect to server
```

The kernel found no socket for `192.168.156.10:8080`, because `bridge-web` listens on `127.0.0.1:8080` only. It answered the SYN with an RST. `nc` names the error more clearly. `-z` tells `nc` to only test the connection and send no data, and `-v` prints the result:

```sh
nc -zv 192.168.156.10 8080
```

```text
nc: connect to 192.168.156.10 port 8080 (tcp) failed: Connection refused
```

The same test on port 8081 succeeds, because `bridge-api` listens on `0.0.0.0`:

```sh
nc -zv 192.168.156.10 8081
```

```text
Connection to 192.168.156.10 8081 port [tcp/tproxy] succeeded!
```

`tproxy` is only the name of port 8081 in `/etc/services`; it says nothing about the program. From a client, "Connection refused" on a host that you can reach has two causes: nothing listens on the port, or the service listens on another address. `ss -tln` on the server tells you which one it is.

## Change the address of a service

`bridge-web` gets its address from the `--bind` option in the `ExecStart=` line of its systemd unit. Do not edit the unit file itself. `systemctl edit` creates a drop-in file, a small file that overrides single lines of the unit and that you can remove again:

```sh
sudo systemctl edit bridge-web
```

An editor opens. Add these three lines in the empty area near the top, above the comment lines:

```text
[Service]
ExecStart=
ExecStart=/usr/bin/python3 -m http.server 8080 --bind 0.0.0.0 --directory /srv/bridge-web
```

The empty `ExecStart=` clears the old command, and the next line sets the new one. Save and leave the editor. `systemctl edit` writes the file `/etc/systemd/system/bridge-web.service.d/override.conf` and reloads systemd. The running program still uses the old address until you restart the service:

```sh
sudo systemctl restart bridge-web
```

This change survives a reboot, because systemd reads the drop-in file every time it starts the service. Check the new socket:

```sh
ss -tln "sport = :8080"
```

```text
State  Recv-Q Send-Q Local Address:Port Peer Address:PortProcess
LISTEN 0      5            0.0.0.0:8080      0.0.0.0:*
```

The service now answers on the address of `lab0`:

```sh
curl -s http://192.168.156.10:8080/
```

```text
Bridge status: all systems normal
```

Many services read the address from a configuration file instead, such as `listen` in nginx or `bind` in Redis. The steps are the same: change the address, restart the service, then check with `ss -tln`.

## Undo the change

`systemctl revert` removes the drop-in files of a unit and brings back the original command. Restart the service to use it:

```sh
sudo systemctl revert bridge-web
sudo systemctl restart bridge-web
```

`ss -tln "sport = :8080"` shows `127.0.0.1:8080` again.

## Choose the address on purpose

Binding to `127.0.0.1` is not a bug in itself. It is the safe choice for a service that only local programs use, such as a database behind a web application on the same host. `systemd-resolved` listens on `127.0.0.53` for the same reason. Bind to `0.0.0.0` or to one interface address only when other hosts must connect, and then protect the port with a firewall where needed.

> [!NOTE]
> On Fedora and RHEL, `ss`, `systemctl edit` and `systemctl revert` work the same. `firewalld` runs by default there and blocks ports that are not allowed. A service on `0.0.0.0` can then still be unreachable from other hosts. Allow the port with `sudo firewall-cmd --add-port=8080/tcp`; this lasts until the next reload, and `--permanent` keeps it. A port that `firewalld` blocks usually gives a time-out or "No route to host", not "Connection refused".

> [!TIP]
> **Why this matters for Cloud Native:** a process inside a container that listens on `127.0.0.1` is unreachable through `docker run -p` or a Kubernetes Service, because that traffic arrives on the container's own network interface. Container images therefore make their servers listen on `0.0.0.0`.

You now know what the bind addresses `127.0.0.1`, `0.0.0.0`, one interface address and `*` mean. You can tell from a client that a service listens on the wrong address, change the address of a systemd service with a drop-in file, restart it and undo the change. The lab that follows asks you to do this across two hosts.

## Common pitfalls

> [!WARNING]
> - A working `curl http://127.0.0.1:...` on the server proves only that the service listens on loopback. Test from another address too.
> - Changing the configuration does nothing until you restart the service. Always check the result with `ss -tln`.
> - In a drop-in file, a second `ExecStart=` line without the empty `ExecStart=` before it fails: a normal service may have only one command.
> - Binding to `0.0.0.0` opens the service to every network the host is on. Do it only for services that other hosts must reach.

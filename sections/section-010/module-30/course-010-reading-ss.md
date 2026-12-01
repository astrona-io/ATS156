# Reading ss

Before you can fix a service that nobody can reach, you need to know three facts: does it listen at all, on which port, and on which address. Every one of these facts is in the kernel's socket table. `ss` (socket statistics) prints that table. This page reads its output column by column.

## List every listening socket

`ss` takes short options that you can join. `-t` shows TCP sockets and `-u` shows UDP sockets. `-l` keeps only the sockets that wait for traffic, `-p` adds the program that owns each socket, and `-n` prints numbers instead of names. `sudo` lets `ss` show the programs of every user:

```sh
sudo ss -tulpn
```

```text
Netid State  Recv-Q Send-Q Local Address:Port Peer Address:PortProcess
tcp   LISTEN 0      5            0.0.0.0:8081      0.0.0.0:*    users:(("python3",pid=3649,fd=3))
tcp   LISTEN 0      5          127.0.0.1:8080      0.0.0.0:*    users:(("python3",pid=3155,fd=3))
```

The output is shortened to the two web servers of the playground. Your VM also lists `sshd` on port 22, `systemd-resolved` on `127.0.0.53:53` and `127.0.0.54:53` (UDP and TCP) and the DHCP client on UDP port 68. The process IDs differ on your VM. `ss` only reads the socket table; it changes nothing.

## The columns

Read each line from left to right. Each column answers one question about the socket.

- `Netid` is the protocol: `tcp` or `udp`.
- `State` is `LISTEN` for a TCP server socket and `UNCONN` for a bound UDP socket.
- `Recv-Q` and `Send-Q` are queue sizes. On a listening socket, `Recv-Q` is the number of connections that wait for the program to accept them, and `Send-Q` is the largest number the kernel keeps (the backlog).
- `Local Address:Port` is the address and port the socket is bound to. This column decides who can connect.
- `Peer Address:Port` is the other end. On a listening socket it is `0.0.0.0:*` or `[::]:*`: any address and any port may connect.
- `Process` names the program, its process ID (`pid`) and its file descriptor (`fd`), the number the program uses for the socket.

Both web servers show `python3` as the program, because both are `python3 -m http.server`. The port tells them apart. To find which service owns a process ID, run `systemctl status <pid>`, for example `systemctl status 3155`.

## Why -p needs sudo

Run the same command without `sudo`:

```sh
ss -tulpn
```

```text
Netid State  Recv-Q Send-Q Local Address:Port Peer Address:PortProcess
tcp   LISTEN 0      5          127.0.0.1:8080      0.0.0.0:*
tcp   LISTEN 0      5            0.0.0.0:8081      0.0.0.0:*
```

The `Process` column is empty, and the order of the lines may change from one run to the next. The kernel shows which program owns a socket only to the owner of that program and to root. Both web servers run as system users, so `student` sees the sockets but not their programs. Use `sudo` whenever you need the `Process` column.

## Filter the output

On a busy host, the list is long. `ss` takes a filter after the options. `sport` is the source port, which for a server socket is the port it listens on:

```sh
ss -tln "sport = :8080"
```

```text
State  Recv-Q Send-Q Local Address:Port Peer Address:PortProcess
LISTEN 0      5          127.0.0.1:8080      0.0.0.0:*
```

The filter is easier to read than `grep`, and it matches the port exactly. A `grep 8080` would also match port 18080.

> [!NOTE]
> Older guides use `netstat -tulpn` from the net-tools package. It prints the same facts in other columns. Ubuntu 24.04 and Fedora no longer install net-tools by default; use `ss`. On Fedora and RHEL, `ss` is part of iproute and works the same.

> [!TIP]
> **Why this matters for Cloud Native:** `ss` works inside a container and in the network namespace of a Pod, for example through `kubectl debug`. When a Service has no working endpoints, `ss -tln` in the Pod shows whether the application listens on the `targetPort` at all.

You can now list every listening socket of a host with `sudo ss -tulpn`, read each column, and narrow the list with a filter. The column that matters most for reachability is `Local Address`: the address a socket is bound to decides which clients can connect.

## Common pitfalls

> [!WARNING]
> - `ss -tln` lists TCP only. Add `-u` to see UDP services such as DNS.
> - Without `sudo`, the `Process` column stays empty for the services of other users. An empty column does not mean that no program owns the socket.
> - Without `-n`, `ss` prints service names such as `http-alt` instead of `8080`, and a port search can miss them.
> - `Send-Q` on a listening socket is the backlog, not data that waits to be sent.

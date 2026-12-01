# Well-Known Ports

A client must know the port of a service before it can connect. Nobody types a port when they open a web page or log in with SSH, because these services use fixed, agreed port numbers. This page names the ports you meet every day, shows where Linux keeps the list of service names, and explains the three ranges of port numbers.

## Four ports to know by heart

A well-known port is a port number that the Internet Assigned Numbers Authority (IANA, the body that keeps the official lists of protocol numbers) reserves for one service. A client uses it by default, so the user never has to give it. Four of them appear in almost every network problem:

| Port | Service | Transport | Used for |
| --- | --- | --- | --- |
| 22 | SSH (Secure Shell) | TCP | remote login and file copy |
| 53 | DNS (Domain Name System) | UDP and TCP | turning names into IP addresses |
| 80 | HTTP (Hypertext Transfer Protocol) | TCP | web pages without encryption |
| 443 | HTTPS (HTTP over TLS) | TCP, and UDP for HTTP/3 | web pages with encryption |

When you type `https://bridge.example/` in a browser, the browser connects to port 443. When you run `ssh relay`, the client connects to port 22. A service can listen on another port; then the client must name it, as in `http://127.0.0.1:8080/` or `ssh -p 2222 relay`.

## The service list in /etc/services

Linux keeps a list of service names and their ports in the text file `/etc/services`. On Ubuntu it comes from the `netbase` package. Tools such as `ss` use it to print a name instead of a number. `grep -w` prints the lines that contain a whole word; here, four port and protocol pairs:

```sh
grep -w -e 22/tcp -e 53/udp -e 80/tcp -e 443/tcp /etc/services
```

```text
ssh		22/tcp				# SSH Remote Login Protocol
domain		53/udp
http		80/tcp		www		# WorldWideWeb HTTP
https		443/tcp				# http protocol over TLS/SSL
```

Each line has a service name, the port and protocol, optional other names (aliases, such as `www`), and a comment after `#`. DNS has the name `domain` in this file, not `dns`.

`getent services` reads the same list in a cleaner way, and it works in both directions. Give it a name and it prints the port; give it a port and protocol and it prints the name:

```sh
getent services https
```

```text
https                 443/tcp
```

```sh
getent services 5432/tcp
```

```text
postgresql            5432/tcp postgres
```

Port 5432 belongs to the PostgreSQL database; `postgres` is its alias. When a port is not in the list, `getent` prints nothing and exits with status 2. Both commands only read the file. The list is only a list of names: a port in `/etc/services` says nothing about whether a program listens on it.

## Three ranges of ports

IANA splits the 65536 port numbers into three ranges. Ports 0 to 1023 are the system ports, also called well-known ports, for the oldest and most common services. Ports 1024 to 49151 are the user ports, also called registered ports: a project can ask IANA to record one, such as 5432 for PostgreSQL. Ports 49152 to 65535 are the dynamic ports, which no service owns.

![Diagram: the port numbers 0 to 65535 split into system ports 0 to 1023, user ports 1024 to 49151 and dynamic ports 49152 to 65535; Linux picks client ports from 32768 to 60999](images/port-ranges.svg)

A client needs a source port too, and the kernel picks one for it: an ephemeral port, which lives only as long as the connection. Linux does not use the IANA dynamic range for this. It reads its own range from a kernel setting:

```sh
cat /proc/sys/net/ipv4/ip_local_port_range
```

```text
32768	60999
```

That is why the client port in `ss -tn` is a number such as `45998`. Avoid running a server on a port in this range: a client connection may already hold it.

## Ports below 1024 need extra rights

On Linux, only root (or a program with the capability `CAP_NET_BIND_SERVICE`, a single right that root can hand to a program) may listen on a port below 1024. The kernel setting that sets the limit is `net.ipv4.ip_unprivileged_port_start`:

```sh
sysctl net.ipv4.ip_unprivileged_port_start
```

```text
net.ipv4.ip_unprivileged_port_start = 1024
```

Try it as the normal user `student`. `nc -l 80` asks `nc` to listen on port 80:

```sh
nc -l 80
```

```text
nc: Permission denied
```

The same command with a port above 1023, such as `nc -l 8090`, works: `nc` waits for a client, and `ss -tln "sport = :8090"` shows a `LISTEN` line for `0.0.0.0:8090`. Stop it with Ctrl+C. Neither command changes the host; the listening socket closes when `nc` exits.

> [!NOTE]
> On Fedora and RHEL, `/etc/services` comes from the `setup` package and is much longer. The commands and the port ranges are the same. SELinux on Fedora and RHEL also labels ports, so a confined service such as `httpd` may only listen on the ports its policy allows; `semanage port -l` lists them.

> [!TIP]
> **Why this matters for Cloud Native:** container images often run as a non-root user, so a web server inside them listens on 8080 instead of 80. A Kubernetes Service can still offer port 80 to clients and send the traffic to `targetPort: 8080` in the Pod.

You now know the four ports that appear in almost every network problem, how to look up any other service in `/etc/services` with `getent services`, and how the port numbers split into ranges. You also know why a normal user cannot listen on port 80. The lab that follows asks you to use all of this.

## Common pitfalls

> [!WARNING]
> - DNS is called `domain` in `/etc/services`. `getent services dns` prints nothing.
> - `/etc/services` only maps names to numbers. It does not show which ports are open; `ss -tln` does.
> - `nc: Permission denied` on a port below 1024 is not a firewall problem. The kernel refuses the bind for a user without the right.
> - Some services have the same name for TCP and UDP. Add the protocol, such as `53/udp`, when you look up a port.

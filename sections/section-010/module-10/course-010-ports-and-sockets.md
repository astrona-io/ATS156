# Ports And Sockets

A host with one IP address can run an SSH server, a web server and a database at the same time. When a packet arrives, the host must decide which of these programs gets it. The IP address cannot help, because all three programs share it. This page shows the number that makes the choice: the port.

## What a port is

A port is a number from 0 to 65535 that names one service on a host. It is a 16-bit number in the header of every TCP and UDP packet. TCP and UDP are the two transport protocols: the layer that carries data between programs, on top of IP, which carries packets between hosts.

Each packet has two port numbers. The destination port names the service the packet is for. The source port names the program that sent it, so the answer can come back to that program. A web browser that talks to a web server sends its request to destination port 80 or 443, from a source port that the kernel picks.

## What a socket is

A program does not use a port directly. It asks the kernel for a socket: an endpoint for network traffic that the kernel creates for the program and that the program reads and writes like a file. A server binds its socket to an IP address and a port, then listens: it waits for clients. The pair of address and port is written with a colon, such as `127.0.0.1:8080`.

The playground runs an example web server, `bridge-web`, on `127.0.0.1:8080`. `ss` (socket statistics) lists the sockets of the host. `-t` shows TCP sockets, `-l` shows only listening sockets, and `-n` prints numbers instead of names. The filter `"sport = :8080"` keeps only the sockets with source port 8080:

```sh
ss -tln "sport = :8080"
```

```text
State  Recv-Q Send-Q Local Address:Port Peer Address:PortProcess
LISTEN 0      5          127.0.0.1:8080      0.0.0.0:*
```

Read the line from left to right. `LISTEN` is the state: the socket waits for clients. `Recv-Q` and `Send-Q` are queue sizes; for a listening socket, `Send-Q` is the backlog, the number of waiting connections the kernel keeps. `127.0.0.1:8080` is the local address and port the socket is bound to. `0.0.0.0:*` as the peer means that any client address and any client port may connect. `ss` only reads; it changes nothing.

![Diagram: one host with the IP address 127.0.0.1 runs sshd on port 22 and bridge-web on port 8080; the port in the packet header picks the program](images/ports-and-sockets.svg)

## A connection has four values

A listening socket waits. When a client connects, the kernel creates a new socket for that one connection. Open a connection with `nc` (netcat), a small tool that connects to a port and passes text through it. `nc 127.0.0.1 8080` connects to `bridge-web` and waits for you to type; leave it open.

In a second terminal, list the TCP connections that are open. Without `-l`, `ss` shows connected sockets:

```sh
ss -tn
```

```text
State Recv-Q Send-Q Local Address:Port  Peer Address:Port Process
ESTAB 0      0          127.0.0.1:45998    127.0.0.1:8080
ESTAB 0      0          127.0.0.1:8080     127.0.0.1:45998
```

There are two lines because both ends of the connection live on the same host. The first line is the client, `nc`: its local port is `45998`, a source port the kernel picked. The second line is the server side. `ESTAB` (established) means the connection is open and data can flow. The port the kernel picks is different every time, so your number is different.

The four values `127.0.0.1:45998` and `127.0.0.1:8080` name this one connection: source address, source port, destination address and destination port. Together they are called the 4-tuple. Many clients can connect to port 8080 at the same time, because each connection has a different source address or source port. On the playground, `ss -tn` also lists your own SSH connection to port 22.

Stop `nc` with Ctrl+C. The connection closes and its two `ESTAB` lines disappear; the listening socket of `bridge-web` stays.

> [!NOTE]
> On Fedora and RHEL, `ss` comes from the same iproute2 package and prints the same columns. Older guides use `netstat -tln` from the net-tools package; `ss` replaces it.

> [!TIP]
> **Why this matters for Cloud Native:** a container port such as `containerPort: 8080` in a Kubernetes Pod is the same idea: the program in the container binds a socket to port 8080, and `ss -tln` inside the container shows it.

You now know that a port is a 16-bit number that names a service, that a socket is the endpoint a program gets from the kernel, and that one connection is named by four values: two addresses and two ports. `ss -tln` lists listening sockets and `ss -tn` lists connections.

## Common pitfalls

> [!WARNING]
> - A port number alone does not name a connection. Many connections share the server port; the client port and address tell them apart.
> - Without `-n`, `ss` prints service names such as `http-alt` instead of `8080`. Use `-n` when you compare numbers.
> - Without `-l`, `ss -t` hides listening sockets. Without `-t`, `ss` lists every kind of socket, including local ones that are not on the network.

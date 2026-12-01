# The TCP Handshake

A web page, an SSH session and a database query all need every byte to arrive, in the right order, exactly once. IP alone cannot promise that: it may lose, repeat or reorder packets. TCP (Transmission Control Protocol) adds that promise on top of IP. To keep it, TCP first sets up a connection between the two programs. This page shows how a connection opens, carries data and closes, packet by packet.

## Watch the packets with tcpdump

`tcpdump` prints a short line for each packet that crosses an interface. It needs `sudo`, because it reads the raw traffic of the host. `-i lo` picks the loopback interface, which carries all traffic to `127.0.0.1`, and `-n` prints numbers instead of names. The filter `tcp port 9007` keeps only TCP packets to or from port 9007, where the playground runs `echo-service`.

Open two terminals on the playground. In the first one, start the capture:

```sh
sudo tcpdump -i lo -n tcp port 9007
```

```text
tcpdump: verbose output suppressed, use -v[v]... for full protocol decode
listening on lo, link-type EN10MB (Ethernet), snapshot length 262144 bytes
```

`tcpdump` now waits and prints each new packet. It only reads the traffic; it changes nothing.

## Open, use and close a connection

In the second terminal, send one line to the echo service with `nc` (netcat). `nc` opens a TCP connection, sends what it reads from its input and prints what it receives. `-N` tells `nc` to close its side of the connection when the input ends:

```sh
printf 'hello\n' | nc -N 127.0.0.1 9007
```

```text
hello
```

The echo service sent the line back. Now look at the first terminal. `tcpdump` printed ten packets (shortened here: the `options [...]` part of each line is left out):

```text
12:15:51.537080 IP 127.0.0.1.40998 > 127.0.0.1.9007: Flags [S], seq 1105039800, win 65495, length 0
12:15:51.537094 IP 127.0.0.1.9007 > 127.0.0.1.40998: Flags [S.], seq 3976796672, ack 1105039801, win 65483, length 0
12:15:51.537106 IP 127.0.0.1.40998 > 127.0.0.1.9007: Flags [.], ack 1, win 64, length 0
12:15:51.537152 IP 127.0.0.1.40998 > 127.0.0.1.9007: Flags [P.], seq 1:7, ack 1, win 64, length 6
12:15:51.537156 IP 127.0.0.1.9007 > 127.0.0.1.40998: Flags [.], ack 7, win 64, length 0
12:15:51.537162 IP 127.0.0.1.40998 > 127.0.0.1.9007: Flags [F.], seq 7, ack 1, win 64, length 0
12:15:51.540349 IP 127.0.0.1.9007 > 127.0.0.1.40998: Flags [P.], seq 1:7, ack 8, win 64, length 6
12:15:51.540357 IP 127.0.0.1.40998 > 127.0.0.1.9007: Flags [.], ack 7, win 64, length 0
12:15:51.540497 IP 127.0.0.1.9007 > 127.0.0.1.40998: Flags [F.], seq 7, ack 8, win 64, length 0
12:15:51.540503 IP 127.0.0.1.40998 > 127.0.0.1.9007: Flags [.], ack 8, win 64, length 0
```

Each line shows the time, the sender as `address.port`, the receiver, and the TCP flags in brackets. The client is `127.0.0.1.40998`: the kernel picked source port 40998. Your times, source port and sequence numbers will differ.

### The three-way handshake

The first three packets open the connection. They carry no data (`length 0`).

1. `[S]`: the client sends a SYN (synchronize) packet. It asks to open a connection and gives its first sequence number, here `1105039800`.
2. `[S.]`: the server answers with SYN-ACK. The `S` is its own SYN with its own sequence number; the dot is an ACK (acknowledgement), and `ack 1105039801` confirms the client's SYN.
3. `[.]`: the client sends an ACK for the server's SYN. The connection is now open on both sides.

After the handshake, `tcpdump` shows sequence numbers relative to the start, so `ack 1` means "the first byte". A sequence number counts the bytes a side has sent. It lets the receiver put the data in order and notice a missing piece.

![Diagram: the client sends SYN, the server answers SYN-ACK, the client sends ACK; data and its ACK follow; each side then sends FIN and gets an ACK](images/tcp-handshake.svg)

### Data and acknowledgements

The fourth packet carries the data: `[P.]` with `seq 1:7` and `length 6`, the six bytes of `hello` and the newline. `P` is PSH (push): it asks the receiver to hand the data to the program at once. The server confirms it with `ack 7`: "I have every byte before byte 7". If an ACK never comes, the sender sends the data again. That is how TCP makes sure that every byte arrives.

### Closing the connection

The rest of the lines close the connection. The client has no more input, so it sends `[F.]`, a FIN (finish): "I will send no more data". The server still sends its answer, `[P.]` with `length 6`, then its own `[F.]`. Each FIN gets an ACK. A TCP connection closes in both directions, one side at a time.

Stop `tcpdump` with Ctrl+C. It prints a count such as `10 packets captured`.

## The states of a connection

`ss` shows the state of each TCP socket. `-a` lists every socket, not only the listening ones. Run it right after the `nc` command, with a filter for port 9007:

```sh
ss -tan "( sport = :9007 or dport = :9007 )"
```

```text
State     Recv-Q Send-Q Local Address:Port  Peer Address:PortProcess
LISTEN    0      128        127.0.0.1:9007       0.0.0.0:*
TIME-WAIT 0      0          127.0.0.1:40998    127.0.0.1:9007
```

`LISTEN` is the socket of the echo service, which waits for the next client. `TIME-WAIT` is the closed connection on the client side. The side that sends the first FIN keeps the connection in `TIME-WAIT` for about one minute on Linux. The kernel uses that time to catch late packets of the old connection. The line then disappears by itself.

While a connection is open, both of its ends show `ESTAB` (established). A connection on one host shows two lines, one for each end:

```text
ESTAB 0      0          127.0.0.1:41006    127.0.0.1:9007
ESTAB 0      0          127.0.0.1:9007     127.0.0.1:41006
```

To see them yourself, connect with `nc 127.0.0.1 9007`, leave it open, and run the `ss` command in another terminal. Close `nc` with Ctrl+C.

## When nothing listens

Now connect to a port where no program listens. `-v` makes `nc` print what happens:

```sh
nc -v 127.0.0.1 9001
```

```text
nc: connect to 127.0.0.1 port 9001 (tcp) failed: Connection refused
```

`tcpdump -i lo -n tcp port 9001` shows why. The client sent its SYN, and the kernel of the server host answered at once with `[R.]`, an RST (reset):

```text
12:15:11.946128 IP 127.0.0.1.57550 > 127.0.0.1.9001: Flags [S], seq 2694020980, win 65495, options [mss 65495,sackOK,TS val 3827410692 ecr 0,nop,wscale 10], length 0
12:15:11.946135 IP 127.0.0.1.9001 > 127.0.0.1.57550: Flags [R.], seq 0, ack 2694020981, win 0, length 0
```

"Connection refused" always means this: the packet reached the host, but no socket listens on that address and port. It is a fast and clear answer. A firewall that drops packets gives no answer at all, and the client waits until it times out.

> [!NOTE]
> On Fedora and RHEL, `nc` is Nmap's netcat (the `nmap-ncat` package). It prints other messages, such as `Ncat: Connection refused.`, and closes on end of input without `-N`. `ss` and `tcpdump` work the same.

> [!TIP]
> **Why this matters for Cloud Native:** a Kubernetes readiness probe of type `tcpSocket` does exactly this handshake. The Pod counts as ready when the SYN gets a SYN-ACK, and a "Connection refused" keeps it out of its Service.

You can now read a TCP connection from its first packet to its last: the handshake with SYN, SYN-ACK and ACK, the data with its acknowledgements, and the close with a FIN from each side. You know the states `LISTEN`, `ESTAB` and `TIME-WAIT` in `ss`, and you know that "Connection refused" comes from an RST when nothing listens. TCP is not the only transport protocol, though, and not every service needs a connection.

## Common pitfalls

> [!WARNING]
> - `tcpdump` without `sudo` fails with `tcpdump: lo: You don't have permission to perform this capture on that device`.
> - Traffic to `127.0.0.1` crosses the interface `lo`. A capture on the network card shows none of it.
> - `TIME-WAIT` lines are normal and go away by themselves. They are not stuck connections.
> - Without `-N`, `nc` keeps the connection open after its input ends, and you must stop it with Ctrl+C.
> - "Connection refused" is not a firewall that drops packets. It means that the host answered and nothing listens on that port.

# UDP And When To Use It

A DNS lookup is one short question and one short answer. Setting up a TCP connection for it would cost three packets before the question even leaves, and two more round trips to close. UDP (User Datagram Protocol) skips all of that. This page sends UDP messages by hand, shows what happens when nobody listens, and compares UDP with TCP.

## Send a datagram

UDP sends datagrams: single messages that each travel on their own, with a source port, a destination port, a length and the data. There is no handshake, no sequence number and no acknowledgement. The sender does not know whether the datagram arrived.

The playground's `echo-service` also listens on UDP port `9007`. `-u` tells `nc` to use UDP instead of TCP, and `-w 1` makes it wait one second for an answer before it exits:

```sh
printf 'hello\n' | nc -u -w 1 127.0.0.1 9007
```

```text
hello
```

The service sent the datagram back. A capture with `sudo tcpdump -i lo -n "udp or icmp"` shows only two packets, one in each direction:

```text
12:15:38.761737 IP 127.0.0.1.57089 > 127.0.0.1.9007: UDP, length 6
12:15:38.761819 IP 127.0.0.1.9007 > 127.0.0.1.57089: UDP, length 6
```

The same exchange over TCP takes ten packets: three to open the connection, four for the data and its acknowledgements, and three more to close. Each line says `UDP` and the length of the data: six bytes, `hello` and the newline. There are no flags, because UDP has no connection to open or close. Your times and source port will differ.

## When nothing listens

Send the same datagram to port 9008, where nothing listens:

```sh
printf 'hello\n' | nc -u -w 1 127.0.0.1 9008
```

`nc` prints nothing and exits with status 0, as if all went well. The capture shows what really happened:

```text
12:15:39.765582 IP 127.0.0.1.48659 > 127.0.0.1.9008: UDP, length 6
12:15:39.765590 IP 127.0.0.1 > 127.0.0.1: ICMP 127.0.0.1 udp port 9008 unreachable, length 42
```

The kernel answered with an ICMP (Internet Control Message Protocol) "port unreachable" message. ICMP carries error reports between hosts. This message is the UDP version of the TCP reset. But a UDP sender does not have to wait for anything, so `nc` exited before the message mattered. A firewall may also drop the ICMP message, and then nothing comes back at all.

This is the key difference for troubleshooting: with UDP, silence does not mean success. To prove that a UDP service works, you need an answer from the service itself, or you look on the server.

## List the UDP sockets

`ss -u` shows UDP sockets, and `-t -u` together show both protocols. A UDP socket has no connection, so `ss` lists a bound UDP socket with the state `UNCONN` (unconnected) instead of `LISTEN`:

```sh
ss -tuln "sport = :9007"
```

```text
Netid State  Recv-Q Send-Q Local Address:Port Peer Address:PortProcess
udp   UNCONN 0      0          127.0.0.1:9007      0.0.0.0:*
tcp   LISTEN 0      128        127.0.0.1:9007      0.0.0.0:*
```

The new `Netid` column names the protocol. The two lines show that TCP port 9007 and UDP port 9007 are two different ports. A service may use one, the other or both. `ss` only reads; it changes nothing.

## TCP or UDP

TCP and UDP solve different problems. The diagram and the table below put them side by side.

![Diagram: TCP sends SYN, SYN-ACK and ACK before the data and confirms each piece; UDP sends one datagram and gets one answer, or an ICMP port unreachable message when nothing listens](images/tcp-vs-udp.svg)

| Property | TCP | UDP |
| --- | --- | --- |
| Connection | three-way handshake first | none |
| Delivery | every byte confirmed, lost data sent again | no confirmation |
| Order | bytes arrive in order | each datagram on its own |
| State in `ss` | `LISTEN`, `ESTAB`, `TIME-WAIT` | `UNCONN` |
| No listener | RST, "Connection refused" | ICMP port unreachable, often silent |
| Examples | SSH 22, HTTP 80, HTTPS 443 | DNS 53, DHCP 67 and 68, NTP 123 |

A service picks TCP when every byte matters and the data is larger than one packet: a web page, a file, a shell session. It picks UDP when the messages are small and fast answers matter more than a perfect record: a name lookup, a time update, a stream of measurements. A lost UDP datagram is simply sent again by the program, or skipped.

DNS uses both. A normal lookup is one UDP datagram each way. When an answer is too large for one datagram, or when a server copies a whole zone, DNS switches to TCP on the same port number:

```sh
getent services 53/udp
```

```text
domain                53/udp
```

> [!NOTE]
> On Fedora and RHEL, `ss` and `tcpdump` work the same. `nc` is Nmap's netcat (`nmap-ncat`); it also takes `-u` for UDP, and `--recv-only` or `-w` change when it exits.

> [!TIP]
> **Why this matters for cloud native:** a Kubernetes Service port has a `protocol` field, which is `TCP` unless you set `UDP`. The DNS Service of a cluster offers port 53 twice, once for each protocol, because Pods ask over UDP and switch to TCP for large answers.

You now know that UDP sends single datagrams with no connection and no confirmation, that a closed UDP port answers with an ICMP message that a client may never report, and that `ss -u` lists UDP sockets as `UNCONN`. You can also choose between TCP and UDP for a service and say why DNS uses both. The lab that follows asks you to find and use one service of each kind.

## Common pitfalls

> [!WARNING]
> - `nc -u` prints nothing and exits with status 0 even when nothing listens. No error is not proof that a datagram arrived.
> - TCP port 53 and UDP port 53 are different ports. `ss -tln` does not show UDP sockets; add `-u`.
> - A UDP socket shows `UNCONN`, not `LISTEN`. Search for `UNCONN` when you look for a UDP service.
> - Without `-w`, `nc -u` keeps waiting for more input or an answer, and you must stop it with Ctrl+C.

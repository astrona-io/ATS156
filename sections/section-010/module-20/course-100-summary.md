# Summary

TCP and UDP are the two transport protocols, and every port belongs to one of them. TCP (Transmission Control Protocol) sets up a connection before any data flows. The client sends SYN, the server answers SYN-ACK, and the client confirms with ACK. This exchange is the three-way handshake.

On an open TCP connection, sequence numbers count the bytes, and the receiver confirms them with ACKs. Lost data is sent again, and the bytes arrive in order. Each side closes its direction with a FIN. `ss -tan` shows the state of each connection: `LISTEN` for a server that waits, `ESTAB` for an open connection and `TIME-WAIT` for a connection that just closed. When nothing listens on a port, the host answers a SYN with an RST, and the client reports "Connection refused".

UDP (User Datagram Protocol) has no connection. It sends single datagrams with no handshake and no confirmation. When nothing listens, the host answers with an ICMP port unreachable message, but a client such as `nc -u` may never report it. Silence is therefore not proof that a UDP datagram arrived. `ss -uln` lists bound UDP sockets with the state `UNCONN`.

Services choose the protocol that fits their data. SSH, HTTP and HTTPS use TCP, because every byte matters. DNS, DHCP and NTP use UDP for short, fast messages, and DNS falls back to TCP for large answers.

Key facts to remember:

- Handshake: `[S]`, `[S.]`, `[.]` in `tcpdump`.
- RST (`[R.]`) means "Connection refused": the host is up, but nothing listens.
- TCP port 53 and UDP port 53 are two different ports.
- `ss -tan` shows TCP states; `ss -uan` shows UDP sockets.

<!-- astrona:playground:destroy -->

# Summary

An IP address names a host, and a port names one service on that host. A port is a 16-bit number from 0 to 65535 in the header of every TCP and UDP packet. The destination port picks the program that gets the packet, and the source port lets the answer find its way back to the sender.

A program uses the network through a socket, an endpoint that the kernel creates for it. A server binds its socket to an address and a port, such as `127.0.0.1:8080`, and listens. `ss -tln` lists the listening TCP sockets. Each connection gets its own socket and is named by four values: source address, source port, destination address and destination port. `ss -tn` lists the open connections.

Some ports are fixed by agreement. SSH uses 22, DNS uses 53 over UDP and TCP, HTTP uses 80 and HTTPS uses 443. `/etc/services` maps service names to ports, and `getent services` looks up a name or a port in it. The file is only a list of names; it does not show which ports are open.

IANA splits the ports into system ports (0 to 1023), user ports (1024 to 49151) and dynamic ports (49152 to 65535). Linux picks the source ports of clients from 32768 to 60999. Only root, or a program with `CAP_NET_BIND_SERVICE`, may listen on a port below 1024; a normal user gets `Permission denied`.

Key facts to remember:

- Port: a 16-bit number that names a service. Socket: the endpoint a program gets from the kernel.
- A connection is named by source address, source port, destination address and destination port.
- 22 SSH, 53 DNS, 80 HTTP, 443 HTTPS.
- `getent services <name>` or `getent services <port>/<protocol>` looks up `/etc/services`.
- Listening below port 1024 needs root on Linux.

<!-- astrona:playground:destroy -->

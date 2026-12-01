# Ports, TCP And UDP

An IP address brings a packet to the right host. But a host runs many programs at once: an SSH server, a web server, a DNS resolver. Something must say which program the packet is for. That is the job of the port number and of the transport layer. This section explains both, and it is the base for every "connection refused" and "it works on the server but not from my laptop" problem you will meet later.

The section starts with ports. You learn what a port and a socket are, which port numbers belong to well-known services such as SSH, DNS and HTTPS, and where Linux keeps the list of service names. You also see why ports below 1024 are special.

Next, you compare the two transport protocols. TCP opens a connection with a three-way handshake and delivers data in order. UDP sends single messages with no connection at all. You watch both with `ss`, `nc` and `tcpdump`, and you learn when each one is the right choice.

Last, you look at the services that listen on a host. `ss -tulpn` lists every listening socket with its address, port and program. You learn why a service that listens on `127.0.0.1` cannot be reached from another host, and how to make it listen on the network instead.

## What you will learn

When you finish this section, you will be able to:

- Explain what a port and a socket are, and read the four values that name a TCP connection.
- Name the well-known ports of SSH, DNS, HTTP and HTTPS, and look up any service in `/etc/services`.
- Describe the TCP three-way handshake and the states that `ss` shows for a connection.
- Explain how UDP differs from TCP, and say when each one is used.
- List the listening services of a host with `ss -tulpn`, and test a port with `nc`.
- Tell a service bound to `127.0.0.1` from one bound to `0.0.0.0`, and change the bind address so another host can reach it.

# Ports And Sockets

An IP address names a host, but a host runs many programs that use the network at the same time. A port number tells the host which of those programs a packet is for. This module explains ports and sockets, the port numbers of the most common services, and where Linux keeps the names that belong to each number.

You use three commands: `ss` to list the sockets of the host, `getent services` to look up a service name or a port, and `nc` (netcat) to open a connection or to listen on a port yourself.

## What you will learn

After this module, you can:

- explain what a port is and why a host needs port numbers;
- explain what a socket is and read the four values that name a TCP connection;
- list the listening TCP sockets of a host with `ss -tln`;
- name the well-known ports of SSH, DNS, HTTP and HTTPS;
- look up a service name or a port number in `/etc/services` with `getent services`;
- explain the three port ranges and why ports below 1024 need extra rights on Linux.

## How the module is laid out

You start with **Ports And Sockets**, which explains port numbers and sockets and reads them with `ss`. **Well-Known Ports** names the ports of the common services, looks them up in `/etc/services`, and explains the port ranges. A graded lab follows: you write down the ports of common services and look up two more on the VM.

## Before you start

You should know that every host on a network has an IP address, and that `127.0.0.1` is the loopback address: traffic to it never leaves the host. Reading the sockets and the service list needs no special rights.

## Your playground

Your playground is a small Ubuntu 24.04 virtual machine with `ss`, `nc` and `tcpdump` installed. It runs one example web server, `bridge-web`, which answers on `127.0.0.1` port `8080` with one line of text.

Start your playground now and keep it running while you read:

<!-- astrona:playground -->

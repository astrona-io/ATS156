# TCP And UDP

Every port belongs to one of two transport protocols. TCP (Transmission Control Protocol) sets up a connection first and makes sure every byte arrives in order. UDP (User Datagram Protocol) sends single messages with no connection and no promise of delivery. This module shows both protocols at work, packet by packet, and explains when a service uses which one.

You use three commands: `nc` (netcat) to talk TCP and UDP by hand, `ss` to list the sockets and the state of each TCP connection, and `tcpdump` to print the packets that cross an interface.

## What you will learn

After this module, you can:

- describe the TCP three-way handshake and find its packets in `tcpdump` output;
- name the TCP states `LISTEN`, `ESTAB` and `TIME-WAIT` and find them with `ss -tan`;
- explain what "Connection refused" means and which packet causes it;
- send and receive UDP datagrams with `nc -u`;
- explain why a UDP client often gets no error when nothing listens;
- choose between TCP and UDP for a service, and name services that use each.

## How the module is laid out

You start with **The TCP Handshake**, which opens, uses and closes a TCP connection while `tcpdump` prints each packet. **UDP And When To Use It** sends datagrams, shows what happens when nobody listens, and compares the two protocols. A graded lab follows: you find a TCP service and a UDP service on the VM and talk to both.

## Before you start

You should know that a port is a number that names one service on a host, and that `ss -tln` lists the listening TCP sockets. Watching packets with `tcpdump` needs `sudo`; every other command runs as a normal user.

## Your playground

Your playground is a small Ubuntu 24.04 virtual machine with `ss`, `nc` and `tcpdump` installed. It runs two example services on the address `127.0.0.1`: `bridge-web`, a web server on TCP port `8080`, and `echo-service`, which listens on TCP port `9007` and UDP port `9007` and sends back what it receives.

Start your playground now and keep it running while you read:

<!-- astrona:playground -->

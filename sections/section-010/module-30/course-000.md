# Listening Services

A service that runs is not always a service that other hosts can reach. The address a program listens on decides who may connect to it. This module shows how to list every listening socket of a host with `ss`, how to read its address column, and how to make a service that only answers locally answer on the network.

You use `ss` to list the listening sockets and their programs, `curl` and `nc` (netcat) to test a port from a client, and `systemctl` to change and restart a service.

## What you will learn

After this module, you can:

- list every listening TCP and UDP socket of a host, with its program, using `sudo ss -tulpn`;
- read the columns of `ss` output and explain why `-p` needs `sudo`;
- explain the difference between the bind addresses `127.0.0.1`, `0.0.0.0`, one interface address and `*`;
- tell from a client whether a port is closed or the service only listens on loopback;
- change the address a systemd service listens on, and undo the change.

## How the module is laid out

You start with **Reading ss**, which lists the listening sockets of the host and reads every column. **Bind Addresses And Reachability** tests a local-only service from another address and makes it answer on the network. A graded lab follows with two VMs: a service on one host only answers locally, and you make it reachable from the other host.

## Before you start

You should know that a port is a number that names one service on a host, that TCP needs a connection and UDP does not, and that `127.0.0.1` is the loopback address: traffic to it never leaves the host. Listing the programs behind sockets and restarting a service need `sudo`.

## Your playground

Your playground is a small Ubuntu 24.04 virtual machine with `ss`, `nc` and `curl` installed. Besides the loopback interface and the network card, it has a practice interface `lab0` with the address `192.168.156.10/24`. Two example web servers run as systemd services: `bridge-web` on `127.0.0.1:8080` and `bridge-api` on `0.0.0.0:8081`.

Start your playground now and keep it running while you read:

<!-- astrona:playground -->

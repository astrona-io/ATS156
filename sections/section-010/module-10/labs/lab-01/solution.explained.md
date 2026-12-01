---
title: Why Each Step Works
order: 1
summary: Where the port numbers come from, what getent reads and what the checks compare.
---

# Why Each Step Works

This page explains where each value of the solution comes from and what each check compares. Read it after you finished the lab, or when a check stays red and you want to know why.

## The well-known ports

A port is a number from 0 to 65535 that names one service on a host. IANA (the Internet Assigned Numbers Authority) keeps the official list of port numbers. Ports 0 to 1023 are the well-known ports. SSH uses 22, DNS uses 53, HTTP uses 80 and HTTPS uses 443. The `well-known` check compares your four lines with these fixed numbers.

## The service list

Ubuntu keeps a copy of the common entries of the IANA list in `/etc/services`. The netbase package installs that file. Each line holds a name, a port with its protocol and, after that, optional aliases. `getent services <name>` reads that list through the same library calls that programs use, so it prints the entry that a program would see.

The lab added one line for `scout-telemetry`, with a port that differs in every attempt. The `service-lookup` check reads the port that the lab chose and compares it with your `telemetry=` line.

## A lookup by port

`getent services` also takes a port and a protocol, such as `5432/tcp`. It then prints the line of that port. The first word is the official name, and the words after the port are aliases. For example, `postgresql` has the alias `postgres`. The `port-name` check accepts the name and every alias, without regard to upper or lower case.

## Why nothing else changes

`getent` only reads the service list. It does not open a port or start a service. A name in `/etc/services` says only which service usually uses a port. It does not prove that the service runs on the host.

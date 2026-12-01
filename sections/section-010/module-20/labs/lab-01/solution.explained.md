---
title: Why Each Step Works
order: 1
summary: How ss ties a port to a program, what beacon and telemetry do on the wire, and what the checks compare.
---

# Why Each Step Works

This page explains what each command of the solution does and what each check compares. Read it after you finished the lab, or when a check stays red and you want to know why.

## Finding the ports

`ss -tulpn` lists TCP (`-t`) and UDP (`-u`) sockets that wait for traffic (`-l`), with numbers (`-n`) and the program that owns each socket (`-p`). Both services run as a system user that systemd creates for them, not as `student`. The kernel shows the owner of another user's socket only to root, so `-p` needs `sudo`.

The `tcp-port` and `udp-port` checks read the ports that the lab chose for this attempt and compare them with your `tcp=` and `udp=` lines. Both services listen on `127.0.0.1` only, so only programs on the same VM can reach them.

## Reading the code

`beacon` is a small TCP server. For each client, the kernel completes the three-way handshake. `beacon` then sends one line and closes the connection. `nc` prints the line and exits when the server closes. The code in that line is stored in a file that only root can read, so talking to the service is the only way for `student` to learn it. The `beacon-code` check compares your `code=` line with that file, without regard to upper or lower case.

## Sending the datagram

`telemetry` is a small UDP server. It writes the text of each datagram to its log file and sends back `ack:` and the text. UDP has no connection and no acknowledgement of its own, so this answer is the only sign that the datagram arrived. The `udp-message` check reads the log file and passes when one line is exactly `scout online`.

## Why the values change

The lab picks new ports and a new code in every attempt. A report copied from another attempt or from this walkthrough fails, because the checks compare it with the services on your VM.

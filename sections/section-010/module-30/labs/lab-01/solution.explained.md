---
title: Why Each Step Works
order: 1
summary: Why scout gets Connection refused, how the bind address moves to the network, and what each check compares.
---

# Why Each Step Works

This page explains what each command of the solution does and what each check compares. Read it after you finished the lab, or when a check stays red and you want to know why.

## Why scout cannot connect

`relay-status` runs `python3 -m http.server` with the option `--bind 127.0.0.1`. Its listening socket accepts only packets sent to the loopback address of `relay`. A packet from `scout` arrives on `10.10.56.20`, so the kernel of `relay` finds no socket for it and answers the SYN with an RST. `curl` reports "Couldn't connect to server", and `nc -zv` reports "Connection refused". The network itself works, which `ssh relay` proves.

The `listen-address` check reads the port that the lab chose and passes when your `listen=` line is `127.0.0.1` and that port.

## Where the address comes from

The unit file of `relay-status` reads two variables from `/etc/default/relay-status` through `EnvironmentFile=`, and systemd puts them into the `ExecStart=` command. Changing `BIND=` changes the address. systemd reads the file only when it starts the service, so the restart is part of the fix. The change survives a reboot, because the file stays on disk.

`0.0.0.0` makes the service listen on every IPv4 address of `relay`. `10.10.56.20` would also work, and it keeps the page off every other network of the host.

## What the checks compare

The `remote-reachable` check runs on `scout`. It fetches `http://10.10.56.20:<port>/` with `curl` and passes when the answer is the status page. The `config-fixed` check connects to `relay` over SSH. It passes when `relay-status` is enabled and active, and when the main process of the service listens on the original port on an address that is not loopback. A second web server started by hand does not pass, because it is not the process of `relay-status`.

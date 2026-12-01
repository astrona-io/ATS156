---
title: Common Mistakes
order: 2
summary: The mistakes that keep a check red in this lab, and how to fix each one.
---

# Common Mistakes

Each mistake below keeps one check red. The fix is always one or two commands.

## The port checks stay red

You may have written the port of another socket, such as `22` of `sshd` or `53` of `systemd-resolved`. Run `ss` with `sudo` so the `Process` column names each program:

```sh
sudo ss -tulpn
```

Write only the number after the last colon of the local address, such as `tcp=6417`, not `127.0.0.1:6417`.

## nc prints nothing for beacon

You may have connected to the UDP port, or added `-u`. `beacon` speaks TCP. Use the TCP port and no `-u`:

```sh
nc 127.0.0.1 6417 </dev/null
```

## The code check stays red

You may have written the whole line, `beacon code 7f3a9c21`. Write only the last word, the code, such as `code=7f3a9c21`.

## The datagram check stays red

You may have sent the text over TCP, to the TCP port, or with other words. `nc` without `-u` gets "Connection refused" from a UDP-only port, and the log stays empty. Send exactly `scout online` with `-u` to the UDP port, and wait for the `ack:` line:

```sh
echo "scout online" | nc -u -w 1 127.0.0.1 5281
```

## A line has the wrong form

Each line needs the key, an equals sign and the value, such as `udp=5281`, with no quotes. Lines in another form are ignored. Print the file with `cat report.txt` and fix it with `nano report.txt`.

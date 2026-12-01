---
title: Common Mistakes
order: 2
summary: The mistakes that keep a check red in this lab, and how to fix each one.
---

# Common Mistakes

Each mistake below keeps one check red. The fix is always one or two commands.

## The listen check stays red

You may have written the port alone, `0.0.0.0`, or the address after your fix. The line needs the address and port from the start, such as `listen=127.0.0.1:8080`. You may also have written `report.txt` on `relay`. The check reads the file on `scout` only; run `hostname` to see where you are.

## scout still gets Connection refused

You may have changed `/etc/default/relay-status` without a restart. On `relay`, restart the service and check the socket:

```sh
sudo systemctl restart relay-status
sudo ss -tlpn
```

The `python3` line must show `0.0.0.0` or `10.10.56.20`, not `127.0.0.1`.

## The service does not start after the change

You may have broken the `BIND=` line, for example with a typo in the address or an address that `relay` does not have. Read the error on `relay`:

```sh
systemctl status relay-status
```

Fix the line in `sudo nano /etc/default/relay-status` and restart the service.

## The configuration check stays red

You may have stopped or disabled the service, changed the port, or started a second web server by hand. The check looks at the process of `relay-status` itself. Stop any web server you started, keep `PORT=` as it was, and run on `relay`:

```sh
sudo systemctl enable --now relay-status
```

## ssh relay asks for a password or fails

You may have run `ssh relay` on `relay` itself. Run `exit` until the prompt shows `scout`, then connect again.

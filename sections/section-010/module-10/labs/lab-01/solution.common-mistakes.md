---
title: Common Mistakes
order: 2
summary: The mistakes that keep a check red in this lab, and how to fix each one.
---

# Common Mistakes

Each mistake below keeps one check red. The fix is always one or two commands.

## The well-known check stays red

You may have written the port of DNS as a name, or looked up `dns` and found nothing. In `/etc/services` the entry for DNS has the name `domain`:

```sh
getent services domain
```

Write the number only, such as `dns=53`.

## The telemetry check stays red

You may have written the protocol with the port, such as `telemetry=47312/tcp`, or copied the value of the walkthrough. Look up your own entry and write only the number before `/tcp`:

```sh
getent services scout-telemetry
```

## The service check stays red

You may have written the port instead of the name, or guessed the name of the service. Look up the port in `unknown-port.txt` and copy the first word of the line:

```sh
getent services "$(cat unknown-port.txt)"
```

## A line has the wrong form

Each line needs the key, an equals sign and the value, such as `ssh=22`, with no quotes. Lines in another form are ignored. Print the file with `cat ports.txt` and fix it with `nano ports.txt`.

## ports.txt is in the wrong folder

The checks read `ports.txt` in `~/ports-156-010-01-01` only. Run `pwd` before you open the editor, and move into the work folder with `cd ~/ports-156-010-01-01`.

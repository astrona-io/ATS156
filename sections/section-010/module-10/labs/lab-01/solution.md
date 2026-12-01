# Look Up Port Numbers And Service Names — Solution

You solve this lab with `getent services`, `cat` and a text editor. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check passes as you finish its task.

The port of `scout-telemetry` and the port in `unknown-port.txt` are different in every attempt. This walkthrough shows the values `47312` and `5432`; use the values your VM prints.

## Step 1: look at the starting state

Move into the work folder and list it:

```sh
cd ~/ports-156-010-01-01
ls
```

```text
unknown-port.txt
```

The folder holds only `unknown-port.txt`. There is no `ports.txt` yet.

## Step 2: write the well-known ports (check `well-known`)

The service list `/etc/services` names the well-known ports. Look up the entry for SSH:

```sh
getent services ssh
```

```text
ssh                   22/tcp
```

The entry for DNS has the name `domain`, and HTTPS has the name `https`. Look them up the same way if you are not sure. Open `ports.txt` in `nano` with `nano ports.txt` and add these lines:

```text
ssh=22
dns=53
http=80
https=443
```

Save with Ctrl+O and Enter, and leave `nano` with Ctrl+X.

## Step 3: find the port of scout-telemetry (check `service-lookup`)

Look up the lab service by its name:

```sh
getent services scout-telemetry
```

```text
scout-telemetry       47312/tcp
```

The number before `/tcp` is the port. Open `ports.txt` in `nano` again and add one line with your value:

```text
telemetry=47312
```

## Step 4: name the unknown port (check `port-name`)

Print the port in `unknown-port.txt`:

```sh
cat unknown-port.txt
```

```text
5432/tcp
```

Look up the service of that port. `getent` also accepts a port and a protocol:

```sh
getent services 5432/tcp
```

```text
postgresql            5432/tcp postgres
```

The first word is the name of the service. The words after the port are aliases, which the check also accepts. Open `ports.txt` in `nano` and add one line with your value:

```text
service=postgresql
```

Print the file to check it:

```sh
cat ports.txt
```

```text
ssh=22
dns=53
http=80
https=443
telemetry=47312
service=postgresql
```

## Step 5: submit

When `astrona submit --watch` shows every check passing, stop it with Ctrl+C and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

This lab changes nothing but `ports.txt`. To start over, delete it with `rm ports.txt`.

## Common pitfalls

> [!WARNING]
> - The name of the DNS entry in `/etc/services` is `domain`, not `dns`. `getent services dns` prints nothing.
> - Write the port number alone. A value such as `47312/tcp` does not match the check.
> - Do not copy the values of this walkthrough. Your VM has its own port for `scout-telemetry` and its own port in `unknown-port.txt`.

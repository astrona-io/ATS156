# Make A Local-Only Service Reachable From Another Host — Solution

You solve this lab with `curl`, `ssh`, `ss`, `systemctl` and a text editor. Keep `astrona submit --watch` running in a second terminal on `scout`: it grades the lab again and again while you work and records nothing. Each check passes as you finish its task.

The port of `relay-status` is different in every attempt. This walkthrough shows the port `8080`; use the value your VM prints.

## Step 1: look at the starting state

On `scout`, move into the work folder. You do not know the port yet, so open a shell on `relay`:

```sh
cd ~/report-156-010-03-01
ssh relay
```

The prompt now shows `relay`. List the listening TCP sockets with their programs:

```sh
sudo ss -tlpn
```

```text
State  Recv-Q Send-Q Local Address:Port Peer Address:PortProcess
LISTEN 0      5          127.0.0.1:8080      0.0.0.0:*    users:(("python3",pid=3721,fd=3))
```

The output is shortened to the `python3` line of `relay-status`. `relay` also lists `sshd` on port 22 and `systemd-resolved` on port 53. Check the page locally:

```sh
curl -s http://127.0.0.1:8080/
```

```text
Relay status: online
```

The service runs, but only on the loopback address.

## Step 2: write the listen address (check `listen-address`)

Leave `relay` with `exit`; the prompt shows `scout` again. Open `report.txt` in `nano` with `nano report.txt` and add one line with your port:

```text
listen=127.0.0.1:8080
```

Save with Ctrl+O and Enter, and leave `nano` with Ctrl+X. Then confirm the problem from `scout`:

```sh
curl -sS http://10.10.56.20:8080/
```

```text
curl: (7) Failed to connect to 10.10.56.20 port 8080 after 0 ms: Couldn't connect to server
```

## Step 3: change the bind address on relay (checks `config-fixed` and `remote-reachable`)

Open a shell on `relay` again with `ssh relay`, and print the unit of the service:

```sh
systemctl cat relay-status
```

The `ExecStart=` line uses `${BIND}` and `${PORT}`, and the line `EnvironmentFile=/etc/default/relay-status` names the file that sets them. Open that file in `nano` with `sudo nano /etc/default/relay-status`. Change the `BIND=` line, and leave `PORT=` as it is:

```text
BIND=0.0.0.0
```

The change takes effect when the service starts again. Restart it:

```sh
sudo systemctl restart relay-status
```

Check the new socket:

```sh
sudo ss -tlpn "sport = :8080"
```

```text
State  Recv-Q Send-Q Local Address:Port Peer Address:PortProcess
LISTEN 0      5            0.0.0.0:8080      0.0.0.0:*    users:(("python3",pid=3752,fd=3))
```

The service now listens on every IPv4 address of `relay`. Leave `relay` with `exit`.

## Step 4: test from scout (check `remote-reachable`)

On `scout`, fetch the page again:

```sh
curl -s http://10.10.56.20:8080/
```

```text
Relay status: online
```

## Step 5: submit

When `astrona submit --watch` shows every check passing, stop it with Ctrl+C and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

To undo step 3, set `BIND=127.0.0.1` again in `/etc/default/relay-status` on `relay` and restart `relay-status`.

## Common pitfalls

> [!WARNING]
> - Editing `/etc/default/relay-status` changes nothing until you restart `relay-status`.
> - Run `curl` for the final test on `scout`, not on `relay`. On `relay`, the loopback address always works.
> - Do not change `PORT=`. The checks expect the port that the service had at the start.
> - Never stop `sshd` on `relay`. `scout` and the checks reach `relay` over SSH on port 22.

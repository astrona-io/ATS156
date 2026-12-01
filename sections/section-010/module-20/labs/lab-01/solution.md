# Find And Use A TCP Service And A UDP Service — Solution

You solve this lab with `ss`, `nc` and a text editor. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check passes as you finish its task.

The two ports and the code are different in every attempt. This walkthrough shows the TCP port `6417`, the UDP port `5281` and the code `7f3a9c21`; use the values your VM prints.

## Step 1: look at the starting state

Move into the work folder and list the listening TCP and UDP sockets with the programs that own them. `-p` needs `sudo` to show programs of other users:

```sh
cd ~/report-156-010-02-01
sudo ss -tulpn
```

```text
Netid State  Recv-Q Send-Q Local Address:Port Peer Address:PortProcess
udp   UNCONN 0      0          127.0.0.1:5281      0.0.0.0:*    users:(("telemetry",pid=3865,fd=3))
tcp   LISTEN 0      128        127.0.0.1:6417      0.0.0.0:*    users:(("beacon",pid=3864,fd=3))
```

The output is shortened: your VM also lists `sshd` on port 22, `systemd-resolved` on port 53 and the DHCP client on UDP port 68. The process IDs differ on your VM.

## Step 2: write the TCP port (check `tcp-port`)

The `tcp` line with `users:(("beacon",...))` belongs to `beacon`. Its port follows the colon in the local address: `6417`. Open `report.txt` in `nano` with `nano report.txt` and add one line with your value:

```text
tcp=6417
```

Save with Ctrl+O and Enter, and leave `nano` with Ctrl+X.

## Step 3: write the UDP port (check `udp-port`)

The `udp` line with `users:(("telemetry",...))` belongs to `telemetry`. A UDP socket shows the state `UNCONN`. Open `report.txt` in `nano` and add one line with your value:

```text
udp=5281
```

## Step 4: read the code from beacon (check `beacon-code`)

Connect to `beacon` with `nc`. `</dev/null` gives `nc` an empty input, so it only reads:

```sh
nc 127.0.0.1 6417 </dev/null
```

```text
beacon code 7f3a9c21
```

`beacon` sends its line and closes the connection. Open `report.txt` in `nano` and add the code:

```text
code=7f3a9c21
```

Print the file to check it:

```sh
cat report.txt
```

```text
tcp=6417
udp=5281
code=7f3a9c21
```

## Step 5: send the datagram (check `udp-message`)

Send the text with `nc -u`. `-w 1` makes `nc` wait one second for an answer:

```sh
echo "scout online" | nc -u -w 1 127.0.0.1 5281
```

```text
ack: scout online
```

`telemetry` logged the datagram and answered. The answer proves that it arrived: UDP itself gives no confirmation.

## Step 6: submit

When `astrona submit --watch` shows every check passing, stop it with Ctrl+C and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

This lab changes only `report.txt` and the log of `telemetry`. To start the report over, delete it with `rm report.txt`.

## Common pitfalls

> [!WARNING]
> - Without `sudo`, `ss -tulpn` shows no programs in the `Process` column, and you cannot tell the services apart.
> - `ss -tln` lists TCP sockets only. Add `-u` to see the UDP port of `telemetry`.
> - Without `-u`, `nc` talks TCP. A TCP connection to the UDP port fails with "Connection refused".
> - Do not copy the values of this walkthrough. Your VM has its own ports and its own code.

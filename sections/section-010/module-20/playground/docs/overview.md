# Guided Practice: TCP And UDP

This is a playground, not a lab. Nothing is graded. Use it to follow the commands on the module pages and to watch TCP and UDP packets with your own eyes.

## Starting state

The virtual machine runs Ubuntu 24.04 with `ss`, `nc` and `tcpdump` installed. You are logged in as the user `student`, who can use `sudo`. Two example services run on the address `127.0.0.1`:

| Service | Port | Transport | What it does |
| --- | --- | --- | --- |
| `bridge-web` | `8080` | TCP | answers with one line of text |
| `echo-service` | `9007` | TCP and UDP | sends back what it receives |

## Suggested exercises

1. Run `sudo tcpdump -i lo -n tcp port 9000` in one terminal. In a second terminal, start a server with `nc -l 127.0.0.1 9000`, and in a third one connect with `nc 127.0.0.1 9000`. Find the `[S]`, `[S.]` and `[.]` lines of the handshake.
2. While the two `nc` programs are connected, run `ss -tan "( sport = :9000 or dport = :9000 )"` and find the `ESTAB` lines.
3. Send one line to the echo service and close at once with `printf 'hello\n' | nc -N 127.0.0.1 9007`, then run `ss -tan "( sport = :9007 or dport = :9007 )"` and find `TIME-WAIT`.
4. Connect to a port where nothing listens with `nc -v 127.0.0.1 9001` and read the error. Find the `[R.]` line in tcpdump.
5. Run `sudo tcpdump -i lo -n "udp or icmp"`, then send a datagram with `printf 'hello\n' | nc -u -w 1 127.0.0.1 9007`. Send the same to port 9008 and find the ICMP line.
6. List the TCP and UDP sockets of `echo-service` with `ss -tuln "sport = :9007"`.

Stop each `tcpdump` and each `nc -l` with Ctrl+C. Nothing you do here can break a lab. If you want a fresh start, end the playground and start it again.

# Guided Practice: Listening Services

This is a playground, not a lab. Nothing is graded. Use it to follow the commands on the module pages and to change the address a service listens on without risk.

## Starting state

The virtual machine runs Ubuntu 24.04 with `ss`, `nc` and `curl` installed. You are logged in as the user `student`, who can use `sudo`. Besides the loopback interface and the network card, the machine has a practice interface `lab0` with the address `192.168.156.10/24`. Two example web servers run as systemd services:

| Service | Listens on | Answers with |
| --- | --- | --- |
| `bridge-web` | `127.0.0.1:8080` | `Bridge status: all systems normal` |
| `bridge-api` | `0.0.0.0:8081` | `Bridge API: ready` |

## Suggested exercises

1. List every listening TCP and UDP socket with `sudo ss -tulpn` and find the two web servers, `sshd` and `systemd-resolved`.
2. Run the same command without `sudo` and compare the `Process` column.
3. Fetch both pages on `127.0.0.1` with `curl`, then on `192.168.156.10`. Which one fails, and with which error?
4. Test both ports on `192.168.156.10` with `nc -zv`.
5. Make `bridge-web` listen on every address. Run `sudo systemctl edit bridge-web` and put these three lines in the editor: `[Service]`, `ExecStart=` and `ExecStart=/usr/bin/python3 -m http.server 8080 --bind 0.0.0.0 --directory /srv/bridge-web`. Save, then run `sudo systemctl restart bridge-web`. Check it with `ss -tln` and `curl http://192.168.156.10:8080/`.
6. Undo the change with `sudo systemctl revert bridge-web`, then run `sudo systemctl restart bridge-web`.

Nothing you do here can break a lab. If you want a fresh start, end the playground and start it again.

# Guided Practice: Ports And Sockets

This is a playground, not a lab. Nothing is graded. Use it to follow the commands on the module pages and to open and close connections without risk.

## Starting state

The virtual machine runs Ubuntu 24.04 with `ss`, `nc` and `getent` installed. You are logged in as the user `student`, who can use `sudo`. A small web server, `bridge-web`, listens on the address `127.0.0.1` and the port `8080` and answers with one line of text.

## Suggested exercises

1. List the listening TCP sockets with `ss -tln` and find the line of `bridge-web`. Then show only that socket with `ss -tln "sport = :8080"`.
2. Run `nc 127.0.0.1 8080` in one terminal and leave it open. In a second terminal, run `ss -tn` and find the four values of the connection. Stop `nc` with Ctrl+C and run `ss -tn` again.
3. Look up the ports of SSH, DNS, HTTP and HTTPS with `getent services ssh`, `getent services domain`, `getent services http` and `getent services https`.
4. Look up the names of the ports `5432/tcp`, `873/tcp` and `6379/tcp` with `getent services`.
5. Print the range of client ports with `cat /proc/sys/net/ipv4/ip_local_port_range`.
6. Run `nc -l 80` and read the error. Then run `nc -l 8090`, check it with `ss -tln "sport = :8090"` in a second terminal, and stop it with Ctrl+C.

Nothing you do here can break a lab. If you want a fresh start, end the playground and start it again.

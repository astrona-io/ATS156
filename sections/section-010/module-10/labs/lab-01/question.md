# Look Up Port Numbers And Service Names

The host `scout` has a new lab service, `scout-telemetry`, in its service list. Your work folder is `~/ports-156-010-01-01`, and it holds the file `unknown-port.txt` with one port number.

1. In `ports.txt` in your work folder, write the well-known TCP ports of SSH, DNS, HTTP and HTTPS on the lines `ssh=<port>`, `dns=<port>`, `http=<port>` and `https=<port>`.
2. In the same file, write the TCP port of the service `scout-telemetry` on a line `telemetry=<port>`.
3. In the same file, write the name of the service that uses the port in `unknown-port.txt` on a line `service=<name>`.

You are done when `astrona submit --watch` shows every check passing. Read the values from the VM, and do not change `/etc/services` or `unknown-port.txt`.

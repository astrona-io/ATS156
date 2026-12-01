# Find And Use A TCP Service And A UDP Service

The host `scout` runs two lab services on `127.0.0.1`: `beacon` listens on a TCP port and `telemetry` on a UDP port. Your work folder is `~/report-156-010-02-01`.

1. In `report.txt` in your work folder, write the TCP port of `beacon` on a line `tcp=<port>`.
2. In the same file, write the UDP port of `telemetry` on a line `udp=<port>`.
3. Connect to `beacon`. It sends one line with a code. Write that code on a line `code=<code>`.
4. Send the datagram `scout online` to `telemetry`.

You are done when `astrona submit --watch` shows every check passing. Do not stop, restart or change either service.

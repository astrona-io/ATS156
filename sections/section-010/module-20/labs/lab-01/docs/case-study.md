# Starting Environment

The lab VM runs Ubuntu 24.04 with iproute2 6.1.0 (`ss`), OpenBSD netcat 1.226 (`nc`) and tcpdump 4.99.4. Two lab services run as systemd services on `127.0.0.1`: `beacon` on a TCP port between 6000 and 6999, and `telemetry` on a UDP port between 5000 and 5999. The ports and the code that `beacon` sends differ in every attempt. The work folder `~/report-156-010-02-01` is empty.

Find the two ports, read the code from `beacon` and send one datagram to `telemetry`.

# Prerequisites

Use astrona and a terminal. Every command runs in a shell on the lab VM (virtual machine), not on your own computer.

Open a shell on the lab VM and move into the lab folder:

```sh
astrona ssh astro-ats-156-lab-010-02-01
cd ~/report-156-010-02-01
```

You are logged in as the `student` user, who can use `sudo`. The VM runs Ubuntu 24.04 with iproute2 6.1.0 (`ss`), OpenBSD netcat 1.226 (`nc`) and tcpdump 4.99.4. The editor `nano` is installed.

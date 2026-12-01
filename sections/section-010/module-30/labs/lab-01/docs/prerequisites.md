# Prerequisites

Use astrona and a terminal. Every command runs in a shell on the lab VM (virtual machine), not on your own computer.

Open a shell on the lab VM and move into the lab folder:

```sh
astrona ssh astro-ats-156-lab-010-03-01
cd ~/report-156-010-03-01
```

You are logged in to `scout` as the `student` user. From `scout`, `ssh relay` opens a shell on `relay` as `student`, with no password. `student` can use `sudo` on both VMs. Both VMs run Ubuntu 24.04 with iproute2 6.1.0 (`ss`), OpenBSD netcat 1.226 (`nc`) and curl 8.5.0. The editor `nano` is installed. Never stop `sshd` on `relay` and never block port 22: `scout` reaches `relay` through it.

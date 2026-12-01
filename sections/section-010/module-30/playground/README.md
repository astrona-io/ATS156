# Listening Services Playground

Author README for the ungraded playground. The guide is in `docs/overview.md`.

The playground runs one QEMU VM from the `24.04-cks` image of
[qcow2-base-image](https://github.com/astrona-io/qcow2-base-image). The image
reference is set once, in `config.yaml`. `bootstrap/setup.sh` runs inside the
VM as the `astrona` user; the helper functions of
`scripts/ci/lab-files/vm-helpers.sh` are inlined, because astrona copies only
this file into the VM.

The setup starts two example web servers of the module pages, both
`python3 -m http.server` from Python 3.12.3 (preinstalled in the image) as
systemd services with `DynamicUser=yes`: `bridge-web` on `127.0.0.1:8080`
only, and `bridge-api` on `0.0.0.0:8081`. It also adds the dummy interface
`lab0` with `192.168.156.10/24`, a second address of the host that is not
loopback, so the pages can show which server answers on it. `ss`, `nc`
(OpenBSD netcat 1.226) and curl 8.5.0 are preinstalled in the image; the
start fails when `nc` is missing or a page does not answer. `lab0` does not
survive a reboot.

The learner logs in as `student` with `astrona ssh astro-ats-156-playground-010-03`.
`validate.sh` only checks the example state; the playground grades nothing.

Not run end to end yet: the outputs on the pages were captured with the same
tool versions in an Ubuntu 24.04 container, in a network namespace built like
the VM.

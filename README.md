# NixOS fleet

This flake uses the [dendritic pattern](https://github.com/mightyiam/dendritic).
Every file in `modules/` is a flake-parts module loaded by import-tree.
Host definitions in `modules/computers/` compose NixOS and Home Manager
features. Hardware scans in `hosts/` take disk identifiers from a profile.

| Output | Role | Hardware |
| --- | --- | --- |
| `leng` | Active desktop | Strix Halo, 128 GiB, GNOME |
| `rotfront` | Active desktop | Intel graphics, RTX 5090, GNOME |
| `vineta` | Archived reference, switching disabled | GA401QM, Plasma |

## Generic builds

```sh
nix flake check --no-update-lock-file
nix build --no-link .#nixosConfigurations.leng.config.system.build.toplevel
nix fmt -- modules flake.nix
```

The example profile uses placeholder disks and an example account. Generic
outputs have switching disabled. Do not install them. There is no dependency
on private repositories, SSH keys, SOPS identities or local development trees
for generic evaluation. Hylom is omitted from the generic build.

## Personalized builds

Copy `profiles/example/profile.json` into a dedicated directory at
`~/.config/nixos-config/<host>/profile.json`. Set the host, existing account,
locale, virtualization users and disk UUIDs. Check the actual hardware scan
and state version before using a new machine. The archived laptop uses its
original NixOS storage layout.

For Leng, add a `hylomRev` field with a committed revision of the local
Hylom repository. Set `HYLOM_CHECKOUT` to change the checkout directory or
`HYLOM_REV` to test another revision. Lemonade comes from the AMD NPU module.

```sh
scripts/build-host leng
scripts/build-host rotfront
scripts/build-host vineta
```

The helper needs Bash, jq, Git and Nix. It prints the built system path without
activation or changing the lock. A plain flake build uses the example again.
Keep the input overrides when evaluating a personalized configuration.
Review the [migration plan](MIGRATION-PLAN.md) before any deployment.

## Python development

Leng and Rotfront share Python 3.12, uv, nix-ld and envfs. Use a uv-managed
interpreter for project environments so they can use upstream binary wheels.
Keep dependency pins and the choice of GPU wheel in the project.

```sh
uv venv --managed-python --python 3.12
uv pip install --only-binary=:all: numpy
uv run --no-project python -c 'import numpy; print(numpy.__version__)'
```

For a project with a lockfile use `uv sync` and `uv run`. The system wrappers
for `uv`, `python` and `python3` supply the compiler and library search path
to their children. On Leng they expose ROCm under `/opt/rocm`. On Rotfront
they set `CUDA_HOME` and nvcc search flags. The NVIDIA driver is available
through nix-ld, leaving CUDA runtime selection to the installed wheels.
Activating a venv puts its interpreter ahead of the system wrappers. Use
`uv run` for builds that need the compiler and toolkit environment.

After switching, start a fresh login session outside any venv. Run
`bash tests/python-runtime.sh` to install a NumPy wheel in a temporary venv,
compile a Python extension and check the GPU driver. On Rotfront this also
compiles and links a CUDA kernel. Pass an absolute path to an existing
PyTorch venv's Python to check direct GPU access and a matrix product via uv.
The test uses Python 3.12.9 and NumPy 2.2.6. Set `UV_OFFLINE=1` if both are
already cached.

## Leng cooling

Only Leng imports `modules/hardware/gtr9-fans.nix`. The two blowers follow
the IT8603 temperature input. Only the second PWM channel has usable RPM
feedback. The service resolves the controller on each start and the NixOS
fancontrol module restarts it after resume. Keep these settings specific
to this GTR9 Pro.

Run `tests/leng-fancontrol.sh "$(scripts/build-host leng)"` with Bubblewrap
installed to exercise the built service against synthetic sensors. The test
uses a private sysfs tree, changes the controller index and checks both
outputs and restoration on termination. It cannot verify physical airflow
or suspend behavior. Check those at the machine after temporary activation.

After waking, run `scripts/leng-sleep-report` to compare the latest kernel
suspend cycle with the current fan readings. Running it with sudo also reads
AMD PMC debugfs counters when available. Check `last_hw_sleep` separately
from the suspend success count. A successful resume with zero hardware sleep
time warrants [AMD sleep diagnostics](https://docs.kernel.org/arch/x86/amd-debugging.html).
During s2idle the userspace controller is frozen. Avoid forcing both blowers
off while hardware sleep remains unverified.

## Privacy

The personal input and evaluated settings may appear in the local Nix store
and build logs. Use only non-secret data in the profile. Never place a vault,
private key, token or environment file in its directory. Keep credentials
outside evaluation and provide them at runtime.

Home Manager enables Git with `user.useConfigOnly` and includes the optional
local file `~/.config/git/identities.inc`. The personal setup provides
`git id-gh-pro`, `git id-gh-anon`, `git id-gl-pers`, `git id-gl-uni`,
`git id-show` and `git id-clear`. SSH client files remain device-local.
Git author settings and SSH authentication are independent.

## Rotfront archive disks

The optional `archiveDrives` array in the private Rotfront profile lists
internal SATA HDDs. Each entry has a `wwn` (the whole drive's ID including
`0x`) and optionally a `uuid` (the filesystem UUID). Use lowercase hex.
Leave the array absent to disable this feature. Only list independent
data disks. Never include a system disk or an array member.

Files can mount a matching WWN and UUID from the owner's active local
session without a password. Other operations retain normal authorization.
A WWN without a UUID only opts the disk out of desktop automount and
enables standby. This feature adds no fstab entries or mount triggers.

The archive-standby service samples kernel counters every 30 seconds.
After 15 minutes continuously unmounted and idle it requests ATA standby
once. A mount, held device or new block I/O resets the wait. The service
does not impose a drive timer while mounted. Firmware settings and other
programs can still affect power state. Stop the service before offline
disk maintenance such as a long SMART self-test.

Run `python3 -B tests/archive-standby.py` for synthetic checks. On the host,
inspect `journalctl -b -u archive-standby` and check power state with
`sudo hdparm -C /dev/disk/by-id/wwn-<wwn>` after the idle interval.

## Optional Kodak i2800 driver on Leng and Rotfront

Set `kodakRev` in the private host profile to the full commit ID from
`git -C "$HOME/Pers/kodak-i2000-native" rev-parse HEAD`.
On Rotfront use `$HOME/Projects/kodak-i2000-native` instead. The checkout must
contain that commit. Use `KODAK_CHECKOUT` for another local path or
`KODAK_REV` for a one-off revision. Without a pin or override the build
keeps standard SANE and omits the private driver.

`scripts/build-host` archives the committed tree into a temporary
directory for Nix. This works with SHA-256 Git repositories and excludes
untracked scans and build artifacts. Committed source is readable in the
local Nix store. Keep credentials, scans and firmware outside the source.
The driver searches `~/.local/share/kodak-i2000/firmware` at runtime.

After switching, reconnect the scanner to refresh USB permissions.
Run `kodak-scan probe`, `scanimage -L` and
`scanimage -d kodak_i2000:usb -A` to check detection and options without
feeding a page. Use `kodak-tui` for interactive scanning. The package
also installs `kodak-paperless` and `kodak-mcp`. No delivery destination
or background MCP service is configured here.

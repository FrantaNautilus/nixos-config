# NixOS fleet

This flake uses the [dendritic pattern](https://github.com/mightyiam/dendritic).
Every file in `modules/` is a flake-parts module loaded by import-tree.
Host definitions in `modules/computers/` compose NixOS and Home Manager
features. Hardware scans in `hosts/` take disk identifiers from a profile.

| Output | Role | Hardware |
| --- | --- | --- |
| `leng` | Active desktop | Strix Halo, 128 GiB, GNOME |
| `rotfront` | Migration candidate | Intel graphics, RTX 5090, GNOME |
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

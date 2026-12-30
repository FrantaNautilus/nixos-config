# nixos-config

Multi-host NixOS flake using the [dendritic pattern](https://github.com/mightyiam/dendritic) (`flake-parts` + `import-tree`). Every file in `modules/` is loaded automatically, and host definitions in `modules/computers/` compose shared NixOS and Home Manager modules.

| Host | Status | Desktop |
| --- | --- | --- |
| `leng` | Active | GNOME |
| `rotfront` | Active | GNOME |
| `vineta` | Archived reference (switching disabled) | Plasma |

## Generic evaluation and checks

```sh
nix flake check --no-update-lock-file
nix build --no-link .#nixosConfigurations.leng.config.system.build.toplevel
nix fmt -- flake.nix modules hosts profiles pkgs
python3 -B tests/archive-standby.py
scripts/audit-public
```

Default builds use `profiles/example/profile.json` and the empty `profiles/no-extras` flake stub. They have `system.switch.enable = false` and are for evaluation and testing only.

## Personalization

Copy `profiles/example/profile.json` to `~/.config/nixos-config/<host>/profile.json` and fill in non-secret machine values (`host`, `timeZone`, `extraLocaleSettings`, `sambaAllowedHosts`, `qemuUsers`, `user0`, and disk UUIDs). Optional drive entries can be supplied via `archiveDrives`.

Two ways to evaluate or deploy a personalized host:

1. **Private wrapper flake (recommended for daily use):** Consume this repository as an input and build each host with `nixos-config.lib.mkHost { name = "<host>"; profile = ...; extraModules = [ ... ]; }`. Standard `nix flake update && sudo nixos-rebuild boot` then resolves the configuration automatically from the machine hostname.
2. **Override helper:** Run `scripts/build-host <host>` to print the built system path without activating or modifying `flake.lock`. If `~/.config/nixos-config/extras/flake.nix` (or `LOCAL_EXTRAS`) exists, it is passed as `--override-input localExtras`.

## Runtime configuration notes

- Shared `python`, `python3`, and `uv` wrappers configure compiler flags and library search paths for ROCm (`leng`) or CUDA (`rotfront`). See `tests/python-runtime.sh` to validate after switching.
- See `tests/leng-fancontrol.sh` and `scripts/leng-sleep-report` for fan-controller and suspend diagnostics on `leng`.

## Privacy

- Keep secrets, SSH keys, credentials, disk identifiers, LAN allowlists, and private modules outside this repository. Nix copies `path:` inputs and evaluated values into the local store, so keep `profile.json` strictly non-secret.
- Home Manager configures Git with `user.useConfigOnly` and optionally includes `~/.config/git/identities.inc`.
- `scripts/audit-public` checks Git commit identity and scans tracked files for common leaks. Add private terms to `~/.config/nixos-config/denylist.txt` (one per line) to extend local checks.

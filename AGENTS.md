# Agent Guidelines

## Repository Scope & Identity

- This is a **public** NixOS configuration repository maintained under the `FrantaNautilus` GitHub identity.
- Before creating any commit, verify `git config user.name`, `git config user.email` (must be a GitHub noreply address), and the `origin` remote URL.
- Never mention other accounts, real names, personal email addresses, employers, universities, or identity-switching aliases anywhere in tracked files, comments, documentation, or commit messages.

## Privacy & Op-Sec Boundary

Never commit any of the following to tracked files:

- Secrets, API keys, tokens, passwords, SSH keys, or vault paths.
- Disk UUIDs, partition IDs, or drive WWNs (keep these in local `profile.json`).
- Private LAN subnets, IPv4 addresses, or host-specific network allowlists.
- Literal local home paths or hardcoded checkout directories under `$HOME`.
- Private repository names, internal service/daemon/tool names, or scanner/model filenames.
- Personal timelines, hardware purchase/upgrade history, or fleet migration playbooks.
- Locale, keyboard, or language settings tied to an individual (keep them in `profile.json`).
- Internal planning documents, TODOs, or machine journals. Keep local notes in gitignored `private/` or a separate private repository.

Keep machine-specific data in `profile.json` and integrate private modules outside this repository via the `localExtras` flake input or a private wrapper flake consuming `flake.lib.mkHost`.

## Code & Comment Hygiene

- Write comments only to explain *why* for non-obvious technical constraints.
- Do not leave step-by-step tutorial or AI-session instructions in code comments.
- Do not leave commented-out code blocks, dead bindings, unused inputs, or stock NixOS installer boilerplate.
- Keep `user0` as the generic primary user alias in configuration schemas and profiles.

## Documentation Discipline

- Keep `README.md` concise, accurate, and focused on repository architecture, generic build/check/test commands, and the `profile.json` / `localExtras` interface.
- Do not append per-task operational runbooks to `README.md`.
- Whenever behavior changes, update the existing documentation in place so it stays accurate.

## Verification Gate

Before concluding any change, run:

```sh
nix flake check --no-update-lock-file
nix fmt -- flake.nix modules hosts profiles pkgs
python3 -B tests/archive-standby.py
scripts/audit-public
```

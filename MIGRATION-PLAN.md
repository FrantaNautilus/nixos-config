# Fleet migration

## Deployment order

1. Build Leng from a matching machine profile. Compare it with the running
   generation, including the account, storage, network manager, GPU memory
   parameters, NPU, Lemonade, Hylom and Home Manager files. Review dry
   activation at the console before switching. Keep the prior generation.
2. Keep Vineta as an archive. Its GA401QM module can be used for a second
   laptop with a fresh hardware scan, partition identifiers, state version,
   account and SSH identities. Check graphics, suspend and battery behavior
   on that machine before adopting additional settings.
3. Compare Rotfront against its independent installation. Preserve the SSH
   server, authorized keys, Intel display offload, NVIDIA compute, Docker,
   inference, Samba and mDNS. Test a new SSH session while keeping an existing
   one open and have console recovery available before any remote switch.
4. Only after the active machines are verified, revisit other hosts. Treat
   the 128 GiB Strix Halo module as a starting point. Validate firmware,
   power limits and the GPU memory budget on each device. Leave fan control,
   PCI paths, suspend and motherboard settings with their host.

## Identity and recovery

- Select a Git identity per repository. Verify author and committer fields
  and check remote URLs separately. Keep the identity aliases outside Git.
- Use independent SSH keys per account and device. Register and test a
  replacement before retiring a working key. Preserve existing non-Git SSH
  entries when changing aliases. Do not copy private keys between machines.
- Keep interactive credentials in KeePassXC. Test recovery from an independent
  database backup before changing vault location or authentication factors.
- Use SOPS for automation when there is a consumer. Use separate age identities
  for each device and an offline recovery recipient. Limit each file to the
  devices that need it. Keep the old ciphertext until recovery is verified.
- Postpone a dotfiles manager and automatic identity checks until the manual
  workflow is reliable.

## Publication

- Keep the working repository and its historical refs private. Preserve an
  offline backup of the repository, profiles and recovery material separately.
- Review a source-only export. Check identifiers, public URLs, forks, names,
  device details, comments, example data and service configuration. The
  exporter is an allowlist, not a general secret scanner.
- Evaluate the exported flake in isolation. Build with the example profile
  and separately test the intended machine profiles.
- Create a new repository from the approved files and a single root commit
  under the selected public identity. Inspect both author and committer, the
  push URL and every ref to be published. Never mirror the working repository.
- Review the existing remote's other branches, tags and historic exposure
  separately. A new root cannot revoke credentials or erase copies elsewhere.

## Deferred terminal maintenance

- Rotfront lacks the `xterm-kitty` terminfo entry. Use Ghostty for SSH for
  now. Later, install the entry and verify `infocmp xterm-kitty` and an
  interactive `systemctl --failed` over SSH from Kitty.

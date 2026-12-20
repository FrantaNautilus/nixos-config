{...}: {
  nixos.modules.extra-caches = {lib, ...}: {
    nix.settings = {
      # Substituters live here (system-wide nix.conf) rather than in the flake's
      # `nixConfig`, because `substituters`/`trusted-public-keys` are restricted
      # settings that Nix ignores for users outside `trusted-users`. Declaring
      # them here makes cache substitution work for every user, root or not.
      substituters = lib.mkAfter [
        # Replaces cuda-maintainers.cachix.org, which is dead (HTTP 401).
        "https://cache.nixos-cuda.org"
        "https://nix-wpe-webkit.cachix.org"
        "https://nix-amd-ai.cachix.org"
        "https://cache.hellas.ai"
        "https://cache.numtide.com"
      ];
      trusted-public-keys = [
        "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
        "nix-wpe-webkit.cachix.org-1:ItCjHkz1Q5QcwqI9cTGNWHzcox4EqcXqKvOygxpwYHE="
        "nix-amd-ai.cachix.org-1:F4OU4vw/lV2oiG6SBHZ+nqjl4EFJuqI4X9A7pvaBmhQ="
        "cache.hellas.ai-1:PYolh95U/Ms5fKE+NQTcNZUHyEv4QikaNocg9I9iy0g="
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      ];
      # Lets the owner run `nix flake update` / `nixos-rebuild` as themselves
      # instead of as root, which otherwise leaves root-owned flake.lock and
      # .git/index behind. Tradeoff: trusted users may set arbitrary
      # substituters, so they can in principle poison the local store.
      trusted-users = ["root" "@wheel"];
    };
  };
}

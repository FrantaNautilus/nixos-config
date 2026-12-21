{config, ...}: let
  common = {
    "https://cache.numtide.com" = "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=";
    "https://cache.nixos-cuda.org" = "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M=";
  };
  additional = {
    "https://nix-wpe-webkit.cachix.org" = "nix-wpe-webkit.cachix.org-1:ItCjHkz1Q5QcwqI9cTGNWHzcox4EqcXqKvOygxpwYHE=";
    "https://nix-amd-ai.cachix.org" = "nix-amd-ai.cachix.org-1:F4OU4vw/lV2oiG6SBHZ+nqjl4EFJuqI4X9A7pvaBmhQ=";
    "https://cache.hellas.ai" = "cache.hellas.ai-1:PYolh95U/Ms5fKE+NQTcNZUHyEv4QikaNocg9I9iy0g=";
  };
  # Users select these with extra-substituters in ~/.config/nix/nix.conf.
  allow = caches: {
    trusted-substituters = builtins.attrNames caches;
    trusted-public-keys = builtins.attrValues caches;
  };
in {
  nixos.modules = {
    development-caches.nix.settings = allow common;
    leng-caches = {
      imports = [config.nixos.modules.development-caches];
      nix.settings = allow additional // {trusted-users = ["root" "@wheel"];};
    };
    # Preserve the archived laptop's original system-wide cache selection.
    extra-caches = {lib, ...}: {
      nix.settings = {
        substituters = lib.mkAfter [
          "https://cache.nixos-cuda.org"
          "https://nix-wpe-webkit.cachix.org"
          "https://nix-amd-ai.cachix.org"
          "https://cache.hellas.ai"
          "https://cache.numtide.com"
        ];
        trusted-public-keys = builtins.attrValues (common // additional);
        trusted-users = ["root" "@wheel"];
      };
    };
  };
}

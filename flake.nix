{
  description = "NixOS configuration";

  # NOTE: no `nixConfig` block here on purpose. `substituters` and
  # `trusted-public-keys` are *restricted* settings that Nix silently ignores
  # for users outside `nix.settings.trusted-users`, which made cache
  # substitution fail (and fall back to building from source) for everyone but
  # root. They also override explicit `--option` flags, so they cannot be
  # worked around. Substituters are declared system-wide in modules/nix.nix
  # instead, which applies to every user regardless of trust.

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs?ref=nixos-25.11";
    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware/master";
      # inputs.nixpkgs.follows = "nixpkgs";
    };
    ucodenix = {
      url = "github:e-tho/ucodenix";
    };
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    stylix = {
      url = "github:danth/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
      #inputs.home-manager.follows = "home-manager";
    };
    nix-wallpaper = {
      url = "github:lunik1/nix-wallpaper";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    winapps = {
      url = "github:winapps-org/winapps";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    miractl = {
      url = "github:clarkema/miractl";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    antigravity-nix = {
      url = "github:jacopone/antigravity-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Intentionally omit `inputs.nixpkgs.follows` so binaries hit cache.numtide.com
    llm-agents = {
      url = "github:numtide/llm-agents.nix";
    };
    openspec = {
      url = "github:Fission-AI/OpenSpec";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    neomacs = {
      url = "github:eval-exec/neomacs";
      #inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-amd-ai = {
      url = "github:noamsto/nix-amd-ai";
      #inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-strix-halo = {
      url = "github:hellas-ai/nix-strix-halo";
    };
    uwiki = {
      url = "github:FrantaNautilus/uwiki";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hermes-agent = {
      url = "github:NousResearch/hermes-agent";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Override these inputs locally without writing personal paths into the lock.
    personal = {
      url = "path:./profiles/example";
      flake = false;
    };
    kodak.url = "path:./profiles/no-kodak";
    hylom = {
      url = "path:./profiles/no-hylom";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    import-tree.url = "github:denful/import-tree";
  };

  outputs = inputs:
    inputs.flake-parts.lib.mkFlake {inherit inputs;} (inputs.import-tree ./modules);
}

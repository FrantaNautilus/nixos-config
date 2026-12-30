{
  config,
  inputs,
  lib,
  ...
}: let
  mkHost = {
    name,
    profile ? null,
    extraModules ? [],
  }: let
    extraNixos =
      lib.optionals (inputs.localExtras ? nixosModules)
      (
        lib.optional (inputs.localExtras.nixosModules ? default) inputs.localExtras.nixosModules.default
        ++ lib.optional (inputs.localExtras.nixosModules ? ${name}) inputs.localExtras.nixosModules.${name}
      );
    extraHm =
      lib.optionals (inputs.localExtras ? homeManagerModules)
      (
        lib.optional (inputs.localExtras.homeManagerModules ? default) inputs.localExtras.homeManagerModules.default
        ++ lib.optional (inputs.localExtras.homeManagerModules ? ${name}) inputs.localExtras.homeManagerModules.${name}
      );
  in
    inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules =
        [
          config.nixos.modules.private
          config.nixos.configurations.${name}
          ({config, ...}: {
            # Generic builds and the archived reference host are evaluation-only.
            system.switch.enable = config.private.host == name && name != "vineta";
          })
          ({config, ...}:
            lib.mkIf (extraHm != []) {
              home-manager.users.${config.private.user0.userName}.imports = extraHm;
            })
        ]
        ++ lib.optional (profile != null) {
          private = lib.mkForce (config.privateLib.validateProfile profile);
        }
        ++ extraNixos
        ++ extraModules;
    };
in {
  options.flake.lib = lib.mkOption {
    type = lib.types.lazyAttrsOf lib.types.raw;
    default = {};
  };

  options.nixos = {
    modules = lib.mkOption {
      type = lib.types.lazyAttrsOf lib.types.deferredModule;
      default = {};
    };
    configurations = lib.mkOption {
      type = lib.types.lazyAttrsOf lib.types.deferredModule;
      default = {};
    };
  };

  config = {
    systems = ["x86_64-linux"];
    flake.nixosConfigurations = lib.mapAttrs (name: _: mkHost {inherit name;}) config.nixos.configurations;
    flake.nixosModules = config.nixos.modules;
    flake.homeManagerModules = config.homeManager.modules;
    flake.lib.mkHost = mkHost;
  };
}

{
  config,
  inputs,
  lib,
  ...
}: {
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
    flake.nixosConfigurations =
      lib.mapAttrs (
        name: module:
          inputs.nixpkgs.lib.nixosSystem {
            system = "x86_64-linux";
            modules = [
              module
              # A generic build or an archived machine is for evaluation and testing.
              {system.switch.enable = config.private.host == name && name != "vineta";}
            ];
          }
      )
      config.nixos.configurations;
  };
}

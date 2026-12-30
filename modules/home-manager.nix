{
  inputs,
  lib,
  ...
}: {
  options.homeManager.modules = lib.mkOption {
    type = lib.types.lazyAttrsOf lib.types.deferredModule;
    default = {};
  };

  config.nixos.modules.home-manager = {
    imports = [inputs.home-manager.nixosModules.home-manager];
    home-manager.useGlobalPkgs = true;
    home-manager.useUserPackages = true;
    home-manager.sharedModules = [
      (
        {osConfig, ...}: {
          home.stateVersion = osConfig.system.stateVersion;
          programs.home-manager.enable = true;
        }
      )
    ];
  };
}

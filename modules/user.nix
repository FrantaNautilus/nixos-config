{
  config,
  lib,
  ...
}: let
  userName = config.private.userv.userName;
  userFullName = config.private.userv.userFullName;
in {
  options.users.userv.nixos = lib.mkOption {
    type = lib.types.deferredModule;
    description = "NixOS and home-manager wiring for the public userv alias";
  };

  config.users.userv.nixos = {
    users.users.${userName} = {
      name = userName;
      description = userFullName;
      isNormalUser = true;
      home = "/home/${userName}";
      extraGroups = ["networkmanager" "wheel" "docker"];
    };

    home-manager.users.${userName} = {
      home.username = userName;
      home.homeDirectory = "/home/${userName}";
      imports = [
        config.homeManager.modules.git
        config.homeManager.modules.browser
        config.homeManager.modules.vscode
        config.homeManager.modules.packages
        config.homeManager.modules.shell
        config.homeManager.modules.tui
      ];
    };
  };
}

top: {
  nixos.modules.user0 = {config, ...}: let
    userName = config.private.user0.userName;
    userFullName = config.private.user0.userFullName;
  in {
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
        top.config.homeManager.modules.git
        top.config.homeManager.modules.browser
        top.config.homeManager.modules.vscode
        top.config.homeManager.modules.packages
        top.config.homeManager.modules.shell
        top.config.homeManager.modules.tui
      ];
    };
  };
}

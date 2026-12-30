top: {
  nixos.configurations.rotfront = {
    config,
    pkgs,
    ...
  }: let
    userName = config.private.user0.userName;
  in {
    imports = [
      ../../hosts/rotfront/hardware-configuration.nix
      top.config.nixos.modules.base
      top.config.nixos.modules.gnome
      top.config.nixos.modules.openai
      top.config.nixos.modules.antigravity
      top.config.nixos.modules.development-caches
      top.config.nixos.modules.archive-drives
      top.config.nixos.modules.rotfront-graphics
      top.config.nixos.modules.python-cuda
      top.config.nixos.modules.rotfront-packages
      top.config.nixos.modules.rotfront-sharing
      top.config.nixos.modules.user0
    ];

    networking.hostName = "rotfront";
    boot.supportedFilesystems = ["btrfs" "ntfs"];
    boot.kernelParams = ["mitigations=off" "transparent_hugepage=always"];
    system.stateVersion = "25.05";

    users.users.${userName}.extraGroups = ["samba"];
    services.openssh = {
      enable = true;
      openFirewall = true;
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PubkeyAuthentication = true;
        PermitEmptyPasswords = false;
        PermitRootLogin = "no";
        AllowUsers = [userName];
      };
    };

    home-manager.backupFileExtension = "bak";
    home-manager.users.${userName} = {
      programs.ghostty = {
        enable = true;
        enableBashIntegration = true;
      };
      programs.starship.enableBashIntegration = true;
      programs.gnome-shell.extensions = map (package: {inherit package;}) (with pkgs.gnomeExtensions; [
        dash-to-panel
        arcmenu
        places-status-indicator
        caffeine
        removable-drive-menu
        clipboard-history
      ]);
      home.packages = [pkgs.opencode];
    };
  };
}

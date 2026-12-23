{config, ...}: let
  userName = config.private.userv.userName;
in {
  nixos.configurations.rotfront = {
    imports = [
      (import ../../hosts/rotfront/hardware-configuration.nix config.private.disks)
      config.nixos.modules.base
      config.nixos.modules.gnome
      config.nixos.modules.openai
      config.nixos.modules.antigravity
      config.nixos.modules.development-caches
      config.nixos.modules.archive-drives
      config.nixos.modules.kodak
      config.nixos.modules.rotfront-graphics
      config.nixos.modules.python-cuda
      config.nixos.modules.rotfront-inference
      config.nixos.modules.rotfront-packages
      config.nixos.modules.rotfront-sharing
      config.users.userv.nixos
    ];

    networking.hostName = "rotfront";
    boot.supportedFilesystems = ["btrfs" "ntfs"];
    boot.kernelParams = ["mitigations=off" "transparent_hugepage=always"];
    system.stateVersion = "25.05";

    users.users.${userName}.extraGroups = ["samba" "scanner"];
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
    home-manager.users.${userName} = {pkgs, ...}: {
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

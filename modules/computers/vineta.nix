top: {
  nixos.configurations.vineta = {config, ...}: let
    userName = config.private.user0.userName;
  in {
    imports = [
      ../../hosts/vineta/hardware-configuration.nix
      top.config.nixos.modules.ga401qm
      top.config.nixos.modules.extra-caches
      top.config.nixos.modules.base
      top.config.nixos.modules.kde
      top.config.nixos.modules.ai
      top.config.nixos.modules.user0
      top.config.nixos.modules.vineta-packages
    ];

    home-manager.users.${userName}.imports = [
      top.config.homeManager.modules.extra-tools
      top.config.homeManager.modules.terminal
      top.config.homeManager.modules.tex
    ];
    networking.hostName = "vineta";
    networking.useNetworkd = true;
    networking.interfaces.wlp2s0.useDHCP = true;

    boot.kernelParams = [
      "mitigations=off"
      "transparent_hugepage=always"
    ];

    system.stateVersion = "24.11";
  };
}

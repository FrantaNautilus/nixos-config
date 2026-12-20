{config, ...}: {
  nixos.configurations.vineta = {
    imports = [
      (import ../../hosts/vineta/hardware-configuration.nix config.private.disks)
      config.nixos.modules.ga401qm
      config.nixos.modules.extra-caches
      config.nixos.modules.base
      config.nixos.modules.kde
      config.nixos.modules.ai
      config.users.userv.nixos
      config.nixos.modules.vineta-packages
    ];

    home-manager.users.${config.private.userv.userName}.imports = [
      config.homeManager.modules.extra-tools
      config.homeManager.modules.terminal
      config.homeManager.modules.tex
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

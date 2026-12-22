{
  config,
  inputs,
  ...
}: {
  nixos.configurations.leng = {
    imports = [
      (import ../../hosts/leng/hardware-configuration.nix config.private.disks)
      config.nixos.modules.strix-halo-128
      config.nixos.modules.gtr9-fans
      inputs.nixos-hardware.nixosModules.common-cpu-amd-zenpower
      inputs.nixos-hardware.nixosModules.common-pc-ssd
      inputs.ucodenix.nixosModules.default
      config.nixos.modules.leng-caches
      config.nixos.modules.base
      config.nixos.modules.gnome
      config.nixos.modules.openai
      config.nixos.modules.antigravity
      config.nixos.modules.python-rocm
      config.nixos.modules.rea
      config.nixos.modules.hylom
      config.nixos.modules.kodak
      config.users.userv.nixos
      config.nixos.modules.leng-system
      config.nixos.modules.leng-packages
    ];

    users.users.${config.private.userv.userName}.extraGroups = [
      "render"
      "video"
      "scanner"
      "lp"
    ];

    home-manager.users.${config.private.userv.userName}.imports = [
      config.homeManager.modules.extra-tools
      config.homeManager.modules.terminal
      config.homeManager.modules.tex
    ];
    services.ollama.home = "/home/${config.private.userv.userName}/.ollama";
  };
}

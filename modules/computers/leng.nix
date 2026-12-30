top: {
  nixos.configurations.leng = {config, ...}: let
    userName = config.private.user0.userName;
  in {
    imports = [
      ../../hosts/leng/hardware-configuration.nix
      top.config.nixos.modules.strix-halo-128
      top.config.nixos.modules.gtr9-fans
      top.inputs.nixos-hardware.nixosModules.common-cpu-amd-zenpower
      top.inputs.nixos-hardware.nixosModules.common-pc-ssd
      top.inputs.ucodenix.nixosModules.default
      top.config.nixos.modules.leng-caches
      top.config.nixos.modules.base
      top.config.nixos.modules.gnome
      top.config.nixos.modules.openai
      top.config.nixos.modules.antigravity
      top.config.nixos.modules.python-rocm
      top.config.nixos.modules.rea
      top.config.nixos.modules.user0
      top.config.nixos.modules.leng-system
      top.config.nixos.modules.leng-packages
    ];

    users.users.${userName}.extraGroups = [
      "render"
      "video"
    ];

    home-manager.users.${userName}.imports = [
      top.config.homeManager.modules.extra-tools
      top.config.homeManager.modules.terminal
      top.config.homeManager.modules.tex
    ];
    services.ollama.home = "/home/${userName}/.ollama";
  };
}

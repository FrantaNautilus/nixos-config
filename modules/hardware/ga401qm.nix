{
  config,
  inputs,
  ...
}: {
  nixos.modules.ga401qm = {
    imports = [
      inputs.nixos-hardware.nixosModules.asus-zephyrus-ga401
      config.nixos.modules.nvidia-zephyrus
    ];
  };
}

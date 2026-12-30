{config, ...}: {
  nixos.modules.printer = {pkgs, ...}: {
    imports = [
      config.nixos.modules.avahi
    ];

    services.printing.enable = true;
    services.printing.drivers = [pkgs.samsung-unified-linux-driver];
  };
}

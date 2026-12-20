{config, ...}: {
  nixos.modules.printer = {pkgs, ...}: {
    imports = [
      config.nixos.modules.avahi
    ];

    # Enable CUPS to print documents.
    services.printing.enable = true;

    services.printing.drivers = [pkgs.samsung-unified-linux-driver];
  };
}

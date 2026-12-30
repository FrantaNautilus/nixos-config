top: {
  nixos.modules.base = {
    config,
    pkgs,
    ...
  }: {
    imports = [
      top.inputs.nur.modules.nixos.default
      top.config.nixos.modules.nixpkgs
      top.config.nixos.modules.home-manager
      top.config.nixos.modules.nix
      top.config.nixos.modules.sound
      top.config.nixos.modules.virtualisation
      top.config.nixos.modules.printer
      top.config.nixos.modules.qemu
    ];

    boot.kernelPackages = pkgs.linuxPackages_latest;
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    networking.networkmanager.enable = true;
    networking.firewall.enable = true;
    networking.firewall.checkReversePath = false;
    networking.wireguard.enable = true;

    services.resolved.enable = true;
    services.resolved.settings.Resolve.DNSOverTLS = "false";
    services.resolved.settings.Resolve.DNSSEC = "false";

    time.timeZone = config.private.timeZone;
    i18n.defaultLocale = "en_US.UTF-8";
    i18n.extraLocaleSettings = config.private.extraLocaleSettings;

    hardware.bluetooth = {
      enable = true;
      settings.General = {
        Enable = "Source,Sink,Media,Socket";
        Experimental = true;
      };
    };

    services.udev.packages = [
      top.inputs.miractl.defaultPackage.x86_64-linux
    ];

    programs.appimage = {
      enable = true;
      binfmt = true;
    };
    services.flatpak.enable = true;

    environment.sessionVariables = {
      NIXOS_OZONE_WL = "1";
      MOZ_USE_XINPUT2 = "1";
    };
  };
}

{...}: {
  nixos.modules.leng-system = {pkgs, ...}: let
    amdGpuFullDevPath = "/devices/pci0000:00/0000:00:08.1/0000:c7:00.0/drm/card1";
  in {
    boot.kernelParams = [
      "mitigations=off"
      "transparent_hugepage=always"
      "acpi_enforce_resources=lax"
      "acpi_osi=!\"acpi_osi=Windows 2015\""
      "mem_sleep_default=s2idle"
    ];
    boot.kernelModules = ["mt7925e"];

    hardware.enableAllFirmware = true;

    networking.hostName = "leng";
    systemd.services."NetworkManager-initrd" = {
      enable = false;
      unitConfig.ConditionPathExists = "/etc/initrd-release";
    };
    programs.dconf.enable = true;

    environment.sessionVariables = {
      DO_NOT_TRACK = 1;
      OPENSPEC_TELEMETRY = 0;
    };
    environment.variables = {
      SSH_ASKPASS = pkgs.lib.mkForce "${pkgs.gcr_4}/libexec/gcr-ssh-askpass";
    };
    networking.firewall.allowedTCPPorts = [8080];
    networking.firewall.trustedInterfaces = ["docker0"];

    services.udev.extraRules = ''
      # Tag the internal AMD iGPU as the preferred primary device for Mutter.
      SUBSYSTEM=="drm", KERNEL=="card*", DEVPATH=="${amdGpuFullDevPath}", TAG+="mutter-device-preferred-primary"
    '';

    systemd.services.ModemManager.enable = false;

    services.acpid = {
      enable = true;
    };

    services.ollama = {
      enable = false;
      package = pkgs.ollama-vulkan;
    };

    # Pin amdgpu so Xorg/GDM do not fall back to generic modesetting.
    services.xserver.videoDrivers = ["amdgpu"];

    system.stateVersion = "25.05";
  };
}

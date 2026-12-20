{...}: {
  nixos.modules.leng-system = {pkgs, ...}: let
    amdGpuPciPath = "0000:c7:00.0";
    amdGpuFullDevPath = "/devices/pci0000:00/0000:00:08.1/0000:c7:00.0/drm/card1";
    #amdGpuFullDevPath = "/devices/pci0000:00/0000:00:08.1/0000:c5:00.0/drm/card1";
  in {
    boot.kernelParams = [
      "mitigations=off"
      "transparent_hugepage=always"
      "acpi_enforce_resources=lax"
      #"acpi_osi=!acpi_osi=\"Windows 2009\"" # Emulate Win7
      "acpi_osi=!\"acpi_osi=Windows 2015\"" # Emulate Win10
      # "acpi_osi=Linux" # Rarely works, but worth a try
      #"microcode.amd_sha_check=off"
      "mem_sleep_default=s2idle"
      #"acpi_sleep=nonvs"
      #"pci=no_d3_delay"
      #"pci=noaer"
    ];
    boot.kernelModules = ["mt7925e"];
    #powerManagement.resumeCommands = ''
    #  ${pkgs.kmod}/bin/modprobe -r mt7925e
    #  ${pkgs.kmod}/bin/modprobe mt7925e
    #'';

    #hardware.enableRedistributableFirmware = true;
    hardware.enableAllFirmware = true;
    #powerManagement.cpuFreqGovernor = "ondemand";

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
      #SSH_ASKPASS_REQUIRE = "prefer";
      SSH_ASKPASS = pkgs.lib.mkForce "${pkgs.gcr_4}/libexec/gcr-ssh-askpass";
    };
    # Open ports in the firewall.
    networking.firewall.allowedTCPPorts = [8080];
    networking.firewall.trustedInterfaces = ["docker0"];

    services.udev.extraRules = ''
      # === GNOME/GDM PRIMARY GPU FIX ===
      # Tag the internal AMD iGPU as the primary device for Mutter (Wayland)
      #SUBSYSTEM=="drm", KERNEL=="card*", DEVPATH=="*/${amdGpuPciPath}/drm/card*", TAG+="mutter-device-preferred-primary"
      SUBSYSTEM=="drm", KERNEL=="card*", DEVPATH=="${amdGpuFullDevPath}", TAG+="mutter-device-preferred-primary"

      # Kodak i2800
      ATTRS{idVendor}=="040a", ATTRS{idProduct}=="601e", MODE="0666", GROUP="scanner", ENV{libsane_matched}="yes"
    '';

    systemd.services.ModemManager.enable = false;

    services.ucodenix = {
      enable = false;
      # cpuid -1 -l 1 -r | sed -n 's/.*eax=0x\([0-9a-f]*\).*/\U\1/p'
      cpuModelId = "00B70F00"; # Replace with your processor's model ID
    };

    #hardware.opentabletdriver.enable = true;
    #hardware.uinput.enable = true;

    services.acpid = {
      enable = true;
    };

    # Enable SANE
    hardware.sane.enable = true;

    services.ollama = {
      enable = false;
      package = pkgs.ollama-vulkan;
      #environmentVariables = {
      #  HCC_AMDGPU_TARGET = "gfx1031"; # used to be necessary, but doesn't seem to anymore
      #};
      # results in environment variable "HSA_OVERRIDE_GFX_VERSION=10.3.0"
      #rocmOverrideGfx = "10.3.0";
    };

    # AMD is the only GPU on leng now (the eGPU was removed); name it explicitly
    # so Xorg/GDM do not fall back to the generic modesetting driver.
    services.xserver.videoDrivers = ["amdgpu"];

    #TODO: figure out how to make zRAM work
    #zramSwap = {
    #  enable = true;
    #  algorithms = "lz4";
    #  memoryPercent = 200;
    #  priority = 100;
    #};

    # This value determines the NixOS release from which the default
    # settings for stateful data, like file locations and database versions
    # on your system were taken. It‘s perfectly fine and recommended to leave
    # this value at the release version of the first install of this system.
    # Before changing this value read the documentation for this option
    # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
    system.stateVersion = "25.05"; # Did you read the comment?
  };
}

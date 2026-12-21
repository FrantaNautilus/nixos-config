{...}: {
  nixos.modules.rotfront-graphics = {pkgs, ...}: {
    # Nvidia
    hardware.nvidia.open = true;
    services.xserver.videoDrivers = ["nvidia"];
    hardware.nvidia.powerManagement = {
      enable = true;
    };
    hardware.nvidia.nvidiaSettings = true;
    # Keep VA-API video acceleration on the Intel iGPU (iHD), not nvidia-vaapi-driver.
    hardware.nvidia.videoAcceleration = false;
    hardware.nvidia.prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true;
      };
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
    };
    hardware.nvidia-container-toolkit = {
      enable = true;
    };

    hardware.graphics = {
      enable = true;
      # enable32Bit = true; # only needed for Steam / 32-bit Wine apps
      extraPackages = with pkgs; [
        intel-media-driver # VA-API (iHD) for UHD 770
        vpl-gpu-rt # Intel oneVPL GPU runtime / QSV
      ];
    };

    environment.sessionVariables.LIBVA_DRIVER_NAME = "iHD";
  };
}

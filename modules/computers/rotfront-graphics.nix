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

    # Add CUDA support
    nixpkgs.config.cudaSupport = true;
    nixpkgs.config.cudnnSupport = true;

    environment.systemPackages = with pkgs; [
      # Nvidia CUDA
      cudaPackages.cudnn
      cudaPackages.libcutensor
      cudaPackages.libcublas
      cudaPackages.libcusparse
      cudaPackages.libcusolver
      cudaPackages.libcurand
      cudaPackages.cuda_gdb
      cudaPackages.cuda_nvcc
      cudaPackages.cuda_cudart
      # https://github.com/nix-community/nix-ld?tab=readme-ov-file#my-pythonnodejsrubyinterpreter-libraries-do-not-find-the-libraries-configured-by-nix-ld
      (pkgs.writeShellScriptBin "python" ''
        export LD_LIBRARY_PATH=$NIX_LD_LIBRARY_PATH
        export CC=${pkgs.gcc}/bin/gcc
        exec ${pkgs.python311}/bin/python "$@"
      '')
      (pkgs.writeShellScriptBin "uv" ''
        export LD_LIBRARY_PATH=$NIX_LD_LIBRARY_PATH
        export CC=${pkgs.gcc}/bin/gcc
        exec ${pkgs.uv}/bin/uv "$@"
      '')
    ];

    environment.sessionVariables = {
      CC = "${pkgs.gcc}/bin/gcc";
      LIBVA_DRIVER_NAME = "iHD";
    };

    programs.nix-ld = {
      enable = true;
      libraries = with pkgs; [
        stdenv.cc.cc
        stdenv.cc.cc.lib
        gcc
        zlib
        zstd
        curl
        openssl
        attr
        libssh
        bzip2
        libxml2
        acl
        libsodium
        util-linux
        xz
        systemd
        # Nvidia
        cudaPackages.cudnn
        cudaPackages.libcutensor
        cudaPackages.libcublas
        cudaPackages.libcusparse
        cudaPackages.libcusolver
        cudaPackages.libcurand
        cudaPackages.cuda_gdb
        cudaPackages.cuda_nvcc
        cudaPackages.cuda_cudart
      ];
    };

    services = {
      envfs = {
        enable = true;
      };
    };
  };
}

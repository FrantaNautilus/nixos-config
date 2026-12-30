{...}: {
  nixos.modules.rocm = {pkgs, ...}: let
    rocmAllPackages = with pkgs.rocmPackages; [
      rocm-runtime
      rocm-device-libs
      rocm-core
      rocm-cmake
      rocm-smi
      rocminfo
      clr
      clr.icd
      hip-common
      hipcc
      rocblas
      rocsparse
      rocrand
      roctracer
      rocprofiler
      hipblas
      rpp
      rpp-hip
      rocwmma
    ];
  in {
    hardware.graphics = {
      enable = true;
      enable32Bit = true;
      extraPackages = with pkgs; [
        mesa
        vulkan-tools
        rocmPackages.clr
        rocmPackages.clr.icd
        rocmPackages.rocblas
        rocmPackages.hipblas
        rocmPackages.rpp
        rocmPackages.rpp-hip
        rocmPackages.rocwmma
        rocmPackages.rocm-runtime
        rocmPackages.rocm-device-libs
        rocmPackages.rocm-core
        rocmPackages.rocsparse
        rocmPackages.rocrand
        nvtop
      ];
    };

    environment.systemPackages = with pkgs; [
      rocmPackages.rocminfo
    ];

    hardware.amdgpu = {
      initrd.enable = true;
      opencl.enable = true;
    };

    # Expose combined ROCm and libdrm trees at the standard paths expected by HIP tooling.
    systemd.tmpfiles.rules = let
      rocmEnv = pkgs.symlinkJoin {
        name = "rocm-combined";
        paths = with pkgs; [libdrm] ++ rocmAllPackages;
      };
      drmEnv = pkgs.symlinkJoin {
        name = "drm-combined";
        paths = with pkgs; [libdrm];
      };
    in [
      "L+    /opt/rocm   -    -    -     -    ${rocmEnv}"
      "L+    /opt/amdgpu   -    -    -     -    ${drmEnv}"
    ];
    environment.variables = {
      ROCM_PATH = "/opt/rocm";
      HIP_VISIBLE_DEVICES = "0";
      ROCM_VISIBLE_DEVICES = "0";
      ROCR_VISIBLE_DEVICES = "0";
      HSA_OVERRIDE_GFX_VERSION = "11.5.1";
      HIP_PATH = "/run/current-system/sw";
      HSA_PATH = "/run/current-system/sw";
      ROCM_INSTALL_DIR = "/run/current-system/sw";
      HSA_ENABLE_SDMA = "0";
      PYTORCH_ROCM_ARCH = "gfx1151";
    };

    systemd.services.rocm-init = {
      description = "Initialize ROCm";
      wantedBy = ["multi-user.target"];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = "${pkgs.rocmPackages.rocm-smi}/bin/rocm-smi";
      };
    };

    programs.nix-ld = {
      enable = true;
      libraries = with pkgs; [
        rocmPackages.clr
        rocmPackages.clr.icd
        rocmPackages.rocblas
        rocmPackages.hipblas
        rocmPackages.rpp
        rocmPackages.rpp-hip
        rocmPackages.rocwmma
      ];
    };
  };
}

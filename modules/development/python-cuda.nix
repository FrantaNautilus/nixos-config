{config, ...}: {
  nixos.modules.python-cuda = {
    pkgs,
    lib,
    ...
  }: let
    runtime = with pkgs; [
      cudaPackages.cudnn
      cudaPackages.libcutensor
    ];
    toolkit = with pkgs; [
      cudaPackages.libcublas
      cudaPackages.libcusparse
      cudaPackages.libcusolver
      cudaPackages.libcurand
      cudaPackages.cuda_gdb
      cudaPackages.cuda_nvcc
      cudaPackages.cuda_crt
      cudaPackages.cccl
      cudaPackages.cuda_cudart
    ];
    cudaHome = pkgs.symlinkJoin {
      name = "cuda-development";
      paths = toolkit ++ (map lib.getDev toolkit) ++ (map lib.getLib (toolkit ++ runtime));
    };
  in {
    imports = [config.nixos.modules.python];
    nixpkgs.config.cudaSupport = true;
    nixpkgs.config.cudnnSupport = true;
    environment.systemPackages = toolkit ++ runtime;
    # uv-managed interpreters also run directly via .venv/bin/python.
    environment.sessionVariables.NIX_LD_LIBRARY_PATH =
      lib.mkForce "/run/current-system/sw/share/nix-ld/lib:/run/opengl-driver/lib";
    # Expose the running driver. Keep toolkit libraries out of the default
    # search path so wheels can load their matching CUDA dependencies.
    local.pythonSetup = ''
      export CUDA_HOME="''${CUDA_HOME:-${cudaHome}}"
      export NVCC_PREPEND_FLAGS="-I$CUDA_HOME/include -L$CUDA_HOME/lib ''${NVCC_PREPEND_FLAGS:-}"
      case ":$LD_LIBRARY_PATH:" in
        *:/run/opengl-driver/lib:*) ;;
        *) export LD_LIBRARY_PATH="$LD_LIBRARY_PATH:/run/opengl-driver/lib" ;;
      esac
    '';
  };
}

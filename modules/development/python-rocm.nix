{config, ...}: {
  nixos.modules.python-rocm = {pkgs, ...}: {
    imports = [config.nixos.modules.python];
    programs.nix-ld.libraries = [pkgs.libgccjit];
    local.pythonSetup = ''
      export ROCM_HOME="''${ROCM_HOME:-/opt/rocm}"
      export HIP_PATH="$ROCM_HOME"
      export LD_LIBRARY_PATH="$LD_LIBRARY_PATH:$ROCM_HOME/lib:/run/opengl-driver/lib"
    '';
  };
}

{...}: {
  nixos.modules.python = {
    pkgs,
    lib,
    config,
    ...
  }: let
    wrap = name: binary:
      lib.hiPrio (pkgs.writeShellScriptBin name ''
        export CC="''${CC:-${pkgs.gcc}/bin/gcc}"
        export CXX="''${CXX:-${pkgs.gcc}/bin/g++}"
        export PATH="${lib.makeBinPath [pkgs.gcc pkgs.gnumake pkgs.pkg-config]}:$PATH"
        export LD_LIBRARY_PATH="''${LD_LIBRARY_PATH:+$LD_LIBRARY_PATH:}''${NIX_LD_LIBRARY_PATH:-/run/current-system/sw/share/nix-ld/lib}"
        ${config.local.pythonSetup}
        exec ${binary} "$@"
      '');
  in {
    options.local.pythonSetup = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = "Host-specific setup for Python and uv subprocesses.";
    };
    config = {
      environment.systemPackages = [
        (wrap "python" "${pkgs.python312}/bin/python3")
        (wrap "python3" "${pkgs.python312}/bin/python3")
        (wrap "uv" "${pkgs.uv}/bin/uv")
      ];
      services.envfs.enable = true;
      # Triton probes this absolute path outside /usr/bin.
      systemd.tmpfiles.rules = ["L+ /sbin - - - - /run/current-system/sw/sbin"];
      programs.nix-ld = {
        enable = true;
        # Extend the standard nix-ld runtime for graphical wheels.
        libraries = with pkgs; [
          stdenv.cc.cc.lib
          gcc
          glib
          udev
          dbus
          mesa
          libglvnd
          vulkan-loader
          # ComfyUI / ANGLE / GLSL nodes
          libx11
          libxext
          libxrender
          libxi
          libxcursor
          libxfixes
          libxrandr
          libxkbcommon
        ];
      };
    };
  };
}

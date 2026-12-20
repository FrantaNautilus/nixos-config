{...}: {
  nixos.modules.fhs = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [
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
    };

    programs.nix-ld = {
      enable = true;
      libraries = with pkgs; [
        stdenv.cc.cc
        stdenv.cc.cc.lib
        gcc
        glib
        zlib
        zstd
        libgccjit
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

    # Many upstream tools (e.g. Triton) hardcode /sbin/ldconfig.
    # envfs only covers /usr/bin, so expose ldconfig via tmpfiles.
    systemd.tmpfiles.rules = [
      "L+ /sbin - - - - /run/current-system/sw/sbin"
    ];

    services = {
      envfs = {
        enable = true;
      };
    };
  };
}

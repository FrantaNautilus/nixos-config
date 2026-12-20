{...}: {
  nixos.modules.rea = {
    pkgs,
    lib,
    ...
  }: let
    nodejs = pkgs.nodejs_22;
    reaVersion = "6.5.0";
    ghidraInstallDir = "${pkgs.ghidra}/lib/ghidra";
    # REA 6.5.0 rejects nixpkgs hopper 5.19.4. Do not set HOPPER_LAUNCHER_PATH.
    javaHome = "${pkgs.openjdk21}/lib/openjdk";
    rea = pkgs.writeShellScriptBin "rea" ''
      export JAVA_HOME="''${JAVA_HOME:-${javaHome}}"
      export GHIDRA_INSTALL_DIR="''${GHIDRA_INSTALL_DIR:-${ghidraInstallDir}}"
      export PATH="${
        lib.makeBinPath [
          nodejs
          pkgs.procps
          pkgs.python3
          pkgs.xorg-server
          pkgs.jadx
          pkgs.ghidra
          pkgs.openjdk21
        ]
      }:''${PATH}"
      exec ${nodejs}/bin/npx --yes rea-agents@${reaVersion} "$@"
    '';
  in {
    environment.systemPackages = [
      nodejs
      pkgs.openjdk21
      pkgs.ghidra
      pkgs.hopper
      pkgs.jadx
      pkgs.procps
      pkgs.python3
      pkgs.xorg-server
      pkgs.binwalk
      pkgs.apktool
      rea
    ];

    environment.sessionVariables = {
      JAVA_HOME = javaHome;
      GHIDRA_INSTALL_DIR = ghidraInstallDir;
    };
  };
}

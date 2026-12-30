{inputs, ...}: {
  nixos.modules.vineta-packages = {pkgs, ...}: let
    miractl = inputs.miractl.defaultPackage.x86_64-linux;
  in {
    environment.systemPackages = with pkgs; [
      wget
      gnumake
      pandoc
      manuskript
      neovim
      inputs.winapps.packages.${pkgs.stdenv.hostPlatform.system}.winapps
      inputs.winapps.packages.${pkgs.stdenv.hostPlatform.system}.winapps-launcher
      miractl
      file
      which
      tree
      usbutils
      gnused
      gnutar
      gawk
      zstd
      gnupg
      age
      sops
      ssh-to-age
      ffmpeg-full
      graphviz
    ];
  };
}

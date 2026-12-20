{inputs, ...}: {
  nixos.modules.vineta-packages = {pkgs, ...}: let
    miractl = inputs.miractl.defaultPackage.x86_64-linux;
  in {
    # List packages installed in system profile. To search, run:
    # $ nix search wget
    environment.systemPackages = with pkgs; [
      wget
      gnumake
      pandoc
      manuskript
      neovim
      # WinApps
      inputs.winapps.packages.${pkgs.stdenv.hostPlatform.system}.winapps
      inputs.winapps.packages.${pkgs.stdenv.hostPlatform.system}.winapps-launcher
      #Other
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
      git-agecrypt
      #agebox
      sops
      ssh-to-age
      ffmpeg-full
      #((pkgs.ffmpeg-full.override { withUnfree = true; }).overrideAttrs (_: { doCheck = false; }))
      #(pkgs.ffmpeg-full.override { withUnfree = true; })
      graphviz
      #klavaro
    ];
  };
}

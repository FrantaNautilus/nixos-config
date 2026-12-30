{inputs, ...}: {
  nixos.modules.leng-packages = {pkgs, ...}: let
    miractl = inputs.miractl.defaultPackage.x86_64-linux;
    antigravity-ide = inputs.antigravity-nix.packages.x86_64-linux.google-antigravity-ide;
  in {
    environment.systemPackages = with pkgs; [
      libayatana-appindicator
      inputs.neomacs.packages.${pkgs.stdenv.hostPlatform.system}.neomacs
      czkawka
      trashy
      lm_sensors
      gnome-boxes
      wget
      gnumake
      pandoc
      manuskript
      neovim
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
      ffmpeg
      graphviz
      mission-center
      sillytavern
      aichat
      llama-swap
      opencode
      zed-editor
      antigravity-ide
      devcontainer
      wl-clipboard
      doublecmd
    ];
  };
}

{inputs, ...}: {
  nixos.modules.rotfront-packages = {pkgs, ...}: let
    miractl = inputs.miractl.defaultPackage.x86_64-linux;
  in {
    environment.systemPackages = with pkgs; [
      wget
      gnumake
      pandoc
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
      ffmpeg-full
      himalaya
      llama-swap
    ];
  };
}

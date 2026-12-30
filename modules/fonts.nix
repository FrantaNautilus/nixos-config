{...}: {
  nixos.modules.fonts = {pkgs, ...}: {
    fonts.packages = with pkgs; [
      fira
      fira-code
      fira-math
      fira-mono
      monaspace
      iosevka-bin
      source-sans
      source-serif
      nerdfonts
    ];
  };
}

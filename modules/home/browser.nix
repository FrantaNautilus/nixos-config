{...}: {
  homeManager.modules.browser = {pkgs, ...}: {
    programs.librewolf = {
      enable = false;
      nativeMessagingHosts = [
        pkgs.kdePackages.plasma-browser-integration
        pkgs.keepassxc
        pkgs.jabref
      ];
      languagePacks = [
        "us"
      ];
      profiles = {
        default = {
          isDefault = true;
          extensions.packages = with pkgs.nur.repos.rycee.firefox-addons; [
            ublock-origin
            plasma-integration
            keepassxc-browser
            darkreader
            firefox-color
          ];
          settings = {
            "widget.use-xdg-desktop-portal.file-picker" = 1;
          };
        };
      };
    };
  };
}

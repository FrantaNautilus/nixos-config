{...}: {
  homeManager.modules.kde-packages = {pkgs, ...}: {
    home.packages = with pkgs; [
      krusader
      krename
      haruna
      kdePackages.krdc
      kdePackages.ksystemlog
      kdePackages.kcalc
      kdePackages.skanlite
      kdePackages.kalarm
      kdePackages.kleopatra
      kdePackages.korganizer
      kdePackages.kmail
      kdePackages.kontact
      kdePackages.kompare
      kdePackages.akregator
      kdePackages.ktorrent
      kdePackages.filelight
    ];
  };
}

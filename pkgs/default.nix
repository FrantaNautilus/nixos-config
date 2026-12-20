# Custom packages, that can be defined similarly to ones from nixpkgs
# You can use them in your configuration by calling pkgs.example
final: prev: {
  # GNOME 51 removed `resource:///org/gnome/shell/ui/pointerWatcher.js` in favour
  # of `global.backend.get_cursor_tracker()`. ArcMenu 69.2 (still current in
  # nixpkgs) imports the removed module, so the extension fails to load with:
  #   ImportError: Unable to load file from:
  #   resource:///org/gnome/shell/ui/pointerWatcher.js
  # Upstream fixed this in v70.0, the first release declaring shell-version 51.
  # The nixpkgs `fix_gmenu.patch` still applies to v70.0 unchanged.
  gnomeExtensions = prev.gnomeExtensions // {
    arcmenu = prev.gnomeExtensions.arcmenu.overrideAttrs (oldAttrs: {
      version = "70.0";
      src = prev.fetchFromGitLab {
        owner = "arcmenu";
        repo = "ArcMenu";
        rev = "c0b8a4d3e303e1d8abce1cf069b01ec6a6fa7b80"; # tag v70.0
        hash = "sha256-ir+N1SaR8g+b4CUW0VcTE3PLd7aUGz2coCDqgtZVT/A=";
      };
    });
  };

  # example = prev.callPackage ./example { };
}

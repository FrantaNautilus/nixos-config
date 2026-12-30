final: prev: {
  # GNOME 51 removed `resource:///org/gnome/shell/ui/pointerWatcher.js` in favour
  # of `global.backend.get_cursor_tracker()`. ArcMenu 69.2 (still current in
  # nixpkgs) imports the removed module, so the extension fails to load.
  # Upstream fixed this in v70.0, the first release declaring shell-version 51.
  gnomeExtensions =
    prev.gnomeExtensions
    // {
      arcmenu = prev.gnomeExtensions.arcmenu.overrideAttrs (_: {
        version = "70.0";
        src = prev.fetchFromGitLab {
          owner = "arcmenu";
          repo = "ArcMenu";
          rev = "c0b8a4d3e303e1d8abce1cf069b01ec6a6fa7b80"; # tag v70.0
          hash = "sha256-ir+N1SaR8g+b4CUW0VcTE3PLd7aUGz2coCDqgtZVT/A=";
        };
      });
    };
}

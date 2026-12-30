{...}: {
  homeManager.modules.tex = {pkgs, ...}: {
    home.packages = with pkgs; [
      texliveFull
      texlab
    ];
  };
}

{...}: {
  homeManager.modules.vscode = {pkgs, ...}: {
    home.packages = with pkgs; [
      vscode-fhs
    ];
  };
}

{...}: {
  homeManager.modules.vscode = {pkgs, ...}: {
    # programs.vscode = {
    #   enable = true;
    # };
    home.packages = with pkgs; [
      vscode-fhs
    ];
  };
}

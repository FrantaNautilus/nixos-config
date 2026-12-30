{...}: {
  homeManager.modules.git = {
    programs.git = {
      enable = true;
      settings = {
        user.useConfigOnly = true;
        init.defaultBranch = "main";
      };
      includes = [{path = "~/.config/git/identities.inc";}];
    };
    programs.lazygit.enable = true;
  };
}

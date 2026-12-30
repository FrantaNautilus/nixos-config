{...}: {
  homeManager.modules.shell = {
    programs.bash = {
      enable = true;
      enableCompletion = true;
      bashrcExtra = ''
        export PATH="$PATH:$HOME/bin:$HOME/.local/bin"
      '';

      shellAliases = {
        h = "harbor";
        e = "emacs";
        y = "yazi";
        v = "neovim";
      };
    };
    programs.starship = {
      enable = true;
      settings = {
        add_newline = false;
        aws.disabled = true;
        gcloud.disabled = true;
        line_break.disabled = true;
      };
    };
    programs.alacritty = {
      enable = false;
      settings = {
        env.TERM = "xterm-256color";
        font.size = 12;
        scrolling.multiplier = 5;
        selection.save_to_clipboard = true;
      };
    };
  };
}

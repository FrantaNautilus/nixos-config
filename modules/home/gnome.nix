{...}: {
  homeManager.modules.gnome = {
    programs.gnome-shell.enable = true;
    services.gnome-keyring.enable = true;
  };
}

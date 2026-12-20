{...}: {
  homeManager.modules.gnome = {pkgs, ...}: {
    programs.gnome-shell = {
      enable = true;
      #input.keyboard = {
      #  layouts = [{layout = "us";}] ++ private.userv.layoutsExtra;
      #};
    };
    services.gnome-keyring.enable = true;
  };
}

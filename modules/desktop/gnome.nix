top: {
  nixos.modules.gnome = {
    config,
    pkgs,
    ...
  }: {
    home-manager.users.${config.private.user0.userName}.imports = [
      top.config.homeManager.modules.gnome
    ];

    services.xserver = {
      enable = true;
      xkb = {
        layout = "us";
        variant = "";
      };
    };

    services.displayManager.gdm.enable = true;
    services.desktopManager.gnome.enable = true;

    environment.systemPackages = with pkgs; [
      ffmpegthumbnailer
      gst_all_1.gst-libav
      gst_all_1.gstreamer
      gst_all_1.gst-plugins-good
      gst_all_1.gst-plugins-base
      gst_all_1.gst-plugins-bad
      gst_all_1.gst-plugins-ugly
      ghostty
      refine
      gnomeExtensions.arcmenu
    ];
  };
}

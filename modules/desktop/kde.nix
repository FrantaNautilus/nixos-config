top: {
  nixos.modules.kde = {
    config,
    pkgs,
    ...
  }: {
    security.pam.services.${config.private.user0.userName}.kwallet.enable = true;
    home-manager.sharedModules = [
      top.inputs.plasma-manager.homeModules.plasma-manager
    ];
    home-manager.users.${config.private.user0.userName}.imports = [
      top.config.homeManager.modules.plasma
      top.config.homeManager.modules.kde-packages
    ];

    services.xserver = {
      enable = true;
      xkb = {
        layout = "us";
        variant = "";
      };
    };

    services.displayManager.sddm.enable = true;
    services.desktopManager.plasma6.enable = true;

    programs.kde-pim = {
      enable = true;
      kmail = true;
      kontact = true;
      merkuro = true;
    };
    programs.partition-manager.enable = true;
    programs.kdeconnect.enable = true;

    environment.systemPackages = with pkgs; [
      supergfxctl-plasmoid
      application-title-bar
      kdePackages.kdepim-addons
      kdePackages.akonadi
      kdePackages.akonadi-mime
      kdePackages.akonadi-search
      kdePackages.akonadi-contacts
      kdePackages.akonadi-calendar
      kdePackages.akonadi-import-wizard
      kdePackages.akonadi-calendar-tools
      kdePackages.akonadiconsole
      kdePackages.kdepim-runtime
      kdePackages.messagelib
      kdePackages.qtsvg
      kdePackages.kwallet
      kdePackages.kwalletmanager
      kdePackages.kwallet-pam
      kdePackages.signon-kwallet-extension
    ];
    programs.ssh = {
      startAgent = true;
      enableAskPassword = true;
      askPassword = pkgs.lib.mkForce "${pkgs.kdePackages.ksshaskpass.out}/bin/ksshaskpass";
    };
    environment.variables = {
      SSH_ASKPASS_REQUIRE = "prefer";
    };
  };
}

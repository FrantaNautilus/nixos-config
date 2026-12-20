{...}: {
  nixos.modules.avahi = {...}: {
    services.avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
      #publish = {
      #    enable = true;
      #    userServices = true;
      #};
    };
    # AirPrinting
    #services.printing = {
    #    listenAddresses = [ "*:631" ];
    #    allowFrom = [ "all" ];
    #    browsing = true;
    #    defaultShared = true;
    #    openFirewall = true;
    #};
  };
}

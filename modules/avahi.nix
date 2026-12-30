{...}: {
  nixos.modules.avahi = {...}: {
    services.avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
    };
  };
}

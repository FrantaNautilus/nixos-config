{...}: {
  nixos.modules.virtualisation = {pkgs, ...}: {
    virtualisation.containers.enable = true;
    virtualisation = {
      podman = {
        enable = false;
        dockerCompat = true;
        defaultNetwork.settings.dns_enabled = true;
      };
      docker.enable = true;
    };
    environment.systemPackages = with pkgs; [
      dive
      docker-compose
    ];
  };
}

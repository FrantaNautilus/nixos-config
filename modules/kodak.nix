{inputs, ...}: {
  nixos.modules.kodak = {
    lib,
    pkgs,
    ...
  }: let
    system = pkgs.stdenv.hostPlatform.system;
  in {
    hardware.sane.enable = true;
    # NixOS installs extraBackends into the system profile and udev, then
    # generates dll.d/nixos.conf from saneBackendNames. Use the complete
    # package once so its CLI and integrations share the same backend.
    hardware.sane.extraBackends =
      lib.optional (inputs.kodak ? packages)
      (inputs.kodak.packages.${system}.default
        // {
          saneBackendNames = ["kodak_i2000"];
        });
  };
}

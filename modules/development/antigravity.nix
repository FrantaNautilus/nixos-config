{inputs, ...}: {
  nixos.modules.antigravity = {pkgs, ...}: let
    apps = inputs.antigravity-nix.packages.${pkgs.stdenv.hostPlatform.system};
  in {
    environment.systemPackages = [apps.default apps.google-antigravity-cli];
  };
}

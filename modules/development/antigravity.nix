top: {
  nixos.modules.antigravity = {
    config,
    pkgs,
    ...
  }: let
    apps = top.inputs.antigravity-nix.packages.${pkgs.stdenv.hostPlatform.system};
  in {
    environment.systemPackages = [apps.default apps.google-antigravity-cli];
    home-manager.users.${config.private.user0.userName}.programs.bash.shellAliases.agy-keyring =
      "env -u SSH_CONNECTION -u SSH_CLIENT -u SSH_TTY agy";
  };
}

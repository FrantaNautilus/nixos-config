{
  config,
  inputs,
  ...
}: {
  nixos.modules.hylom =
    if inputs.hylom ? nixosModules
    then {
      home-manager.users.${config.private.userv.userName}.imports = [config.homeManager.modules.hylom];

      imports = [
        inputs.hylom.nixosModules.default
      ];

      # Install LUIF, luifd, luif-connect, Probe, myrph-host, and Myrph,
      # and run the persistent per-user luifd knowledge hub service.
      programs.hylom = {
        enable = true;
        luifd = {
          enable = true;
          storePath = "%h/.local/share/hylom/store.sqlite";
          externalExportAll = false;
          environmentFile = "-%h/.config/hylom/env";
        };
      };
    }
    else {};
  homeManager.modules.hylom = {
    imports = [
      inputs.hylom.homeManagerModules.default
    ];

    # Install Hylom external-agent extensions for Antigravity, Codex, and OpenCode.
    programs.hylom = {
      enable = true;
      integrations = {
        antigravity.enable = true;
        codex.enable = true;
        opencode.enable = true;
      };
    };
  };
}

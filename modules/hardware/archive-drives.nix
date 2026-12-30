{...}: {
  nixos.modules.archive-drives = {
    config,
    lib,
    pkgs,
    ...
  }: let
    drives = config.private.archiveDrives or [];
    wwns = map (drive: drive.wwn) drives;
    volumes = builtins.filter (drive: drive ? uuid) drives;
    validUuid = uuid:
      builtins.match "[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}" uuid
      != null
      || builtins.match "[0-9A-F]{16}" uuid != null;
    valid = drive:
      builtins.match "0x[0-9a-f]{16}" drive.wwn
      != null
      && (!(drive ? uuid) || validUuid drive.uuid);
    sleepModes = ["suspend" "hibernate" "hybrid-sleep" "suspend-then-hibernate"];
    user = builtins.toJSON config.private.user0.userName;
    allowed = builtins.toJSON (builtins.listToAttrs (map (d: lib.nameValuePair d.wwn d.uuid) volumes));
  in
    lib.mkIf (drives != []) {
      assertions = [
        {
          assertion = builtins.all valid drives && lib.length (lib.unique wwns) == lib.length drives;
          message = "archiveDrives needs unique whole-drive WWNs and optional filesystem UUIDs";
        }
      ];

      # Keep the archive disks visible but opt them out of desktop automount.
      services.udev.extraRules =
        lib.concatMapStringsSep "\n" (wwn: ''
          SUBSYSTEM=="block", ENV{ID_WWN}=="${wwn}", ENV{UDISKS_AUTO}="0"
        '')
        wwns;

      # Leave mounting to Files. Never authorize formatting, unlocking or other users.
      security.polkit.extraConfig = ''
        polkit.addRule(function(action, subject) {
          if (action.id !== "org.freedesktop.udisks2.filesystem-mount-system" ||
              !subject.local || !subject.active || subject.user !== ${user})
            return;
          var volumes = ${allowed};
          var wwn = action.lookup("drive.wwn");
          if (Object.prototype.hasOwnProperty.call(volumes, wwn) &&
              action.lookup("id.uuid") === volumes[wwn])
            return polkit.Result.YES;
        });
      '';

      environment.systemPackages = [pkgs.hdparm pkgs.smartmontools];
      systemd.services.archive-standby = {
        description = "Put idle unmounted archive drives into ATA standby";
        wantedBy = ["multi-user.target"];
        serviceConfig = {
          ExecStart = lib.escapeShellArgs ([
              (lib.getExe pkgs.python3)
              "${../../scripts/archive-standby.py}"
              (lib.getExe' pkgs.hdparm "hdparm")
            ]
            ++ wwns);
          Restart = "on-failure";
          RestartSec = 60;
          NoNewPrivileges = true;
          ProtectSystem = "strict";
          ProtectHome = true;
        };
      };
      systemd.services.archive-standby-resume = {
        description = "Reset archive drive standby countdown after resume";
        wantedBy = map (mode: "${mode}.target") sleepModes;
        after = map (mode: "systemd-${mode}.service") sleepModes;
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${pkgs.systemd}/bin/systemctl try-restart archive-standby.service";
        };
      };
    };
}

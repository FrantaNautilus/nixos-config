{...}: {
  nixos.modules.gtr9-fans = {
    boot.kernelModules = ["it87"];
    boot.extraModprobeConfig = ''
      options it87 force_id=0x8603 ignore_resource_conflict=1
    '';

    # Keep the NixOS fancontrol restart hook on resume.
    hardware.fancontrol = {
      enable = true;
      config = builtins.readFile ../../hosts/leng/pwmconfig.txt;
    };

    systemd.services.fancontrol = {
      after = ["systemd-modules-load.service"];
      serviceConfig.RuntimeDirectory = "fancontrol";
      # The hwmon index can change on each boot. Resolve the physical device
      # on every start and reject a different chip before touching any PWM.
      preStart = ''
        shopt -s nullglob
        chips=(/sys/devices/platform/it87.2608/hwmon/hwmon*)
        if [[ ''${#chips[@]} != 1 || $(cat "''${chips[0]}/name") != it8603 ]]; then
          echo "Expected one IT8603 at it87.2608" >&2
          exit 1
        fi
        for file in temp1_input fan2_input pwm{2,3}{,_enable}; do
          if [[ ! -r "''${chips[0]}/$file" ]]; then
            echo "Missing IT8603 attribute: $file" >&2
            exit 1
          fi
        done
        ln -sfnT "''${chips[0]}" /run/fancontrol/chip
      '';
    };
  };
}

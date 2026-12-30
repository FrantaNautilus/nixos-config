{...}: {
  nixos.modules.rotfront-graphics = {
    config,
    pkgs,
    ...
  }: let
    gpu = "0000:01:00.0";
    watts = 440;
    smi = "${config.hardware.nvidia.package.bin}/bin/nvidia-smi";
    sleepModes = ["suspend" "hibernate" "hybrid-sleep" "suspend-then-hibernate"];
  in {
    hardware.nvidia.open = true;
    services.xserver.videoDrivers = ["nvidia"];
    hardware.nvidia.powerManagement = {
      enable = true;
    };
    hardware.nvidia.nvidiaSettings = true;
    # Keep driver state when the last CUDA client exits.
    hardware.nvidia.nvidiaPersistenced = true;
    systemd.services.rotfront-gpu-power-limit = {
      description = "Set GPU power limit to ${toString watts} W";
      wantedBy = ["multi-user.target"] ++ map (mode: "${mode}.target") sleepModes;
      wants = ["nvidia-persistenced.service"];
      after =
        ["nvidia-persistenced.service" "nvidia-resume.service"]
        ++ map (mode: "systemd-${mode}.service") sleepModes;
      # Leave the oneshot inactive so each resume can run it again.
      serviceConfig.Type = "oneshot";
      script = ''
        export LC_ALL=C
        smi=(${smi} -i ${gpu})
        model=$("''${smi[@]}" --query-gpu=name --format=csv,noheader)
        if [[ "$model" != "NVIDIA GeForce RTX 5090" ]]; then
          echo "Unexpected GPU at ${gpu}: $model" >&2
          exit 1
        fi
        "''${smi[@]}" --power-limit=${toString watts}
        limit=$("''${smi[@]}" --query-gpu=enforced.power.limit --format=csv,noheader,nounits)
        echo "$model enforced power limit: $limit W"
        [[ "$limit" =~ ^${toString watts}([.]0+)?$ ]]
      '';
    };
    # Keep VA-API video acceleration on the Intel iGPU (iHD), not nvidia-vaapi-driver.
    hardware.nvidia.videoAcceleration = false;
    hardware.nvidia.prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true;
      };
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
    };
    hardware.nvidia-container-toolkit = {
      enable = true;
    };

    hardware.graphics = {
      enable = true;
      extraPackages = with pkgs; [
        intel-media-driver
        vpl-gpu-rt
      ];
    };

    environment.sessionVariables.LIBVA_DRIVER_NAME = "iHD";
  };
}

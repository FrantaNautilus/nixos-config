{config, ...}: {
  nixos.modules.rotfront-inference = {
    pkgs,
    lib,
    ...
  }: let
    docker = lib.getExe' pkgs.docker-client "docker";
    modelsDir = "/home/${config.private.userv.userName}/models";
    qwenDir = "${modelsDir}/Qwen4-35B-A3B-Uncensored-GGUF";
    llamaCppImage = "ghcr.io/ggml-org/llama.cpp:server-cuda13";
    modelId = "qwen4-35b-a3b-uncensored";

    llamaSwapSettings = {
      healthCheckTimeout = 900;
      logLevel = "info";
      logToStdout = "proxy";
      startPort = 10001;
      unloadTimeout = 60;

      models.${modelId} = {
        proxy = "http://127.0.0.1:\${PORT}";
        # Official llama.cpp CUDA container; nixpkgs has no cached llama-cpp-cuda build.
        cmd = ''
          ${docker} run --rm --init --name ''${MODEL_ID}
            --device nvidia.com/gpu=all
            --network host
            -v ${qwenDir}:/models:ro
            --entrypoint /app/llama-server
            ${llamaCppImage}
            --host 127.0.0.1 --port ''${PORT}
            --alias ''${MODEL_ID}
            --model /models/Qwen4-35B-A3B-Uncensored-Q4_K_M.gguf
            --mmproj /models/mmproj-Qwen4-35B-A3B-Uncensored-BF16.gguf
            --image-min-tokens 1024
            --model-draft /models/mtp-Qwen4-35B-A3B-Uncensored-Q8_0.gguf
            --spec-type draft-mtp --spec-draft-n-max 3
            --ctx-size 65536
            --n-gpu-layers 999
            --flash-attn on
            --cache-type-k q8_0 --cache-type-v q4_0
            --lazy-mode auto
            --jinja
        '';
        cmdStop = "${docker} stop \${MODEL_ID}";
        ttl = 0;
        aliases = ["qwen4-35b-a3b"];
      };
    };
  in {
    services.llama-swap = {
      enable = true;
      package = pkgs.llama-swap;
      listenAddress = "127.0.0.1";
      port = 8080;
      validateConfigFile = true;
      settings = llamaSwapSettings;
    };

    # The stock NixOS llama-swap service is heavily sandboxed as a DynamicUser.
    # It needs to reach /var/run/docker.sock to launch the official llama.cpp
    # containers, so run it as a dedicated user in the docker group instead.
    systemd.services.llama-swap = {
      after = [
        "docker.service"
        "nvidia-container-toolkit-cdi-generator.service"
      ];
      wants = [
        "docker.service"
        "nvidia-container-toolkit-cdi-generator.service"
      ];
      path = [pkgs.docker-client];
      environment.HOME = "/var/lib/llama-swap";
      serviceConfig = {
        DynamicUser = lib.mkForce false;
        User = lib.mkForce "llama-swap";
        Group = lib.mkForce "llama-swap";
        SupplementaryGroups = lib.mkForce ["docker"];
        PrivateUsers = lib.mkForce false;
        ProtectHome = lib.mkForce false;
        ProtectSystem = lib.mkForce "full";
        StateDirectory = lib.mkForce "llama-swap";
        CacheDirectory = lib.mkForce "llama-swap";
      };
    };

    users.users.llama-swap = {
      isSystemUser = true;
      group = "llama-swap";
      extraGroups = ["docker"];
    };
    users.groups.llama-swap = {};
  };
}

{inputs, ...}: {
  nixos.modules.leng-packages = {
    pkgs,
    lib,
    ...
  }: let
    miractl = inputs.miractl.defaultPackage.x86_64-linux;
    llmAgents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
    # Set to true to switch antigravity-cli from antigravity-nix to numtide/llm-agents.nix
    useNumtideAntigravityCli = false;
    antigravity = inputs.antigravity-nix.packages.x86_64-linux.default; # Base App
    antigravity-ide = inputs.antigravity-nix.packages.x86_64-linux.google-antigravity-ide; # IDE
    antigravity-cli =
      if useNumtideAntigravityCli
      then llmAgents.antigravity-cli
      else inputs.antigravity-nix.packages.x86_64-linux.google-antigravity-cli; # CLI
    openspec = inputs.openspec.packages.x86_64-linux.default;

    # 1. Source (Keep your FIXED hash here from the previous step)
    src = pkgs.fetchFromGitHub {
      owner = "kooshi";
      repo = "llama-swappo";
      rev = "b7a14d2412a85d9b6d02cdd2d70cefe436b9c571";
      # Ensure this is the hash you already found and fixed:
      hash = "sha256-Zki5G7xIoI0dU9Ie+KloSMINKGqne5dpQB/ryqhm5As=";
    };

    version = "0.0.0+20260103";

    # 2. Define UI (Refactored to use buildNpmPackage directly)
    swappo-ui = pkgs.buildNpmPackage {
      pname = "llama-swappo-ui";
      inherit version src;

      # This will now correctly trigger a hash mismatch error
      npmDepsHash = "sha256-RKPcMwJ0qVOgbTxoGryrLn7AW0Bfmv9WasoY+gw4B30=";

      # Tell the builder to enter the 'ui' subdirectory
      sourceRoot = "${src.name}/ui";

      # Inherit the build logic from the original package
      postPatch = ''
        substituteInPlace vite.config.ts \
          --replace-fail "../proxy/ui_dist" "${placeholder "out"}/ui_dist"
      '';

      postInstall = ''
        rm -rf $out/lib
      '';
    };

    # 3. Backend (Same as before)
    llama-swappo = pkgs.buildGoModule {
      pname = "llama-swappo";
      inherit version src;

      # You will fix this hash in the final step
      vendorHash = "sha256-XiDYlw/byu8CWvg4KSPC7m8PGCZXtp08Y1velx4BR8U=";

      inherit (pkgs.llama-swap) nativeBuildInputs excludedPackages checkFlags meta;

      ldflags = ["-s" "-w" "-X main.version=${version}"];

      doCheck = false;

      preBuild = ''
        echo "${src.rev}" > COMMIT
        echo "1970-01-01T00:00:00Z" > SOURCE_DATE_EPOCH
        ldflags+=" -X main.commit=$(cat COMMIT)"
        ldflags+=" -X main.date=$(cat SOURCE_DATE_EPOCH)"
        cp -r ${swappo-ui}/ui_dist proxy/
      '';
    };
  in {
    # List packages installed in system profile. To search, run:
    # $ nix search wget
    environment.systemPackages = with pkgs; [
      libayatana-appindicator
      inputs.neomacs.packages.${pkgs.stdenv.hostPlatform.system}.neomacs
      #inputs.uwiki.packages.${pkgs.stdenv.hostPlatform.system}.uwiki
      czkawka
      trashy
      lm_sensors
      gnome-boxes
      wget
      gnumake
      pandoc
      manuskript
      neovim
      # WinApps
      #inputs.winapps.packages.${system}.winapps
      #inputs.winapps.packages.${system}.winapps-launcher # optional
      #Other
      miractl
      file
      which
      tree
      usbutils
      gnused
      gnutar
      gawk
      zstd
      gnupg
      age
      git-agecrypt
      #agebox
      sops
      ssh-to-age
      #mogan
      #inputs.mogan
      ffmpeg
      #((pkgs.ffmpeg-full.override { withUnfree = true; }).overrideAttrs (_: { doCheck = false; }))
      #(pkgs.ffmpeg-full.override { withUnfree = true; })
      graphviz
      mission-center
      #klavaro
      # LLMs
      #crush
      sillytavern
      aichat
      #llm
      #llm-ls
      #goose-cli
      #llama-cpp
      llama-swap
      opencode
      #crewai
      zed-editor
      #lmstudio
      #mcphost
      antigravity
      antigravity-ide
      antigravity-cli
      llmAgents.codex
      llmAgents.chatgpt # OpenAI desktop (ChatGPT & Codex)
      #openspec
      devcontainer
      wl-clipboard
      doublecmd
      bubblewrap
    ];
  };
}

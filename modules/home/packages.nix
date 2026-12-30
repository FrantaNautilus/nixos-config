{...}: {
  homeManager.modules.extra-tools = {pkgs, ...}: {
    home.packages = with pkgs; [freerdp fx bmm];
    programs.bash.shellAliases.ollama = "harbor ollama";
  };
  homeManager.modules.packages = {pkgs, ...}: {
    home.packages = with pkgs; [
      (brave.override {
        commandLineArgs = [
          "--enable-features=AcceleratedVideoEncoder,VaapiOnNvidiaGPUs,VaapiIgnoreDriverChecks,Vulkan,DefaultANGLEVulkan,VulkanFromANGLE"
          "--enable-features=VaapiIgnoreDriverChecks,VaapiVideoDecoder,PlatformHEVCDecoderSupport"
          "--enable-features=UseMultiPlaneFormatForHardwareVideo"
          "--ignore-gpu-blocklist"
          "--enable-zero-copy"
          "--ozone-platform=wayland"
        ];
      })
      bat
      eza
      sioyek
      jabref
      onlyoffice-desktopeditors
      texmacs
      keepassxc
      fido2-manage
      glow
      marksman
      bash-language-server
    ];
  };
}

top: {
  nixos.modules.strix-halo-128 = {
    config,
    pkgs,
    ...
  }: {
    imports = [
      top.inputs.nixos-hardware.nixosModules.common-cpu-amd
      top.inputs.nixos-hardware.nixosModules.common-cpu-amd-pstate
      top.inputs.nixos-hardware.nixosModules.common-gpu-amd
      top.inputs.nix-amd-ai.nixosModules.default
      top.config.nixos.modules.rocm
    ];

    environment.systemPackages = [
      pkgs.rocmPackages.rocm-smi
      top.inputs.nix-strix-halo.packages.${pkgs.stdenv.hostPlatform.system}.therock-rocm
    ];

    boot.kernelParams = [
      "amd_iommu=on"
      "amdgpu.cwsr_enable=0"
      "amdgpu.no_system_mem_limit=1"
      "amdgpu.gpu_recovery=1"
      "iommu=pt"
      "amdgpu.gttsize=114688"
      "ttm.pages_limit=29360128"
      "ttm.page_pool_size=29360128"
    ];

    hardware.amd-npu = {
      enable = true;
      lemonade.user = config.private.user0.userName;
      enableFastFlowLM = true;
      enableLemonade = true;
      enableROCm = true;
      enableVulkan = true;
    };
  };
}

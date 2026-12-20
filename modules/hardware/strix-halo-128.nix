{
  config,
  inputs,
  ...
}: {
  nixos.modules.strix-halo-128 = {pkgs, ...}: {
    imports = [
      inputs.nixos-hardware.nixosModules.common-cpu-amd
      inputs.nixos-hardware.nixosModules.common-cpu-amd-pstate
      inputs.nixos-hardware.nixosModules.common-gpu-amd
      inputs.nix-amd-ai.nixosModules.default
      config.nixos.modules.rocm
    ];

    environment.systemPackages = [
      pkgs.rocmPackages.rocm-smi
      inputs.nix-strix-halo.packages.${pkgs.stdenv.hostPlatform.system}.therock-rocm
    ];

    # Tested on Leng with 128 GiB. Validate the memory budget on each new device.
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
      lemonade.user = config.private.userv.userName;
      enableFastFlowLM = true; # LLM inference on NPU
      enableLemonade = true; # OpenAI-compatible API server
      enableROCm = true; # Declaratively wires ROCm GPU backends for Lemonade
      enableVulkan = true; # Declaratively wires Vulkan GPU backends for Lemonade
    };
  };
}

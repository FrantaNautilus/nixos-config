{...}: {
  nixos.modules.qemu = {config, ...}: {
    users.groups.libvirtd.members = config.private.qemuUsers;

    programs.virt-manager.enable = true;
    virtualisation.libvirtd.enable = true;
    virtualisation.spiceUSBRedirection.enable = true;
  };
}

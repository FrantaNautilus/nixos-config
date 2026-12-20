{config, ...}: {
  nixos.modules.qemu = {
    users.groups.libvirtd.members = config.private.qemuUsers;

    programs.virt-manager = {
      enable = true;
      #package = pkgs.virt-manager-qt;
    };

    virtualisation.libvirtd.enable = true;

    virtualisation.spiceUSBRedirection.enable = true;
  };
}

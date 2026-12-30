{...}: {
  nixos.modules.nixpkgs = {
    nixpkgs.overlays = [(import ../pkgs)];
    nixpkgs.config.allowUnfree = true;
  };
}

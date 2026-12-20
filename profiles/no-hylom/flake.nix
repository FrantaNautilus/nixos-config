{
  description = "Public builds omit the local Hylom checkout";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  outputs = {...}: {};
}

{
  description = "Default empty local extras for public builds";
  outputs = _: {
    nixosModules = {};
    homeManagerModules = {};
  };
}

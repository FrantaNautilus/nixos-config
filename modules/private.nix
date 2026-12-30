{
  inputs,
  lib,
  ...
}: let
  example = builtins.fromJSON (builtins.readFile ../profiles/example/profile.json);
  validateProfile = profile: let
    required = ["root" "boot"] ++ lib.optional (profile.host != "leng") "swap";
    validDisk = key: builtins.match "[0-9a-fA-F-]+" (profile.disks.${key} or "") != null;
  in
    if profile ? userv && !(profile ? user0)
    then throw "Rename 'userv' to 'user0' in your local profile.json"
    else if profile.host == null
    then example
    else if !(builtins.elem profile.host ["leng" "vineta" "rotfront"])
    then throw "Unknown personal profile host"
    else if !(builtins.all validDisk required)
    then throw "Replace the example disk identifiers with the machine's UUIDs"
    else
      example
      // profile
      // {
        disks = example.disks // (profile.disks or {});
        user0 = example.user0 // (profile.user0 or {});
      };
in {
  options.privateLib.validateProfile = lib.mkOption {
    type = lib.types.raw;
    readOnly = true;
    default = validateProfile;
  };

  config.flake.lib.validateProfile = validateProfile;

  config.nixos.modules.private = {
    options.private = lib.mkOption {
      type = lib.types.attrs;
      default = validateProfile (builtins.fromJSON (builtins.readFile (inputs.personal + "/profile.json")));
      description = "Non-secret per-machine profile settings.";
    };
  };
}

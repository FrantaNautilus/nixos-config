{
  inputs,
  lib,
  ...
}: let
  profile = builtins.fromJSON (builtins.readFile (inputs.personal + "/profile.json"));
  example = builtins.fromJSON (builtins.readFile ../profiles/example/profile.json);
  required = ["root" "boot"] ++ lib.optional (profile.host != "leng") "swap";
  validDisk = key: builtins.match "[0-9a-fA-F-]+" (profile.disks.${key} or "") != null;
in {
  options.private = lib.mkOption {
    type = lib.types.attrs;
    description = "Non-secret account and hardware settings for one machine";
  };

  config.private =
    if profile.host == null
    then example
    else if !(builtins.elem profile.host ["leng" "vineta" "rotfront"])
    then throw "Unknown personal profile host"
    else if !(builtins.all validDisk required)
    then throw "Replace the example disk identifiers with the machine's UUIDs"
    else profile // {disks = example.disks // profile.disks;};
}

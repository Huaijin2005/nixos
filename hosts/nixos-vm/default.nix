{ ... }:

{
  imports = [
    ./configuration.nix
    ../../modules
    ../../modules/sops.nix
    ../../modules/wms/niri-dms
  ];
}

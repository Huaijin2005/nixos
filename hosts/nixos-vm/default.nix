{ ... }:

{
  imports = [
    ./configuration.nix
    ../../modules
    (import ../../modules/shell { user = "huaijin"; })
    ../../modules/compatible/nix-ld.nix
    ../../modules/desktop
    ../../modules/input/fcitx5-rime.nix
    ../../modules/sops.nix
    ../../modules/desktop/niri-dms
  ];
}

{ ... }:

{
  imports = [
    ./configuration.nix
    ../../modules
    ../../modules/compatible/nix-ld.nix
    ../../modules/desktop
    ../../modules/input/fcitx5-rime.nix
    ../../modules/sops.nix
    ../../modules/desktop/niri-dms
  ];
}

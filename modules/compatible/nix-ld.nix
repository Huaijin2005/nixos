{ lib, ... }:

{
  # Provide a dynamic linker for binaries built outside Nix.
  programs.nix-ld.enable = lib.mkDefault true;
}

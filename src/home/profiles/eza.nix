{
  lib,
  ...
}:
let
  inherit (lib)
    mkDefault
    ;
in
{
  programs = {
    eza = {
      enable = mkDefault true;
    };
  };
}

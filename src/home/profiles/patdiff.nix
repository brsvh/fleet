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
    patdiff = {
      enable = mkDefault true;
    };
  };
}

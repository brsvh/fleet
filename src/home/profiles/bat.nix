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
    bat = {
      enable = mkDefault true;
    };
  };
}

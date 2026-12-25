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
    delta = {
      enable = mkDefault true;
    };
  };
}

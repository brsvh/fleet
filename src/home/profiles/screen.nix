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
    screen = {
      enable = mkDefault true;
    };
  };
}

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
    fd = {
      enable = mkDefault true;
    };
  };
}

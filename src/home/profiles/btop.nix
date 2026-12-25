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
    btop = {
      enable = mkDefault true;
    };
  };
}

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
    ripgrep = {
      enable = mkDefault true;
    };
  };
}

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
    jq = {
      enable = mkDefault true;
    };
  };
}

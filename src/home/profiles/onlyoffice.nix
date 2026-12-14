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
    onlyoffice = {
      enable = mkDefault true;
    };
  };
}

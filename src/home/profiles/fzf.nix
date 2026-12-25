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
    fzf = {
      enable = mkDefault true;
    };
  };
}

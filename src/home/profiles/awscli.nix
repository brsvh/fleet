{
  home,
  lib,
  ...
}:
let
  inherit (lib)
    mkDefault
    ;
in
{
  imports = [
    home.profiles.xdg
  ];

  programs = {
    awscli = {
      enable = mkDefault true;
    };
  };
}

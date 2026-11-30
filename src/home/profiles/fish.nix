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
    home.profiles.man
  ];

  home = {
    shell = {
      enableFishIntegration = mkDefault true;
    };
  };

  programs = {
    fish = {
      enable = mkDefault true;
    };
  };
}

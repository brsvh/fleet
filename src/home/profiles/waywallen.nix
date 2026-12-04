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
    home.modules.waywallen
  ];

  services = {
    waywallen = {
      enable = mkDefault true;
    };
  };
}

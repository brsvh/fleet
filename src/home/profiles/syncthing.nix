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
    home.modules.syncthing
  ];

  services = {
    syncthing = {
      sync = {
        enable = mkDefault true;
      };
    };
  };
}

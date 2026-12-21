{
  config,
  home,
  lib,
  ...
}:
let
  inherit (lib)
    mkIf
    ;
in
{
  imports = [
    home.profiles.xdg
  ];

  home = {
    sessionVariables =
      mkIf config.home.preferXdgDirectories
        {
          GHCUP_USE_XDG_DIRS = "1";
          STACK_XDG = "1";
        };
  };
}

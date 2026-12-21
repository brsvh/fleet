{
  config,
  home,
  lib,
  ...
}:
let
  inherit (config.home)
    homeDirectory
    ;

  inherit (config.xdg)
    cacheHome
    dataHome
    ;

  inherit (lib)
    mkDefault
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
          BUN_INSTALL = "${dataHome}/bun";
        };
  };

  programs = {
    bun = {
      enable = mkDefault true;

      settings = mkIf config.home.preferXdgDirectories {
        install = {
          cache = {
            dir = "${cacheHome}/bun/install/cache";
          };

          globalBinDir = "${homeDirectory}/.local/bin";
          globalDir = "${dataHome}/bun/install/global";
        };
      };
    };
  };
}

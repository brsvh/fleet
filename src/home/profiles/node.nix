{
  config,
  home,
  lib,
  ...
}:
let
  inherit (config.xdg)
    cacheHome
    stateHome
    ;

  inherit (lib)
    mkIf
    ;
in
{
  imports = [
    home.profiles.npm
    home.profiles.xdg
  ];

  home = {
    sessionVariables =
      mkIf config.home.preferXdgDirectories
        {
          NODE_COMPILE_CACHE = "${cacheHome}/node/compile-cache";
          NODE_REPL_HISTORY = "${stateHome}/node/repl_history";
        };
  };

  xdg = mkIf config.home.preferXdgDirectories {
    stateFile = {
      "node/.keep" = {
        text = ''
          This file is to keep the directory it belongs to exist.
        '';
      };
    };
  };
}

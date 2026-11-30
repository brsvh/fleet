{
  config,
  home,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    hiPrio
    mkDefault
    removePrefix
    ;

  inherit (pkgs)
    bubblewrap
    man-db
    writeShellScriptBin
    ;

  manpath = "${config.xdg.configHome}/man/manpath";

  bwrap =
    name:
    writeShellScriptBin name ''
      exec ${bubblewrap}/bin/bwrap \
        --dev-bind / / \
        --overlay-src "$HOME" \
        --tmp-overlay "$HOME" \
        --ro-bind "${manpath}" "$HOME/.manpath" \
        "${man-db}/bin/${name}" "$@"
    '';
in
{
  imports = [
    home.profiles.xdg
  ];

  home = {
    file = {
      ".manpath" = {
        target = removePrefix "${config.home.homeDirectory}/" manpath;
      };
    };

    packages = [
      (hiPrio (bwrap "apropos"))
      (hiPrio (bwrap "man"))
      (hiPrio (bwrap "manpath"))
      (hiPrio (bwrap "whatis"))
    ];
  };

  programs = {
    man = {
      enable = mkDefault true;
    };
  };
}

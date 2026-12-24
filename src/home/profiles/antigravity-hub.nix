{
  config,
  home,
  lib,
  ...
}:
let
  inherit (lib)
    mkDefault
    mkIf
    ;
in
{
  imports = [
    home.modules.antigravity-hub
    home.profiles.git
    home.profiles.xdg
  ];

  programs = {
    antigravity-hub = {
      desktopHostDir = mkIf config.home.preferXdgDirectories (
        mkDefault "${config.xdg.stateHome}/antigravity/desktop-host"
      );

      enable = mkDefault true;

      geminiDir = mkIf config.home.preferXdgDirectories (
        mkDefault "${config.xdg.dataHome}/antigravity"
      );
    };

    git = {
      ignores = [
        "/.antigravity"
      ];
    };
  };
}

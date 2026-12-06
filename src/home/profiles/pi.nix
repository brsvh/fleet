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
    home.profiles.git
    home.profiles.xdg
  ];

  home = {
    sessionVariables =
      mkIf config.home.preferXdgDirectories
        {
          PI_CODING_AGENT_SESSION_DIR = mkDefault "${config.xdg.stateHome}/pi/sessions";
        };
  };

  programs = {
    git = {
      ignores = [
        "/.pi"
      ];
    };

    pi-coding-agent = {
      configDir = mkIf config.home.preferXdgDirectories (
        mkDefault "${config.xdg.configHome}/pi"
      );

      enable = mkDefault true;
      mutableSettings = mkDefault true;
    };
  };
}

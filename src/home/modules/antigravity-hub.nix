{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    mkEnableOption
    mkIf
    mkPackageOption
    ;

  cfg = config.programs.antigravity-hub;
in
{
  options = {
    programs = {
      antigravity-hub = {
        enable = mkEnableOption "Antigravity Hub";

        package =
          mkPackageOption pkgs "antigravity-hub"
            { };
      };
    };
  };

  config = mkIf cfg.enable {
    home = {
      packages = [
        cfg.package
      ];
    };
  };
}

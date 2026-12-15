{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    mkDefault
    mkIf
    mkOption
    optionalString
    types
    ;

  cfg = config.programs.onlyoffice;

  basePackage =
    pkgs.onlyoffice-desktopeditors.override
      {
        inherit (cfg)
          extraFontPackages
          ;
      };

  hasCustomization =
    cfg.extraBwrapArgs != [ ]
    || cfg.extraFontPackages != [ ]
    || cfg.extraPreBwrapCmds != "";

  wrappedPackage =
    basePackage.overrideAttrs
      (prevAttrs: {
        extraBwrapArgs =
          (prevAttrs.extraBwrapArgs or [ ])
          ++ cfg.extraBwrapArgs;

        extraPreBwrapCmds =
          (prevAttrs.extraPreBwrapCmds or "")
          + optionalString (
            cfg.extraPreBwrapCmds != ""
          ) "\n${cfg.extraPreBwrapCmds}";
      });
in
{
  options = {
    programs = {
      onlyoffice = {
        extraBwrapArgs = mkOption {
          default = [ ];

          description = ''
            Extra arguments passed to ONLYOFFICE's bubblewrap FHS launcher.
          '';

          type = with types; listOf str;
        };

        extraFontPackages = mkOption {
          default = [ ];

          description = ''
            Extra font packages copied into ONLYOFFICE's FHS font directory.
          '';

          type = with types; listOf package;
        };

        extraPreBwrapCmds = mkOption {
          default = "";

          description = ''
            Shell commands run before invoking bubblewrap in ONLYOFFICE's FHS
            launcher.
          '';

          type = types.lines;
        };
      };
    };
  };

  config = mkIf (cfg.enable && hasCustomization) {
    programs = {
      onlyoffice = {
        package = mkDefault wrappedPackage;
      };
    };
  };
}

{
  config,
  lib,
  ...
}:
let
  inherit (lib)
    concatStringsSep
    elemAt
    filter
    genAttrs
    genList
    length
    mapAttrsToList
    mkDefault
    mkIf
    mkMerge
    mkOption
    optionalString
    splitString
    types
    ;

  inherit (lib.generators)
    toINI
    ;

  inherit (lib.gvariant)
    mkTuple
    ;

  inherit (config.services.xserver)
    xkb
    ;

  extraOptionRules = mapAttrsToList (
    name: _: "  custom:${name} = +custom(${name})"
  ) xkb.extraOptions;

  extraOptionSymbols = mapAttrsToList (
    _: symbols: symbols
  ) xkb.extraOptions;

  layouts = splitString "," xkb.layout;
  variants = splitString "," xkb.variant;

  sources = genList (
    index:
    let
      layout = elemAt layouts index;

      variant =
        if index < length variants then
          elemAt variants index
        else
          "";
    in
    mkTuple [
      "xkb"
      (
        layout
        + optionalString (variant != "") "+${variant}"
      )
    ]
  ) (length layouts);
in
{
  options = {
    services = {
      xserver = {
        xkb = {
          extraOptions = mkOption {
            default = { };

            description = ''
              Custom XKB option symbol definitions installed under /etc/xkb
              and exposed via custom:<name> rules.
            '';

            type = with types; attrsOf lines;
          };
        };
      };
    };
  };

  config = mkMerge [
    {
      console = {
        useXkbConfig = mkDefault true;
      };

      environment = {
        sessionVariables = {
          XKB_DEFAULT_LAYOUT = xkb.layout;
          XKB_DEFAULT_MODEL = xkb.model;
          XKB_DEFAULT_OPTIONS = xkb.options;
          XKB_DEFAULT_VARIANT = xkb.variant;
        };
      };
    }
    (mkIf (xkb.extraOptions != { }) {
      environment = {
        etc = {
          "xkb/rules/evdev" = {
            text = ''
              ! include %S/evdev

              ! option = symbols
              ${concatStringsSep "\n" extraOptionRules}
            '';
          };

          "xkb/symbols/custom" = {
            text = concatStringsSep "\n" extraOptionSymbols;
          };
        };
      };
    })
    (mkIf
      config.services.desktopManager.plasma6.enable
      {
        environment = {
          etc = {
            "xdg/kxkbrc" = {
              text = toINI { } {
                Layout = {
                  LayoutList = xkb.layout;
                  Model = xkb.model;
                  Options = xkb.options;
                  ResetOldOptions = true;
                  Use = true;
                  VariantList = xkb.variant;
                };
              };
            };
          };
        };
      }
    )
    (mkIf config.services.desktopManager.gnome.enable
      {
        programs = {
          dconf = {
            profiles = genAttrs [ "gnome" "user" ] (_: {
              databases = [
                {
                  settings = {
                    "org/gnome/desktop/input-sources" = {
                      inherit
                        sources
                        ;

                      xkb-options = filter (option: option != "") (
                        splitString "," xkb.options
                      );
                    };
                  };
                }
              ];
            });
          };
        };
      }
    )
  ];
}

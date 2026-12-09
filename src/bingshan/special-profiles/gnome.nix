{
  bingshan,
  config,
  home,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  inherit (inputs.home-manager.lib.hm.gvariant)
    mkArray
    mkDictionaryEntry
    mkTuple
    mkUint32
    mkVariant
    type
    ;

  inherit (lib)
    escapeShellArg
    getExe'
    head
    hm
    mapAttrsToList
    optionalAttrs
    toString
    ;

  dayWallpaper =
    config.sops.secrets."waywallen/garden-day.mp4".path;

  dictEntryType = type.dictionaryEntryOf [
    type.string
    type.variant
  ];

  fontSize = config.gtk.font.size;
  fonts = config.fonts.fontconfig.defaultFonts;
  kdeglobalsPath = "${config.xdg.configHome}/kdeglobals";
  kwriteconfig6 = getExe' pkgs.kdePackages.kconfig "kwriteconfig6";

  # Use the 10-field Qt 5 font format so both Qt 5 and Qt 6 resolve normal weight.
  mkQtFont =
    family: size:
    "${family},${toString size},-1,5,50,0,0,0,0,0";

  qtSessionVariables = {
    PLASMA_INTEGRATION_USE_PORTAL = "1";
    QT_WAYLAND_DECORATION = "adwaita";
  };

  mkEffect =
    effect:
    mkVariant (
      mkVariantDict (
        {
          inherit (effect) id type;
        }
        // optionalAttrs (effect ? params) {
          params = mkVariantDict effect.params;
        }
      )
    );

  mkPipelines =
    pipelines:
    mkArray
      (type.dictionaryEntryOf [
        type.string
        (type.arrayOf dictEntryType)
      ])
      (
        mapAttrsToList (
          id: pipeline:
          mkDictionaryEntry [
            id
            (mkVariantDict {
              effects = mkArray type.variant (
                map mkEffect pipeline.effects
              );
              inherit (pipeline) name;
            })
          ]
        ) pipelines
      );

  mkVariantDict =
    attrs:
    mkArray dictEntryType (
      mapAttrsToList (
        name: value:
        mkDictionaryEntry [
          name
          (mkVariant value)
        ]
      ) attrs
    );

  nightWallpaper =
    config.sops.secrets."waywallen/garden-night.mp4".path;
in
{
  imports = [
    bingshan.profiles.fonts
    bingshan.profiles.ghostty
    bingshan.profiles.gtk
    bingshan.profiles.waywallen
    home.profiles.gnome
    home.profiles.xdg
  ];

  dconf = {
    settings = {
      "org/gnome/desktop/interface" = {
        document-font-name = "${head fonts.serif} ${toString config.gtk.font.size}";
        font-name = "${head fonts.sansSerif} ${toString config.gtk.font.size}";
        monospace-font-name = "${head fonts.monospace} ${toString config.gtk.font.size}";
      };

      "org/gnome/desktop/session" = {
        idle-delay = mkUint32 0;
      };

      "org/gnome/settings-daemon/plugins/power" = {
        idle-dim = false;
        sleep-inactive-ac-type = "nothing";
      };

      "org/gnome/shell/extensions/blur-my-shell" = {
        pipelines = mkPipelines {
          pipeline_clear = {
            effects = [
              {
                id = "effect_clear_blur";
                params = {
                  brightness = 1.0;
                  unscaled_radius = 30;
                };
                type = "dual_kawase_blur";
              }
            ];
            name = "Clear";
          };

          pipeline_default = {
            effects = [
              {
                id = "effect_000000000000";
                params = {
                  brightness = 0.6;
                  unscaled_radius = 30;
                };
                type = "dual_kawase_blur";
              }
            ];
            name = "Default";
          };

          pipeline_default_light = {
            effects = [
              {
                id = "effect_default_light_blur";
                params = {
                  brightness = 1;
                  unscaled_radius = 30;
                };
                type = "dual_kawase_blur";
              }
              {
                id = "effect_default_light_color";
                params = {
                  blend_mode = 3;
                  color = mkTuple [
                    1.0
                    1.0
                    1.0
                    0.5
                  ];
                };
                type = "color";
              }
            ];
            name = "Default (Light mode)";
          };
        };
      };

      "org/gnome/shell/extensions/blur-my-shell/appfolder" =
        {
          blur-behind-folders = true;
          pipeline = "pipeline_clear";
          pipeline-auto-mode = false;
          style-dialogs = 0;
        };

      "org/gnome/shell/extensions/blur-my-shell/coverflow-alt-tab" =
        {
          pipeline-auto-mode = true;
        };

      "org/gnome/shell/extensions/blur-my-shell/dash-to-dock" =
        {
          override-background = false;
          pipeline = "pipeline_clear";
          pipeline-auto-mode = false;
          static-blur = false;
        };

      "org/gnome/shell/extensions/blur-my-shell/lockscreen" =
        {
          pipeline-auto-mode = true;
        };

      "org/gnome/shell/extensions/blur-my-shell/overview" =
        {
          blur = true;
          pipeline-auto-mode = true;
          style-components = 0;
        };

      "org/gnome/shell/extensions/blur-my-shell/panel" =
        {
          match-theme-in-overview = true;
          override-background-dynamically = true;
          pipeline-auto-mode = true;
          static-blur = false;
          style-panel = 0;
        };

      "org/gnome/shell/extensions/blur-my-shell/popup" =
        {
          notification-corner-radius = 16;
          override-background = false;
          pipeline = "pipeline_clear";
          pipeline-auto-mode = false;
          resize-popup-corner-radius = 24;
          screenshot-corner-radius = 32;
        };

      "org/gnome/shell/extensions/blur-my-shell/screenshot" =
        {
          pipeline-auto-mode = true;
        };

      "org/gnome/shell/extensions/waywallen" = {
        overview-blur = true;
        overview-wallpaper = true;
      };
    };
  };

  gtk = {
    cursorTheme = {
      name = "Vanilla-DMZ";
      package = pkgs.vanilla-dmz;
    };
  };

  home = {
    activation = {
      kdeglobals =
        hm.dag.entryAfter [ "writeBoundary" ]
          ''
            run ${kwriteconfig6} --file ${escapeShellArg kdeglobalsPath} --group General --key fixed ${escapeShellArg (mkQtFont (head fonts.monospace) fontSize)}
            run ${kwriteconfig6} --file ${escapeShellArg kdeglobalsPath} --group General --key font ${escapeShellArg (mkQtFont (head fonts.sansSerif) fontSize)}
            run ${kwriteconfig6} --file ${escapeShellArg kdeglobalsPath} --group General --key menuFont ${escapeShellArg (mkQtFont (head fonts.sansSerif) fontSize)}
            run ${kwriteconfig6} --file ${escapeShellArg kdeglobalsPath} --group General --key smallestReadableFont ${
              escapeShellArg (
                mkQtFont (head fonts.sansSerif) (fontSize - 2)
              )
            }
            run ${kwriteconfig6} --file ${escapeShellArg kdeglobalsPath} --group General --key toolBarFont ${escapeShellArg (mkQtFont (head fonts.sansSerif) fontSize)}
            run ${kwriteconfig6} --file ${escapeShellArg kdeglobalsPath} --group KDE --key SingleClick --type bool false
            run ${kwriteconfig6} --file ${escapeShellArg kdeglobalsPath} --group KDE --key widgetStyle breeze
          '';
    };

    packages =
      (with pkgs; [
        gnome-shell-theme-modus
        modus-kde
        qadwaitadecorations
        qadwaitadecorations-qt6
      ])
      ++ (with pkgs.kdePackages; [
        breeze-icons
      ]);

    sessionVariables = qtSessionVariables;
  };

  qt = {
    platformTheme = {
      name = "kde";

      package = with pkgs.kdePackages; [
        plasma-integration
        plasma-integration.qt5
      ];
    };

    style = {
      name = "breeze";

      package = with pkgs.kdePackages; [
        breeze
        breeze.qt5
      ];
    };
  };

  services = {
    gnome-theme-sync = {
      enable = true;

      gtk = {
        darkTheme = "Modus-Vivendi";
        lightTheme = "Modus-Operandi";
      };

      hooks = {
        darkCommand = ''
          exec ${config.services.waywallen.applyWallpaperScript} ${escapeShellArg nightWallpaper}
        '';

        lightCommand = ''
          exec ${config.services.waywallen.applyWallpaperScript} ${escapeShellArg dayWallpaper}
        '';
      };

      kde = {
        colorScheme = {
          darkFile = "${pkgs.modus-kde}/share/color-schemes/ModusVivendi.colors";
          lightFile = "${pkgs.modus-kde}/share/color-schemes/ModusOperandi.colors";
        };

        icons = {
          darkTheme = "breeze-dark";
          lightTheme = "breeze";
        };
      };

      preferLight = true;

      shell = {
        darkTheme = "Modus-Vivendi";
        lightTheme = "Modus-Operandi";
      };
    };
  };

  systemd = {
    user = {
      sessionVariables = qtSessionVariables;
    };
  };
}

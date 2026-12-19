{
  bingshan,
  config,
  home,
  lib,
  pkgs,
  ...
}:
let
  inherit (config.xdg)
    userDirs
    ;

  inherit (lib)
    concatStringsSep
    escapeShellArg
    getExe'
    head
    hm
    mkIf
    optionalAttrs
    ;

  balooExcludeFilters =
    pkgs.runCommand "baloo-exclude-filters" { }
      ''
        export XDG_CONFIG_HOME="$TMPDIR/config"
        mkdir -p "$XDG_CONFIG_HOME"

        ${getExe' pkgs.kdePackages.baloo "balooctl6"} config list excludeFilters |
          ${getExe' pkgs.gnused "sed"} -n 's/^    //p' > default-filters
        test -s default-filters
        printf '%s\n' build dist out >> default-filters
        sort -u default-filters | paste -sd, > "$out"
      '';

  dayWallpaper =
    config.sops.secrets."waywallen/garden-day.mp4".path;

  fontFamilies =
    config.fonts.fontconfig.defaultFonts;

  fontSize = config.gtk.font.size;

  # Derive from Konsole's built-in keytab so tmux receives the User0
  # prefix on Hyper+x while keeping all default key bindings intact.
  konsoleHyperKeytab =
    pkgs.runCommand "konsole-hyper.keytab" { }
      ''
        tar -xOf ${pkgs.kdePackages.konsole.src} \
          --wildcards '*/data/keyboard-layouts/default.keytab' |
          ${getExe' pkgs.gnused "sed"} \
            's/^keyboard "Default (XFree 4)"$/keyboard "Hyper"/' > "$out"

        grep -q '^keyboard "Hyper"$' "$out"

        cat <<'EOF' >> "$out"

        # Send the dedicated User0 prefix from the tmux profile.
        key X+Ctrl+Alt+Shift+Meta : "\E[9001~"
        EOF
      '';

  konsoleProfile = colorScheme: {
    inherit
      colorScheme
      ;

    extraConfig =
      optionalAttrs config.programs.tmux.enable
        {
          Keyboard = {
            KeyBindings = "Hyper";
          };
        };

    font = {
      name = monospace.family;
      size = monospace.pointSize;
    };
  };

  monospace = {
    family = head fontFamilies.monospace;
    pointSize = fontSize;
  };

  nightWallpaper =
    config.sops.secrets."waywallen/garden-night.mp4".path;

  sansSerif = {
    family = head fontFamilies.sansSerif;
    pointSize = fontSize;
  };

  waywallen = {
    plugin = "org.waywallen.kde";
  };
in
{
  imports = [
    bingshan.profiles.fonts
    bingshan.profiles.gtk
    bingshan.profiles.waywallen
    bingshan.profiles.xdg
    home.profiles.plasma
  ];

  home = {
    activation = {
      balooExcludeFilters =
        hm.dag.entryAfter [ "configure-plasma" ]
          ''
            # Merge with this Baloo version's defaults instead of replacing them.
            run ${getExe' pkgs.kdePackages.kconfig "kwriteconfig6"} \
              --file baloofilerc --group General --key "exclude filters" \
              "$(< ${balooExcludeFilters})"
          '';
    };

    packages =
      (with pkgs; [
        modus-kde
        subtitlecomposer
      ])
      ++ (with pkgs.kdePackages; [
        kdenlive
      ]);

    sessionVariables = {
      PULSE_COOKIE = "${config.xdg.configHome}/pulse/cookie";
    };
  };

  programs = {
    konsole = {
      defaultProfile = "ModusOperandi";
      enable = true;

      profiles = {
        ModusOperandi = konsoleProfile "ModusOperandi";
        ModusVivendi = konsoleProfile "ModusVivendi";
      };
    };

    plasma = {
      configFile = {
        baloofilerc = {
          "Basic Settings" = {
            "Indexing-Enabled" = true;
          };

          General = {
            # Explicit roots include XDG folders below .local/share.
            folders = concatStringsSep "," [
              config.home.homeDirectory
              userDirs.desktop
              userDirs.documents
              userDirs.download
              userDirs.music
              userDirs.pictures
              userDirs.publicShare
              userDirs.templates
              userDirs.videos
            ];
          };
        };

        kded6rc = {
          "Module-browserintegrationflatpakintegrator" = {
            autoload = false;
          };

          "Module-browserintegrationreminder" = {
            autoload = false;
          };
        };

        kdeglobals = {
          KDE = {
            AutomaticLookAndFeel = false;
            DefaultDarkLookAndFeel = "io.github.modus-desktop.vivendi";
            DefaultLightLookAndFeel = "io.github.modus-desktop.operandi";
          };
        };
      };

      fonts = {
        fixedWidth = monospace;
        general = sansSerif;
        menu = sansSerif;

        small = sansSerif // {
          pointSize = fontSize - 2;
        };

        toolbar = sansSerif;
        windowTitle = sansSerif;
      };

      kscreenlocker = {
        appearance = {
          wallpaperCustomPlugin = waywallen;
        };
      };

      panels = [
        {
          alignment = "center";
          floating = true;
          height = 46;
          hiding = "none";
          lengthMode = "fill";
          location = "top";
          opacity = "adaptive";

          widgets = [
            "org.kde.plasma.kickoff"
            "org.kde.plasma.appmenu"
            "org.kde.plasma.panelspacer"
            {
              iconTasks = {
                launchers = [ ];
              };
            }
            "org.kde.plasma.pager"
            "org.kde.plasma.marginsseparator"
            "org.kde.plasma.colorpicker"
            {
              systemTray = {
                items = {
                  extra = [
                    "org.kde.plasma.cameraindicator"
                    "org.kde.plasma.clipboard"
                    "org.kde.plasma.devicenotifier"
                    "org.kde.plasma.manage-inputmethod"
                    "org.kde.plasma.mediacontroller"
                    "org.kde.plasma.notifications"
                    "org.kde.kscreen"
                    "org.kde.plasma.battery"
                    "org.kde.plasma.bluetooth"
                    "org.kde.plasma.brightness"
                    "org.kde.plasma.keyboardindicator"
                    "org.kde.plasma.keyboardlayout"
                    "org.kde.plasma.networkmanagement"
                    "org.kde.plasma.volume"
                    "org.kde.plasma.weather"
                  ];
                };
              };
            }
            {
              config = {
                Appearance = {
                  fontWeight = 400;
                };
              };

              name = "org.kde.plasma.digitalclock";
            }
            "org.kde.plasma.showdesktop"
          ];
        }
      ];

      workspace = {
        colorScheme = null;
        lookAndFeel = "io.github.modus-desktop.operandi";
        theme = null;
        wallpaperCustomPlugin = waywallen;
      };
    };
  };

  services = {
    plasma-theme-sync = {
      after = [
        "sops-nix.service"
      ];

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

      icons = {
        darkTheme = "breeze-dark";
        lightTheme = "breeze";
      };

      konsole = {
        darkProfile = "ModusVivendi";
        lightProfile = "ModusOperandi";
      };
    };
  };

  xdg = {
    dataFile = mkIf config.programs.tmux.enable {
      "konsole/Hyper.keytab" = {
        source = konsoleHyperKeytab;
      };
    };
  };
}

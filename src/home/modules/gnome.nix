{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    escapeShellArg
    getExe'
    mkEnableOption
    mkIf
    mkOption
    mkPackageOption
    types
    ;

  cfg = config.services.gnome-theme-sync;
  gsettings = getExe' pkgs.glib "gsettings";
  userThemes = cfg.shell.userThemePackage;
  userThemeSchemaDir = "${userThemes}/share/gnome-shell/extensions/${userThemes.extensionUuid}/schemas";

  syncScript = pkgs.writeShellScript "gnome-theme-sync" ''
    set -euo pipefail

    prefer_light=${
      if cfg.preferLight then "1" else "0"
    }
    gtk_light=${
      escapeShellArg (
        if cfg.gtk.lightTheme != null then
          cfg.gtk.lightTheme
        else
          ""
      )
    }
    gtk_dark=${
      escapeShellArg (
        if cfg.gtk.darkTheme != null then
          cfg.gtk.darkTheme
        else
          ""
      )
    }
    shell_light=${
      escapeShellArg (
        if cfg.shell.lightTheme != null then
          cfg.shell.lightTheme
        else
          ""
      )
    }
    shell_dark=${
      escapeShellArg (
        if cfg.shell.darkTheme != null then
          cfg.shell.darkTheme
        else
          ""
      )
    }

    set_gtk_theme() {
      local target="$1"
      [ -n "$target" ] || return 0

      local current
      current="$(${gsettings} get org.gnome.desktop.interface gtk-theme)"
      if [ "$current" != "'$target'" ]; then
        ${gsettings} set org.gnome.desktop.interface gtk-theme "$target"
      fi
    }

    set_shell_theme() {
      local target="$1"
      [ -n "$target" ] || return 0

      local current
      current="$(${gsettings} --schemadir ${escapeShellArg userThemeSchemaDir} get org.gnome.shell.extensions.user-theme name)"
      if [ "$current" != "'$target'" ]; then
        ${gsettings} --schemadir ${escapeShellArg userThemeSchemaDir} set org.gnome.shell.extensions.user-theme name "$target"
      fi
    }

    sync_scheme() {
      local raw="$1"
      local scheme="''${raw//\'/}"
      scheme="''${scheme# }"

      if [ "$scheme" = "prefer-dark" ]; then
        set_gtk_theme "$gtk_dark"
        set_shell_theme "$shell_dark"
      else
        if [ "$prefer_light" = "1" ] && [ "$scheme" != "prefer-light" ]; then
          ${gsettings} set org.gnome.desktop.interface color-scheme prefer-light
        fi

        set_gtk_theme "$gtk_light"
        set_shell_theme "$shell_light"
      fi
    }

    sync_scheme "$(${gsettings} get org.gnome.desktop.interface color-scheme)"

    ${gsettings} monitor org.gnome.desktop.interface color-scheme | while IFS= read -r line; do
      case "$line" in
        color-scheme:*)
          sync_scheme "''${line#color-scheme: }"
          ;;
      esac
    done
  '';
in
{
  options = {
    services = {
      gnome-theme-sync = {
        enable = mkEnableOption "GNOME light/dark theme synchronization";

        gtk = {
          darkTheme = mkOption {
            default = null;

            description = ''
              GTK theme name applied when org.gnome.desktop.interface
              color-scheme is prefer-dark.
            '';

            type = with types; nullOr str;
          };

          lightTheme = mkOption {
            default = null;

            description = ''
              GTK theme name applied when org.gnome.desktop.interface
              color-scheme is default or prefer-light.
            '';

            type = with types; nullOr str;
          };
        };

        preferLight = mkOption {
          default = false;

          description = ''
            Normalize color-scheme from default to prefer-light so
            GNOME Shell reports a light style variant to extensions.
          '';

          type = types.bool;
        };

        shell = {
          darkTheme = mkOption {
            default = null;

            description = ''
              GNOME Shell user-theme name applied when
              org.gnome.desktop.interface color-scheme is prefer-dark.
            '';

            type = with types; nullOr str;
          };

          lightTheme = mkOption {
            default = null;

            description = ''
              GNOME Shell user-theme name applied when
              org.gnome.desktop.interface color-scheme is default or
              prefer-light.
            '';

            type = with types; nullOr str;
          };

          userThemePackage = mkPackageOption pkgs [
            "gnomeExtensions"
            "user-themes"
          ] { };
        };
      };
    };
  };

  config = mkIf cfg.enable {
    systemd = {
      user = {
        services = {
          gnome-theme-sync = {
            Install = {
              WantedBy = [
                "graphical-session.target"
              ];
            };

            Service = {
              ExecStart = "${syncScript}";
              Restart = "on-failure";
              RestartSec = 1;
            };

            Unit = {
              After = [
                "graphical-session.target"
              ];

              Description = "Synchronize GNOME themes with color-scheme";

              PartOf = [
                "graphical-session.target"
              ];
            };
          };
        };
      };
    };
  };
}

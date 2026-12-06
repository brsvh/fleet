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
    toString
    types
    ;

  cfg = config.services.plasma-theme-sync;

  darkHook =
    if cfg.hooks.darkCommand != null then
      pkgs.writeShellScript "plasma-theme-sync-dark-hook" cfg.hooks.darkCommand
    else
      null;

  desktopSchemaDir = "${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}/glib-2.0/schemas";
  gdbus = getExe' pkgs.glib "gdbus";
  gsettings = getExe' pkgs.glib "gsettings";
  kreadconfig6 = getExe' pkgs.kdePackages.kconfig "kreadconfig6";

  lightHook =
    if cfg.hooks.lightCommand != null then
      pkgs.writeShellScript "plasma-theme-sync-light-hook" cfg.hooks.lightCommand
    else
      null;

  plasmaChangeicons = "${pkgs.kdePackages.plasma-workspace}/libexec/plasma-changeicons";
  seq = getExe' pkgs.coreutils "seq";
  sleep = getExe' pkgs.coreutils "sleep";

  syncScript = pkgs.writeShellScript "plasma-theme-sync" ''
    set -euo pipefail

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
    icon_light=${
      escapeShellArg (
        if cfg.icons.lightTheme != null then
          cfg.icons.lightTheme
        else
          ""
      )
    }
    icon_dark=${
      escapeShellArg (
        if cfg.icons.darkTheme != null then
          cfg.icons.darkTheme
        else
          ""
      )
    }
    light_hook=${
      escapeShellArg (
        if lightHook != null then
          toString lightHook
        else
          ""
      )
    }
    dark_hook=${
      escapeShellArg (
        if darkHook != null then toString darkHook else ""
      )
    }

    hook_pid=""
    last_hook_mode=""

    cleanup_hook() {
      if [ -n "$hook_pid" ] && kill -0 "$hook_pid" 2>/dev/null; then
        kill "$hook_pid" 2>/dev/null || true
        wait "$hook_pid" 2>/dev/null || true
      fi
      hook_pid=""
    }

    trap cleanup_hook EXIT INT TERM

    run_hook() {
      local mode="$1"
      local script="$2"
      [ -n "$script" ] || return 0
      if [ "$mode" = "$last_hook_mode" ]; then
        return 0
      fi
      last_hook_mode="$mode"

      cleanup_hook
      "$script" &
      hook_pid="$!"
    }

    set_gtk_theme() {
      local target="$1"
      [ -n "$target" ] || return 0

      local current
      current="$(${gsettings} --schemadir ${escapeShellArg desktopSchemaDir} get org.gnome.desktop.interface gtk-theme)"
      if [ "$current" != "'$target'" ]; then
        ${gsettings} --schemadir ${escapeShellArg desktopSchemaDir} set org.gnome.desktop.interface gtk-theme "$target"
      fi
    }

    set_icon_theme() {
      local target="$1"
      [ -n "$target" ] || return 0

      local current
      current="$(${kreadconfig6} --file kdeglobals --group Icons --key Theme)"
      if [ "$current" != "$target" ]; then
        ${plasmaChangeicons} "$target"
      fi
    }

    extract_scheme() {
      local raw="$1"
      if [[ "$raw" =~ \<([^>]*[^0-9>])?([0-9]+)\> ]]; then
        printf '%s\n' "''${BASH_REMATCH[2]}"
        return 0
      fi
      return 1
    }

    sync_scheme() {
      local scheme="$1"

      if [ "$scheme" = "1" ]; then
        set_icon_theme "$icon_dark"
        set_gtk_theme "$gtk_dark"
        run_hook dark "$dark_hook"
      else
        set_icon_theme "$icon_light"
        set_gtk_theme "$gtk_light"
        run_hook light "$light_hook"
      fi
    }

    initial=""
    for _ in $(${seq} 1 30); do
      if initial="$(${gdbus} call \
        --session \
        --dest org.freedesktop.portal.Desktop \
        --object-path /org/freedesktop/portal/desktop \
        --method org.freedesktop.portal.Settings.ReadOne \
        org.freedesktop.appearance \
        color-scheme 2>/dev/null)"; then
        break
      fi
      ${sleep} 0.5
    done

    if [ -n "$initial" ] && initial_scheme="$(extract_scheme "$initial")"; then
      sync_scheme "$initial_scheme"
    fi

    while IFS= read -r line; do
      case "$line" in
        *org.freedesktop.portal.Settings.SettingChanged*"'org.freedesktop.appearance'"*"'color-scheme'"*)
          if scheme="$(extract_scheme "$line")"; then
            sync_scheme "$scheme"
          fi
          ;;
      esac
    done < <(
      ${gdbus} monitor \
        --session \
        --dest org.freedesktop.portal.Desktop \
        --object-path /org/freedesktop/portal/desktop
    )

    exit 1
  '';
in
{
  options = {
    services = {
      plasma-theme-sync = {
        after = mkOption {
          default = [ ];

          description = ''
            Additional systemd user units to order before the Plasma
            theme synchronization service.
          '';

          type = with types; listOf str;
        };

        enable = mkEnableOption "Plasma light/dark theme synchronization";

        gtk = {
          darkTheme = mkOption {
            default = null;

            description = ''
              GTK theme name applied via org.gnome.desktop.interface
              when the desktop color-scheme is dark.
            '';

            type = with types; nullOr str;
          };

          lightTheme = mkOption {
            default = null;

            description = ''
              GTK theme name applied via org.gnome.desktop.interface
              when the desktop color-scheme is light or default.
            '';

            type = with types; nullOr str;
          };
        };

        hooks = {
          darkCommand = mkOption {
            default = null;

            description = ''
              Shell command executed asynchronously when the desktop
              color-scheme becomes dark.
            '';

            type = with types; nullOr lines;
          };

          lightCommand = mkOption {
            default = null;

            description = ''
              Shell command executed asynchronously when the desktop
              color-scheme becomes light or default.
            '';

            type = with types; nullOr lines;
          };
        };

        icons = {
          darkTheme = mkOption {
            default = null;

            description = ''
              KDE icon theme name applied when the desktop
              color-scheme is dark.
            '';

            type = with types; nullOr str;
          };

          lightTheme = mkOption {
            default = null;

            description = ''
              KDE icon theme name applied when the desktop
              color-scheme is light or default.
            '';

            type = with types; nullOr str;
          };
        };
      };
    };
  };

  config = mkIf cfg.enable {
    systemd = {
      user = {
        services = {
          plasma-theme-sync = {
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
              ]
              ++ cfg.after;

              Description = "Synchronize Plasma themes with color-scheme";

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

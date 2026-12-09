{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    escapeShellArg
    getExe
    getExe'
    mkEnableOption
    mkIf
    mkOption
    mkPackageOption
    optionalString
    toString
    types
    ;

  cfg = config.services.gnome-theme-sync;

  darkHook =
    if cfg.hooks.darkCommand != null then
      pkgs.writeShellScript "gnome-theme-sync-dark-hook" cfg.hooks.darkCommand
    else
      null;

  dbusSend = getExe' pkgs.dbus "dbus-send";
  gsettings = getExe' pkgs.glib "gsettings";

  hasKdeSync =
    cfg.kde.colorScheme.darkFile != null
    || cfg.kde.colorScheme.lightFile != null
    || cfg.kde.icons.darkTheme != null
    || cfg.kde.icons.lightTheme != null;

  kdeglobalsPath = "${config.xdg.configHome}/kdeglobals";

  kdeUpdateScript = pkgs.writeScript "gnome-theme-sync-kde" ''
    #!${getExe pkgs.python3}
    import os
    import sys
    import tempfile

    kdeglobals_path, colors_path, icon_theme = sys.argv[1:4]


    def parse_kconfig(path):
        order = []
        sections = {}
        current = None
        if not os.path.exists(path):
            return order, sections
        with open(path, "r", encoding="utf-8") as fh:
            for raw in fh:
                line = raw.rstrip("\r\n")
                stripped = line.strip()
                if not stripped or stripped.startswith("#"):
                    continue
                if stripped.startswith("[") and stripped.endswith("]"):
                    current = stripped
                    if current not in sections:
                        order.append(current)
                        sections[current] = []
                elif "=" in line and current is not None:
                    key, value = line.split("=", 1)
                    entries = sections[current]
                    for idx, (existing_key, _) in enumerate(entries):
                        if existing_key == key:
                            entries[idx] = (key, value)
                            break
                    else:
                        entries.append((key, value))
        return order, sections


    def set_value(order, sections, section, key, value):
        if section not in sections:
            order.append(section)
            sections[section] = []
        entries = sections[section]
        for idx, (existing_key, _) in enumerate(entries):
            if existing_key == key:
                entries[idx] = (key, value)
                return
        entries.append((key, value))


    def render_kconfig(order, sections):
        blocks = []
        for section in order:
            entries = sections[section]
            if not entries:
                continue
            lines = [section] + [f"{key}={value}" for key, value in entries]
            blocks.append("\n".join(lines))
        return "\n\n".join(blocks) + "\n" if blocks else ""


    order, sections = parse_kconfig(kdeglobals_path)
    before = render_kconfig(order, sections)
    old_colors = {
        sec: list(sections.get(sec, []))
        for sec in order
        if sec.startswith("[Color") or sec in ("[WM]", "[General]", "[KDE]")
    }
    old_icon = dict(sections.get("[Icons]", [])).get("Theme")

    if colors_path:
        c_order, c_sections = parse_kconfig(colors_path)
        for section in c_order:
            for key, value in c_sections[section]:
                set_value(order, sections, section, key, value)

    if icon_theme:
        set_value(order, sections, "[Icons]", "Theme", icon_theme)

    after = render_kconfig(order, sections)
    if after != before or not os.path.exists(kdeglobals_path):
        parent = os.path.dirname(kdeglobals_path)
        os.makedirs(parent, exist_ok=True)
        fd, tmp_path = tempfile.mkstemp(dir=parent, prefix=".kdeglobals.")
        try:
            with os.fdopen(fd, "w", encoding="utf-8") as fh:
                fh.write(after)
            os.replace(tmp_path, kdeglobals_path)
        except Exception:
            if os.path.exists(tmp_path):
                os.unlink(tmp_path)
            raise

    new_colors = {
        sec: list(sections.get(sec, []))
        for sec in order
        if sec.startswith("[Color") or sec in ("[WM]", "[General]", "[KDE]")
    }
    new_icon = dict(sections.get("[Icons]", [])).get("Theme")

    flags = []
    if colors_path and (new_colors != old_colors or not before):
        flags.append("palette")
    if icon_theme and (new_icon != old_icon or not before):
        flags.append("icons")
    print(" ".join(flags))
  '';

  lightHook =
    if cfg.hooks.lightCommand != null then
      pkgs.writeShellScript "gnome-theme-sync-light-hook" cfg.hooks.lightCommand
    else
      null;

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
    kde_light_colors=${
      escapeShellArg (
        if cfg.kde.colorScheme.lightFile != null then
          toString cfg.kde.colorScheme.lightFile
        else
          ""
      )
    }
    kde_dark_colors=${
      escapeShellArg (
        if cfg.kde.colorScheme.darkFile != null then
          toString cfg.kde.colorScheme.darkFile
        else
          ""
      )
    }
    kde_light_icons=${
      escapeShellArg (
        if cfg.kde.icons.lightTheme != null then
          cfg.kde.icons.lightTheme
        else
          ""
      )
    }
    kde_dark_icons=${
      escapeShellArg (
        if cfg.kde.icons.darkTheme != null then
          cfg.kde.icons.darkTheme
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
      current="$(${gsettings} get org.gnome.desktop.interface gtk-theme)"
      if [ "$current" != "'$target'" ]; then
        ${gsettings} set org.gnome.desktop.interface gtk-theme "$target"
      fi
    }

    set_kde_theme() {
      local colors_file="$1"
      local icon_theme="$2"
      ${optionalString hasKdeSync ''
        if [ -z "$colors_file" ] && [ -z "$icon_theme" ]; then
          return 0
        fi

        local changed
        changed="$(${kdeUpdateScript} ${escapeShellArg kdeglobalsPath} "$colors_file" "$icon_theme")"
        case " $changed " in
          *" palette "*)
            ${dbusSend} \
              --session \
              --type=signal \
              /KGlobalSettings \
              org.kde.KGlobalSettings.notifyChange \
              int32:0 \
              int32:0 >/dev/null 2>&1 || true
            ;;
        esac
        case " $changed " in
          *" icons "*)
            ${dbusSend} \
              --session \
              --type=signal \
              /KGlobalSettings \
              org.kde.KGlobalSettings.notifyChange \
              int32:4 \
              int32:0 >/dev/null 2>&1 || true
            ;;
        esac
      ''}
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
        set_kde_theme "$kde_dark_colors" "$kde_dark_icons"
        set_shell_theme "$shell_dark"
        run_hook dark "$dark_hook"
      else
        if [ "$prefer_light" = "1" ] && [ "$scheme" != "prefer-light" ]; then
          ${gsettings} set org.gnome.desktop.interface color-scheme prefer-light
        fi

        set_gtk_theme "$gtk_light"
        set_kde_theme "$kde_light_colors" "$kde_light_icons"
        set_shell_theme "$shell_light"
        run_hook light "$light_hook"
      fi
    }

    sync_scheme "$(${gsettings} get org.gnome.desktop.interface color-scheme)"

    while IFS= read -r line; do
      case "$line" in
        color-scheme:*)
          sync_scheme "''${line#color-scheme: }"
          ;;
      esac
    done < <(${gsettings} monitor org.gnome.desktop.interface color-scheme)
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

        hooks = {
          darkCommand = mkOption {
            default = null;

            description = ''
              Shell command executed asynchronously when
              org.gnome.desktop.interface color-scheme becomes
              prefer-dark.
            '';

            type = with types; nullOr lines;
          };

          lightCommand = mkOption {
            default = null;

            description = ''
              Shell command executed asynchronously when
              org.gnome.desktop.interface color-scheme is default or
              prefer-light.
            '';

            type = with types; nullOr lines;
          };
        };

        kde = {
          colorScheme = {
            darkFile = mkOption {
              default = null;

              description = ''
                KDE color scheme file merged into kdeglobals when
                org.gnome.desktop.interface color-scheme is
                prefer-dark.
              '';

              type = with types; nullOr path;
            };

            lightFile = mkOption {
              default = null;

              description = ''
                KDE color scheme file merged into kdeglobals when
                org.gnome.desktop.interface color-scheme is default or
                prefer-light.
              '';

              type = with types; nullOr path;
            };
          };

          icons = {
            darkTheme = mkOption {
              default = null;

              description = ''
                KDE icon theme name written to kdeglobals when
                org.gnome.desktop.interface color-scheme is
                prefer-dark.
              '';

              type = with types; nullOr str;
            };

            lightTheme = mkOption {
              default = null;

              description = ''
                KDE icon theme name written to kdeglobals when
                org.gnome.desktop.interface color-scheme is default or
                prefer-light.
              '';

              type = with types; nullOr str;
            };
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

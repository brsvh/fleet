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
    replaceStrings
    types
    ;

  cfg = config.services.waywallen;

  sqlEscape = replaceStrings [ "'" ] [ "''" ];

  applyWallpaper =
    let
      dbPath = "${config.xdg.dataHome}/waywallen/waywallen-v2.db";
      waywallenSwitch = getExe' cfg.package "waywallen-switch";
      sqlite = getExe pkgs.sqlite;
      busctl = getExe' pkgs.systemd "busctl";
      dirname = getExe' pkgs.coreutils "dirname";
      grep = getExe pkgs.gnugrep;
      seq = getExe' pkgs.coreutils "seq";
      sleep = getExe' pkgs.coreutils "sleep";
    in
    pkgs.writeShellScript "waywallen-apply-wallpaper" ''
      set -euo pipefail

      if [ "$#" -ne 1 ]; then
        echo "usage: waywallen-apply-wallpaper <file>" >&2
        exit 2
      fi

      wallpaper="$1"
      library_dir="$(${dirname} "$wallpaper")"
      library_dir_sql="''${library_dir//\'/\'\'}"
      db=${escapeShellArg dbPath}

      for _ in $(${seq} 1 60); do
        if [ -r "$wallpaper" ] && ${waywallenSwitch} status >/dev/null 2>&1; then
          break
        fi
        ${sleep} 0.5
      done

      if [ ! -r "$wallpaper" ]; then
        echo "waywallen-wallpaper: file not readable: $wallpaper" >&2
        exit 1
      fi

      for _ in $(${seq} 1 30); do
        if [ -f "$db" ] && [ "$(${sqlite} -cmd '.timeout 5000' "$db" \
          "SELECT COUNT(*) FROM source_plugin WHERE name = '${sqlEscape cfg.wallpaper.plugin}';" \
          2>/dev/null || echo 0)" -gt 0 ]; then
          break
        fi
        ${sleep} 0.5
      done

      inserted="$(${sqlite} -cmd '.timeout 5000' "$db" "
        INSERT OR IGNORE INTO library (plugin_id, path, metadata, name, settings)
        SELECT id, '$library_dir_sql', '{}', '${sqlEscape cfg.wallpaper.libraryName}', '{}'
        FROM source_plugin
        WHERE name = '${sqlEscape cfg.wallpaper.plugin}';
        SELECT changes();
      ")"

      if [ "$inserted" -gt 0 ] || ! ${waywallenSwitch} --json wallpaper list | ${grep} -Fq "$wallpaper"; then
        ${busctl} --user call \
          org.waywallen.waywallen.Daemon \
          /org/waywallen/waywallen/Daemon \
          org.waywallen.waywallen.Daemon1 \
          Rescan >/dev/null
      fi

      for _ in $(${seq} 1 60); do
        if ${waywallenSwitch} wallpaper apply --file "$wallpaper" >/dev/null 2>&1; then
          exit 0
        fi
        ${sleep} 1
      done

      exec ${waywallenSwitch} wallpaper apply --file "$wallpaper"
    '';
in
{
  options = {
    services = {
      waywallen = {
        applyWallpaperScript = mkOption {
          default = applyWallpaper;

          description = ''
            Helper script that ensures a wallpaper's parent directory is
            registered and scanned in Waywallen, then applies the file.
          '';

          readOnly = true;
          type = types.path;
        };

        enable = mkEnableOption "Waywallen wallpaper manager";

        package = mkPackageOption pkgs "waywallen" { };

        wallpaper = {
          after = mkOption {
            default = [ ];

            description = ''
              Additional systemd user units to order before Waywallen
              and the declarative wallpaper applier.
            '';

            type = with types; listOf str;
          };

          libraryName = mkOption {
            default = "Wallpapers";

            description = ''
              Display name used when registering the wallpaper's parent
              directory in Waywallen's library database.
            '';

            type = types.str;
          };

          path = mkOption {
            default = null;

            description = ''
              Absolute path to a wallpaper file to index and apply
              automatically when Waywallen starts.
            '';

            type = with types; nullOr str;
          };

          plugin = mkOption {
            default = "video";

            description = ''
              Waywallen source plugin name used to scan the wallpaper's
              parent directory.
            '';

            type = types.enum [
              "gltf"
              "image"
              "video"
            ];
          };
        };
      };
    };
  };

  config = mkIf cfg.enable {
    home = {
      packages = [
        cfg.package
      ];
    };

    systemd = {
      user = {
        services = {
          waywallen = {
            Install = {
              WantedBy = [
                "graphical-session.target"
              ];
            };

            Service = {
              ExecStart = "${getExe cfg.package} --no-ui";
              Restart = "on-failure";
            };

            Unit = {
              After = [
                "graphical-session.target"
              ]
              ++ cfg.wallpaper.after;

              Description = "Waywallen wallpaper manager";

              PartOf = [
                "graphical-session.target"
              ];
            };
          };

          waywallen-wallpaper =
            mkIf (cfg.wallpaper.path != null)
              {
                Install = {
                  WantedBy = [
                    "waywallen.service"
                  ];
                };

                Service = {
                  ExecStart = "${applyWallpaper} ${escapeShellArg cfg.wallpaper.path}";
                  RemainAfterExit = true;
                  Type = "oneshot";
                };

                Unit = {
                  After = [
                    "waywallen.service"
                  ]
                  ++ cfg.wallpaper.after;

                  Description = "Apply declarative Waywallen wallpaper";

                  PartOf = [
                    "waywallen.service"
                  ];
                };
              };
        };
      };
    };
  };
}

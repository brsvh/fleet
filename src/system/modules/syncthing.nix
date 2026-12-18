{
  config,
  lib,
  ...
}:
let
  inherit (lib)
    attrNames
    concatLists
    elem
    filter
    foldl'
    hasPrefix
    mapAttrs
    mapAttrsToList
    mkDefault
    mkEnableOption
    mkIf
    mkOption
    removePrefix
    splitString
    types
    unique
    ;

  cfg = config.services.syncthing.sync;
  hostName = config.networking.hostName;
  peerNames = attrNames cfg.peers;

  folderSubmodule = types.submodule {
    options = {
      extraIgnorePatterns = mkOption {
        default = [ ];

        description = ''
          Additional Syncthing ignore patterns appended after the
          shared ignore patterns for this folder.
        '';

        type = with types; listOf str;
      };

      path = mkOption {
        description = ''
          Absolute path of the directory to synchronize.
        '';

        type = types.str;
      };

      peers = mkOption {
        default = null;

        description = ''
          Optional list of peer names allowed to share this folder.
          When null, the folder is shared with all peers configured on
          this host.
        '';

        type = with types; nullOr (listOf str);
      };
    };
  };

  peerSubmodule = types.submodule {
    options = {
      addresses = mkOption {
        default = [ ];

        description = ''
          Explicit Syncthing transport addresses for this peer. When
          empty, a TCP address is derived from peerDomain and peerPort.
        '';

        type = with types; listOf str;
      };

      id = mkOption {
        description = ''
          Syncthing device ID of this peer.
        '';

        type = types.str;
      };
    };
  };

  hmUser =
    if cfg.importHomeManagerFolders then
      (config.home-manager.users or { }).${cfg.user}
        or null
    else
      null;

  hmSync =
    if hmUser != null then
      (hmUser.services.syncthing or { }).sync or { }
    else
      { };

  hmSyncEnabled = hmSync.enable or false;

  hmCommonIgnorePatterns =
    if hmSyncEnabled then
      hmSync.commonIgnorePatterns or [ ]
    else
      [ ];

  hmFolders =
    if hmSyncEnabled then
      hmSync.folders or { }
    else
      { };

  allFolders = hmFolders // cfg.folders;

  # Include the local device so overrideDevices does not attempt to delete it.
  devices = {
    ${hostName} = {
      id = cfg.self.id;
    };
  }
  // mapAttrs (
    name: peer:
    let
      peerHost =
        if cfg.peerDomain != null then
          "${name}.${cfg.peerDomain}"
        else
          name;
    in
    {
      inherit (peer)
        id
        ;

      addresses =
        if peer.addresses != [ ] then
          peer.addresses
        else
          [
            "tcp://${peerHost}:${toString cfg.peerPort}"
          ];
    }
  ) cfg.peers;

  folders = mapAttrs (
    id: spec:
    let
      folderDevices =
        if spec.peers == null then
          peerNames
        else
          filter (peer: elem peer spec.peers) peerNames;
    in
    {
      inherit (spec)
        path
        ;

      devices = folderDevices;
      fsWatcherDelayS = cfg.fsWatcherDelayS;
      fsWatcherEnabled = cfg.fsWatcherEnabled;

      ignorePatterns =
        cfg.commonIgnorePatterns
        ++ hmCommonIgnorePatterns
        ++ spec.extraIgnorePatterns;

      maxConflicts = cfg.maxConflicts;
      rescanIntervalS = cfg.rescanIntervalS;

      versioning = {
        fsPath = "${cfg.versionsDir}/${id}";

        params = {
          inherit (cfg.versioning)
            cleanInterval
            maxAge
            ;
        };

        type = cfg.versioning.type;
      };
    }
  ) allFolders;

  expandHomePrefixes =
    path:
    if hasPrefix "${cfg.homeDir}/" path then
      let
        parts = splitString "/" (
          removePrefix "${cfg.homeDir}/" path
        );
      in
      (foldl'
        (
          acc: part:
          let
            next = "${acc.current}/${part}";
          in
          {
            current = next;
            dirs = acc.dirs ++ [ next ];
          }
        )
        {
          current = cfg.homeDir;
          dirs = [ ];
        }
        parts
      ).dirs
    else
      [
        path
      ];

  folderDirectories = unique (
    concatLists (
      mapAttrsToList (
        _: spec: expandHomePrefixes spec.path
      ) allFolders
    )
  );
in
{
  options = {
    services = {
      syncthing = {
        sync = {
          commonIgnorePatterns = mkOption {
            default = [ ];

            description = ''
              Ignore patterns applied to every managed Syncthing
              folder before folder-specific ignore patterns.
            '';

            type = with types; listOf str;
          };

          configDir = mkOption {
            default = "${cfg.homeDir}/.config/syncthing";

            description = ''
              Directory storing Syncthing configuration and key files.
            '';

            type = types.str;
          };

          enable = mkEnableOption "declarative Syncthing sync topology";

          folders = mkOption {
            default = { };

            description = ''
              System-declared Syncthing folders merged over any folders
              injected from the user's Home Manager configuration.
            '';

            type = with types; attrsOf folderSubmodule;
          };

          fsWatcherDelayS = mkOption {
            default = 10;

            description = ''
              Delay in seconds before scanning after filesystem watcher
              events.
            '';

            type = types.ints.unsigned;
          };

          fsWatcherEnabled = mkOption {
            default = true;

            description = ''
              Whether to enable the Syncthing filesystem watcher for
              managed folders.
            '';

            type = types.bool;
          };

          group = mkOption {
            default = config.users.users.${cfg.user}.group;

            description = ''
              Primary group under which the Syncthing service runs.
            '';

            type = types.str;
          };

          homeDir = mkOption {
            default = config.users.users.${cfg.user}.home;

            description = ''
              Home directory of the Syncthing user, used to derive XDG
              directories and tmpfiles prefixes.
            '';

            type = types.str;
          };

          importHomeManagerFolders = mkOption {
            default = true;

            description = ''
              Whether to import folder declarations from the user's
              Home Manager services.syncthing.sync configuration.
            '';

            type = types.bool;
          };

          maxConflicts = mkOption {
            default = -1;

            description = ''
              Maximum number of conflict copies to retain per file
              (-1 keeps all conflicts).
            '';

            type = types.int;
          };

          peerDomain = mkOption {
            default = null;

            description = ''
              Optional DNS suffix appended to peer names when deriving
              default TCP transport addresses.
            '';

            type = with types; nullOr str;
          };

          peerPort = mkOption {
            default = 22000;

            description = ''
              TCP sync port used when deriving default peer addresses.
            '';

            type = types.port;
          };

          peers = mkOption {
            default = { };

            description = ''
              Remote Syncthing peers configured dynamically for this
              host.
            '';

            type = with types; attrsOf peerSubmodule;
          };

          rescanIntervalS = mkOption {
            default = 14400;

            description = ''
              Fallback full rescan interval in seconds for managed
              folders.
            '';

            type = types.ints.unsigned;
          };

          self = {
            id = mkOption {
              description = ''
                Syncthing device ID of the local host.
              '';

              type = types.str;
            };
          };

          stateDir = mkOption {
            default = "${cfg.homeDir}/.local/state/syncthing";

            description = ''
              Directory storing Syncthing database and state files.
            '';

            type = types.str;
          };

          user = mkOption {
            description = ''
              Local system user account under which Syncthing runs.
            '';

            type = types.str;
          };

          versioning = {
            cleanInterval = mkOption {
              default = "3600";

              description = ''
                Cleanup interval in seconds for staggered versioning.
              '';

              type = types.str;
            };

            maxAge = mkOption {
              default = "2592000";

              description = ''
                Maximum retention age in seconds for staggered
                versioning.
              '';

              type = types.str;
            };

            type = mkOption {
              default = "staggered";

              description = ''
                Syncthing file versioning strategy for managed folders.
              '';

              type = types.enum [
                "external"
                "simple"
                "staggered"
                "trashcan"
              ];
            };
          };

          versionsDir = mkOption {
            default = "${cfg.stateDir}/versions";

            description = ''
              External parent directory for managed folder file
              versions.
            '';

            type = types.str;
          };
        };
      };
    };
  };

  config = mkIf cfg.enable {
    services = {
      syncthing = {
        configDir = cfg.configDir;
        dataDir = cfg.stateDir;
        databaseDir = cfg.stateDir;
        enable = mkDefault true;
        group = cfg.group;

        settings = {
          inherit
            devices
            folders
            ;
        };

        user = cfg.user;
      };
    };

    systemd = {
      tmpfiles = {
        rules = [
          "d ${cfg.stateDir} 0700 ${cfg.user} ${cfg.group} -"
          "d ${cfg.versionsDir} 0700 ${cfg.user} ${cfg.group} -"
        ]
        ++ map (
          dir: "d ${dir} 0755 ${cfg.user} ${cfg.group} -"
        ) folderDirectories;
      };
    };
  };
}

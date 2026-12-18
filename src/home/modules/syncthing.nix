{
  lib,
  ...
}:
let
  inherit (lib)
    mkEnableOption
    mkOption
    types
    ;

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
          the host.
        '';

        type = with types; nullOr (listOf str);
      };
    };
  };
in
{
  options = {
    services = {
      syncthing = {
        sync = {
          commonIgnorePatterns = mkOption {
            default = [ ];

            description = ''
              User-level ignore patterns applied to every declared
              Syncthing folder.
            '';

            type = with types; listOf str;
          };

          enable = mkEnableOption "host-managed Syncthing folder declarations";

          folders = mkOption {
            default = { };

            description = ''
              Declarative Syncthing folders injected into the host
              Syncthing service when running under NixOS.
            '';

            type = with types; attrsOf folderSubmodule;
          };
        };
      };
    };
  };
}

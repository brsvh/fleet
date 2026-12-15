{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    mapAttrs'
    mkDefault
    mkIf
    nameValuePair
    ;
in
{
  home-manager = {
    # Preserve older backups when applications rewrite managed files.
    backupCommand = mkDefault (
      pkgs.writeShellScript "home-manager-backup" ''
        exec ${pkgs.coreutils}/bin/mv \
          --backup=numbered \
          --no-target-directory \
          -- "$1" "$1.home-manager-backup"
      ''
    );

    useGlobalPkgs = mkDefault true;
    useUserPackages = mkDefault true;
  };

  systemd = {
    services = mkIf config.services.gvfs.enable (
      mapAttrs' (
        user: _:
        nameValuePair "home-manager-${user}" {
          environment = {
            # Keep boot-time activation from starting session-scoped GVFS.
            GIO_USE_VFS = "local";
          };
        }
      ) config.home-manager.users
    );
  };
}

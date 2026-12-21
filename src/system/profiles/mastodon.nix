{
  lib,
  ...
}:
let
  inherit (lib)
    mkDefault
    ;
in
{
  services = {
    mastodon = {
      automaticMigrations = mkDefault true;
      configureNginx = mkDefault false;

      database = {
        createLocally = mkDefault true;
      };

      enable = mkDefault true;
      enableUnixSocket = mkDefault true;

      mediaAutoRemove = {
        enable = mkDefault true;
        olderThanDays = mkDefault 14;
      };

      redis = {
        createLocally = mkDefault true;
        enableUnixSocket = mkDefault true;
      };

      smtp = {
        createLocally = mkDefault false;
      };
    };
  };
}

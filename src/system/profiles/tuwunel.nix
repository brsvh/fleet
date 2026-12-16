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
    matrix-tuwunel = {
      enable = mkDefault true;

      settings = {
        global = {
          address = mkDefault [
            "127.0.0.1"
            "::1"
          ];

          allow_encryption = mkDefault true;
          allow_registration = mkDefault false;

          port = mkDefault [
            6167
          ];

          registration = {
            displayname_suffix = mkDefault "";
          };
        };
      };
    };
  };
}

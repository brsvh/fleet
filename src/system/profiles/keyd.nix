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
    keyd = {
      enable = mkDefault true;

      keyboards = {
        default = {
          ids = mkDefault [
            "*"
          ];

          settings = {
            "hyper:C-A-S-M" = { };

            main = {
              # Emit QMK-style Hyper when held and ignore bare taps so GNOME Overview is not triggered.
              rightmeta = mkDefault "overload(hyper, noop)";
            };
          };
        };
      };
    };
  };
}

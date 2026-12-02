{
  lib,
  system,
  ...
}:
let
  inherit (lib)
    mkDefault
    ;
in
{
  imports = [
    system.modules.xkb
  ];

  services = {
    xserver = {
      xkb = {
        extraOptions = {
          rwin_hyper = mkDefault ''
            partial modifier_keys
            xkb_symbols "rwin_hyper" {
                key <RWIN> { [ Hyper_R ] };
                modifier_map None { <RWIN> };
                include "hyper(mod3)"
            };
          '';
        };

        layout = mkDefault "us";
        options = mkDefault "compose:menu,custom:rwin_hyper";
        variant = mkDefault "altgr-intl";
      };
    };
  };
}

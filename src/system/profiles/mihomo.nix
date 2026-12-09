{
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    mkDefault
    ;
in
{
  networking = {
    firewall = {
      interfaces = {
        tailscale0 = {
          allowedTCPPorts = [
            9090
          ];
        };
      };
    };
  };

  services = {
    mihomo = {
      enable = mkDefault true;
      processesInfo = mkDefault true;
      webui = pkgs.metacubexd;
    };
  };
}

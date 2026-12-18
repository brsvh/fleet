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
    system.modules.syncthing
  ];

  networking = {
    firewall = {
      interfaces = {
        tailscale0 = {
          allowedTCPPorts = [
            8384
            22000
          ];
        };
      };
    };
  };

  services = {
    syncthing = {
      enable = mkDefault true;
      guiAddress = mkDefault "0.0.0.0:8384";
      openDefaultPorts = mkDefault false;

      settings = {
        gui = {
          # Allow passwordless GUI access over tailscale0 without Host header rejections.
          insecureAdminAccess = mkDefault true;
          insecureSkipHostcheck = mkDefault true;
        };

        options = {
          globalAnnounceEnabled = mkDefault false;

          listenAddresses = mkDefault [
            "tcp://0.0.0.0:22000"
          ];

          localAnnounceEnabled = mkDefault false;
          natEnabled = mkDefault false;
          reconnectionIntervalS = mkDefault 300;
          relaysEnabled = mkDefault false;
          urAccepted = mkDefault (-1);
        };
      };

      sync = {
        commonIgnorePatterns = mkDefault [
          "(?d).#*"
          "(?d)#*#"
          "(?d)*~"
          "(?d).~lock.*#"
          "(?d)*.swp"
          "(?d)*.swo"
        ];

        peerDomain = mkDefault "tail.bingshan.org";
      };
    };
  };
}

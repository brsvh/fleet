{
  config,
  erythron,
  pkgs,
  system,
  ...
}:
{
  imports = [
    erythron.profiles.firewall
    erythron.profiles.sops
    system.profiles.syncthing
  ];

  services = {
    syncthing = {
      cert = "${pkgs.writeText "syncthing-erythron-cert.pem" ''
        -----BEGIN CERTIFICATE-----
        MIIBnzCCAVGgAwIBAgIIM5DVB/oqC0owBQYDK2VwMEoxEjAQBgNVBAoTCVN5bmN0
        aGluZzEgMB4GA1UECxMXQXV0b21hdGljYWxseSBHZW5lcmF0ZWQxEjAQBgNVBAMT
        CXN5bmN0aGluZzAeFw0yNjEyMTgwMDAwMDBaFw00NjEyMTMwMDAwMDBaMEoxEjAQ
        BgNVBAoTCVN5bmN0aGluZzEgMB4GA1UECxMXQXV0b21hdGljYWxseSBHZW5lcmF0
        ZWQxEjAQBgNVBAMTCXN5bmN0aGluZzAqMAUGAytlcAMhAPczPIlMfQZaZVayaGGX
        7mto+6Nx2SzZON6ea71DT2vEo1UwUzAOBgNVHQ8BAf8EBAMCBaAwHQYDVR0lBBYw
        FAYIKwYBBQUHAwEGCCsGAQUFBwMCMAwGA1UdEwEB/wQCMAAwFAYDVR0RBA0wC4IJ
        c3luY3RoaW5nMAUGAytlcANBABdHvOxGFz5t/6+uDd7NkSrZwBYfxEuf2Aw6AXZ7
        cmD0IpmrEv7lpvTs3sWxYvt9Uq4EwDSl6wC/RbX1v4X+7Ak=
        -----END CERTIFICATE-----
      ''}";

      key = config.sops.secrets.syncthing-key.path;

      sync = {
        enable = true;

        peers = {
          magnolia = {
            id = "AVFPRK4-RCCA5LC-DGCLC4E-EWYEGHU-I7VCFZV-WDNMBLQ-VP7KNDT-YG27SQU";
          };
        };

        self = {
          id = "L5AVNZ7-TELT3WP-MQHIXVP-SESD5C5-JYPL4UF-SK77W76-NYCMTAC-VBIKKQJ";
        };

        user = "bingshan";
      };
    };
  };

  sops = {
    secrets = {
      syncthing-key = {
        key = "syncthing/key";

        restartUnits = [
          "syncthing.service"
        ];
      };
    };
  };
}

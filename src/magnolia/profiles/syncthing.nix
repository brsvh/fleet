{
  config,
  magnolia,
  pkgs,
  system,
  ...
}:
{
  imports = [
    magnolia.profiles.firewall
    magnolia.profiles.sops
    system.profiles.syncthing
  ];

  services = {
    syncthing = {
      cert = "${pkgs.writeText "syncthing-magnolia-cert.pem" ''
        -----BEGIN CERTIFICATE-----
        MIIBnzCCAVGgAwIBAgIIC7+m2nvYuj4wBQYDK2VwMEoxEjAQBgNVBAoTCVN5bmN0
        aGluZzEgMB4GA1UECxMXQXV0b21hdGljYWxseSBHZW5lcmF0ZWQxEjAQBgNVBAMT
        CXN5bmN0aGluZzAeFw0yNjEyMTgwMDAwMDBaFw00NjEyMTMwMDAwMDBaMEoxEjAQ
        BgNVBAoTCVN5bmN0aGluZzEgMB4GA1UECxMXQXV0b21hdGljYWxseSBHZW5lcmF0
        ZWQxEjAQBgNVBAMTCXN5bmN0aGluZzAqMAUGAytlcAMhAMuTRToZmzLTHtqp0+t9
        d9O1G9WBFm4XJRQGcl1c1IIxo1UwUzAOBgNVHQ8BAf8EBAMCBaAwHQYDVR0lBBYw
        FAYIKwYBBQUHAwEGCCsGAQUFBwMCMAwGA1UdEwEB/wQCMAAwFAYDVR0RBA0wC4IJ
        c3luY3RoaW5nMAUGAytlcANBAHHR48SpMYjp/xh0zZb5GnJp3rI7JaFmkL7Oq5rW
        NQuBQiIAke6eGnBByt9HlMyj9W9zsCQk9WB2Uc8HUNpUTgc=
        -----END CERTIFICATE-----
      ''}";

      key = config.sops.secrets.syncthing-key.path;

      sync = {
        enable = true;

        peers = {
          azaleoid = {
            id = "GKC22MB-DFUYI7B-QZLCC7A-B4YXY5Z-SLECWO2-2RW6GDE-BS3ESIQ-5FI4EAR";
          };

          erythron = {
            id = "L5AVNZ7-TELT3WP-MQHIXVP-SESD5C5-JYPL4UF-SK77W76-NYCMTAC-VBIKKQJ";
          };
        };

        self = {
          id = "AVFPRK4-RCCA5LC-DGCLC4E-EWYEGHU-I7VCFZV-WDNMBLQ-VP7KNDT-YG27SQU";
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

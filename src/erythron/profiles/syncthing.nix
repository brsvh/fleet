{
  bingshan,
  config,
  erythron,
  pkgs,
  system,
  ...
}:
{
  imports = [
    bingshan.syncthing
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

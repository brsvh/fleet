{
  azaleoid,
  bingshan,
  config,
  pkgs,
  system,
  ...
}:
{
  imports = [
    azaleoid.profiles.firewall
    azaleoid.profiles.sops
    bingshan.syncthing
    system.profiles.syncthing
  ];

  services = {
    syncthing = {
      cert = "${pkgs.writeText "syncthing-azaleoid-cert.pem" ''
        -----BEGIN CERTIFICATE-----
        MIIBnzCCAVGgAwIBAgIILEa7DRqFJUcwBQYDK2VwMEoxEjAQBgNVBAoTCVN5bmN0
        aGluZzEgMB4GA1UECxMXQXV0b21hdGljYWxseSBHZW5lcmF0ZWQxEjAQBgNVBAMT
        CXN5bmN0aGluZzAeFw0yNjEyMTgwMDAwMDBaFw00NjEyMTMwMDAwMDBaMEoxEjAQ
        BgNVBAoTCVN5bmN0aGluZzEgMB4GA1UECxMXQXV0b21hdGljYWxseSBHZW5lcmF0
        ZWQxEjAQBgNVBAMTCXN5bmN0aGluZzAqMAUGAytlcAMhAAzTqWGKNp/7154c2JjS
        rpbthqpTsilv8ebdJOIqSr9fo1UwUzAOBgNVHQ8BAf8EBAMCBaAwHQYDVR0lBBYw
        FAYIKwYBBQUHAwEGCCsGAQUFBwMCMAwGA1UdEwEB/wQCMAAwFAYDVR0RBA0wC4IJ
        c3luY3RoaW5nMAUGAytlcANBAAgkYAIFLBeWXRAd1yq2X6ylJdjEmasKa1b10JPV
        xdFefTe3eKyEfm5vylCV3pDNFsPxOWnE9GgreLXuB1OZzwM=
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

{
  config,
  magnolia,
  system,
  ...
}:
{
  imports = [
    magnolia.profiles.firewall
    magnolia.profiles.sops
    system.profiles.mihomo
  ];

  networking = {
    firewall = {
      allowedTCPPorts = [
        7890
      ];

      allowedUDPPorts = [
        7890
      ];

      checkReversePath = "loose";
    };
  };

  services = {
    mihomo = {
      configFile =
        config.sops.secrets."tagss.yaml".path;
      tunMode = true;
    };
  };

  sops = {
    secrets = {
      "tagss.yaml" = {
        restartUnits = [
          "mihomo.service"
        ];
      };
    };
  };
}

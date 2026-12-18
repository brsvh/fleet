{
  config,
  home,
  ...
}:
{
  imports = [
    home.profiles.syncthing
  ];

  services = {
    syncthing = {
      sync = {
        folders = {
          org = {
            extraIgnorePatterns = [
              "/calendar.org"
              "/.id-locations"
            ];

            path = "${config.home.homeDirectory}/doc/org";
          };
        };
      };
    };
  };
}

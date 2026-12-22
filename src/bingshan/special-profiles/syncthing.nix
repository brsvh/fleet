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
          books = {
            path = "${config.home.homeDirectory}/doc/books";
          };

          org = {
            extraIgnorePatterns = [
              "/calendar.org"
              "/.id-locations"
            ];

            path = "${config.home.homeDirectory}/doc/org";
          };

          papers = {
            path = "${config.home.homeDirectory}/doc/papers";
          };
        };
      };
    };
  };
}

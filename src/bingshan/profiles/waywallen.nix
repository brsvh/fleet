{
  bingshan,
  home,
  ...
}:
{
  imports = [
    bingshan.profiles.sops
    home.profiles.waywallen
    home.profiles.xdg
  ];

  services = {
    waywallen = {
      wallpaper = {
        after = [
          "sops-nix.service"
        ];

        plugin = "video";
      };
    };
  };
}

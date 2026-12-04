{
  bingshan,
  config,
  home,
  ...
}:
let
  wallpaperPath = "${config.xdg.userDirs.videos}/Wallpapers/Knoata-Izumi.mp4";
in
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

        path = wallpaperPath;
        plugin = "video";
      };
    };
  };

  sops = {
    secrets = {
      "waywallen/Knoata-Izumi.mp4" = {
        format = "binary";
        path = wallpaperPath;
        sopsFile = "${bingshan.etc.waywallen.__path}/Knoata-Izumi.mp4.sops";
      };
    };
  };
}

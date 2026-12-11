{
  bingshan,
  config,
  home,
  ...
}:
let
  wallpapersDir = "${config.xdg.userDirs.videos}/Wallpapers";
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

        plugin = "video";
      };
    };
  };

  sops = {
    secrets = {
      "waywallen/garden-day.mp4" = {
        format = "binary";
        path = "${wallpapersDir}/garden-day.mp4";
        sopsFile = "${bingshan.etc.waywallen.__path}/garden-day.mp4.sops";
      };

      "waywallen/garden-night.mp4" = {
        format = "binary";
        path = "${wallpapersDir}/garden-night.mp4";
        sopsFile = "${bingshan.etc.waywallen.__path}/garden-night.mp4.sops";
      };
    };
  };
}

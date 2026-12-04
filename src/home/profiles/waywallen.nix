{
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    getExe
    ;
in
{
  home = {
    packages = with pkgs; [
      waywallen
    ];
  };

  systemd = {
    user = {
      services = {
        waywallen = {
          Install = {
            WantedBy = [
              "graphical-session.target"
            ];
          };

          Service = {
            ExecStart = "${getExe pkgs.waywallen} --no-ui";
            Restart = "on-failure";
          };

          Unit = {
            After = [
              "graphical-session.target"
            ];

            Description = "Waywallen wallpaper manager";

            PartOf = [
              "graphical-session.target"
            ];
          };
        };
      };
    };
  };
}

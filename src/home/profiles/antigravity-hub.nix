{
  home,
  lib,
  ...
}:
let
  inherit (lib)
    mkDefault
    ;
in
{
  imports = [
    home.modules.antigravity-hub
    home.profiles.git
  ];

  programs = {
    antigravity-hub = {
      enable = mkDefault true;
    };

    git = {
      ignores = [
        "/.antigravity"
      ];
    };
  };
}

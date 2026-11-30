{
  config,
  home,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    mkDefault
    mkForce
    ;
in
{
  imports = [
    home.profiles.xdg
  ];

  home.file.".mozilla/native-messaging-hosts".enable =
    mkForce false;

  programs.firefox = {
    enable = mkDefault true;

    package = pkgs.firefox.override {
      nativeMessagingHosts =
        config.programs.firefox.nativeMessagingHosts;
    };
  };
}

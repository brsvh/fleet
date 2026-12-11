{
  bingshan,
  config,
  home,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    head
    mkForce
    ;

  fonts = config.fonts.fontconfig.defaultFonts;
in
{
  imports = [
    bingshan.profiles.fonts
    home.profiles.gtk
  ];

  gtk = {
    colorScheme = null;

    font = {
      name = mkForce (head fonts.sansSerif);
      package = mkForce null;
    };

    theme = {
      name = "Modus-Operandi";
      package = pkgs.modus-gtk-theme;
    };
  };

  xdg = {
    configFile = {
      "gtk-4.0/gtk-dark.css" = {
        source = "${pkgs.modus-gtk-theme}/share/modus-gtk-theme/gtk-4.0/gtk-dark.css";
      };

      "gtk-4.0/gtk.css" = {
        source = "${pkgs.modus-gtk-theme}/share/modus-gtk-theme/gtk-4.0/gtk.css";
      };
    };
  };
}

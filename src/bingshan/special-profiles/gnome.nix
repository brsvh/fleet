{
  bingshan,
  config,
  home,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  inherit (inputs.home-manager.lib.hm.gvariant)
    mkUint32
    ;

  inherit (lib)
    escapeShellArg
    getExe'
    head
    toString
    ;

  fonts = config.fonts.fontconfig.defaultFonts;
  gsettings = getExe' pkgs.glib "gsettings";
  userThemes = pkgs.gnomeExtensions.user-themes;
  userThemeSchemaDir = "${userThemes}/share/gnome-shell/extensions/${userThemes.extensionUuid}/schemas";

  setShellTheme =
    theme:
    "${gsettings} --schemadir ${userThemeSchemaDir} set org.gnome.shell.extensions.user-theme name ${escapeShellArg theme}";
in
{
  imports = [
    bingshan.profiles.fonts
    bingshan.profiles.ghostty
    bingshan.profiles.gtk
    home.profiles.gnome
    home.profiles.xdg
  ];

  dconf = {
    settings = {
      "org/gnome/desktop/interface" = {
        document-font-name = "${head fonts.serif} ${toString config.gtk.font.size}";
        font-name = "${head fonts.sansSerif} ${toString config.gtk.font.size}";
        monospace-font-name = "${head fonts.monospace} ${toString config.gtk.font.size}";
      };

      "org/gnome/desktop/session" = {
        idle-delay = mkUint32 0;
      };

      "org/gnome/settings-daemon/plugins/power" = {
        idle-dim = false;
        sleep-inactive-ac-type = "nothing";
      };

      "org/gnome/shell/extensions/blur-my-shell/appfolder" =
        {
          blur-behind-folders = true;
          pipeline-auto-mode = true;
          style-dialogs = 4;
        };

      "org/gnome/shell/extensions/blur-my-shell/coverflow-alt-tab" =
        {
          pipeline-auto-mode = true;
        };

      "org/gnome/shell/extensions/blur-my-shell/lockscreen" =
        {
          pipeline-auto-mode = true;
        };

      "org/gnome/shell/extensions/blur-my-shell/overview" =
        {
          pipeline-auto-mode = true;
          style-components = 0;
        };

      "org/gnome/shell/extensions/blur-my-shell/panel" =
        {
          match-theme-in-overview = true;
          override-background-dynamically = true;
          pipeline-auto-mode = true;
          static-blur = false;
          style-panel = 0;
        };

      "org/gnome/shell/extensions/blur-my-shell/popup" =
        {
          pipeline-auto-mode = true;
          preserve-shell-theme = true;
        };

      "org/gnome/shell/extensions/blur-my-shell/screenshot" =
        {
          pipeline-auto-mode = true;
        };

      "org/gnome/shell/extensions/nightthemeswitcher/commands" =
        {
          enabled = true;

          sunrise-commands = [
            # GNOME Shell 51 treats `default` as dark in Main.getStyleVariant();
            # use `prefer-light` so Blur my Shell selects its light styles.
            "${gsettings} set org.gnome.desktop.interface color-scheme prefer-light"
            (setShellTheme "Modus-Operandi")
          ];

          sunset-commands = [
            (setShellTheme "Modus-Vivendi")
          ];
        };

      "org/gnome/shell/extensions/nightthemeswitcher/time" =
        {
          # Disable GeoClue lookup and scheduled switching while keeping
          # manual Dark Style toggles synchronized.
          manual-schedule = true;
          sunrise = 0.0;
          sunset = 0.0;
        };
    };
  };

  home = {
    packages = with pkgs; [
      gnome-shell-theme-modus
    ];
  };
}

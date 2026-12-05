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
    head
    toString
    ;

  fonts = config.fonts.fontconfig.defaultFonts;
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

      "org/gnome/shell/extensions/waywallen" = {
        overview-blur = true;
        overview-wallpaper = true;
      };
    };
  };

  gtk = {
    cursorTheme = {
      name = "Vanilla-DMZ";
      package = pkgs.vanilla-dmz;
    };

    gtk4 = {
      theme = {
        name = "Modus-Operandi";
        package = pkgs.modus-gtk-theme;
      };
    };

    theme = {
      name = "Modus-Operandi";
      package = pkgs.modus-gtk-theme;
    };
  };

  home = {
    packages = with pkgs; [
      gnome-shell-theme-modus
    ];
  };

  services = {
    gnome-theme-sync = {
      enable = true;

      gtk = {
        darkTheme = "Modus-Vivendi";
        lightTheme = "Modus-Operandi";
      };

      preferLight = true;

      shell = {
        darkTheme = "Modus-Vivendi";
        lightTheme = "Modus-Operandi";
      };
    };
  };

  xdg = {
    configFile = {
      "gtk-4.0/gtk-dark.css" = {
        source = "${pkgs.modus-gtk-theme}/share/themes/Modus-Operandi/gtk-4.0/gtk-dark.css";
      };
    };
  };
}

{
  home,
  inputs,
  lib,
  osConfig ? null,
  pkgs,
  ...
}:
let
  inherit (inputs.home-manager.lib.hm.gvariant)
    mkTuple
    ;

  inherit (lib)
    elemAt
    filter
    genList
    length
    mkDefault
    mkIf
    optionalString
    splitString
    ;

  xkb = osConfig.services.xserver.xkb;
  layouts = splitString "," xkb.layout;
  variants = splitString "," xkb.variant;

  sources = genList (
    index:
    let
      layout = elemAt layouts index;

      variant =
        if index < length variants then
          elemAt variants index
        else
          "";
    in
    mkTuple [
      "xkb"
      (
        layout
        + optionalString (variant != "") "+${variant}"
      )
    ]
  ) (length layouts);
in
{
  imports = [
    home.profiles.gtk
    home.profiles.qt
    home.profiles.waywallen
  ];

  dconf = {
    settings = {
      "org/gnome/desktop/input-sources" =
        mkIf (osConfig != null)
          {
            inherit
              sources
              ;

            xkb-options = filter (option: option != "") (
              splitString "," xkb.options
            );
          };

      "org/gnome/mutter" = {
        dynamic-workspaces = true;
        edge-tiling = true;

        experimental-features = [
          "scale-monitor-framebuffer"
          "xwayland-native-scaling"
        ];
      };

      "org/gnome/shell/app-switcher" = {
        current-workspace-only = true;
      };
    };
  };

  gtk = {
    cursorTheme = {
      name = mkDefault "Adwaita";
      package = mkDefault pkgs.adwaita-icon-theme;
    };

    iconTheme = {
      name = mkDefault "Adwaita";
      package = mkDefault pkgs.adwaita-icon-theme;
    };
  };

  programs = {
    gnome-shell = {
      enable = mkDefault true;

      extensions = with pkgs.gnomeExtensions; [
        {
          id = "add-username-toppanel@brendaw.com";
          package = add-username-to-top-panel;
        }
        {
          id = "appindicatorsupport@rgcjonas.gmail.com";
          package = appindicator;
        }
        {
          id = "blur-my-shell@aunetx";
          package = blur-my-shell;
        }
        {
          id = "CoverflowAltTab@palatis.blogspot.com";
          package = coverflow-alt-tab;
        }
        {
          id = "kimpanel@kde.org";
          package = kimpanel;
        }
        {
          id = "nightthemeswitcher@romainvigier.fr";
          package = night-theme-switcher;
        }
        {
          id = "org.waywallen.gnome@waywallen.io";
          package = waywallen;
        }
        {
          id = "user-theme@gnome-shell-extensions.gcampax.github.com";
          package = user-themes;
        }
      ];
    };
  };

  qt = {
    platformTheme = {
      name = mkDefault "adwaita";
    };

    style = {
      name = mkDefault "adwaita";
    };
  };

  services = {
    gpg-agent = {
      pinentry = {
        package = pkgs.pinentry-gnome3;
        program = "pinentry-gnome3";
      };
    };
  };
}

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
    optional
    ;

  fonts = config.fonts.fontconfig.defaultFonts;

  monospace = head fonts.monospace;
in
{
  imports = [
    bingshan.profiles.fonts
    home.profiles.ghostty
  ];

  home = {
    packages = with pkgs; [
      lxgw-wenkai
      lxgwPackages.neo-zhisong
      lxgwPackages.zhenkai
    ];
  };

  programs = {
    ghostty = {
      settings = {
        cursor-style = "block";

        font-family = [
          monospace
          "LXGW Neo ZhiSong"
        ];

        font-family-bold = [
          monospace
          "LXGW Neo ZhiSong"
        ];

        font-family-bold-italic = [
          monospace
          "LXGW ZhenKai GB"
        ];

        font-family-italic = [
          monospace
          "LXGW WenKai"
        ];

        font-size = config.gtk.font.size;

        # Keep Chinese emphasis upright and native Latin italics intact.
        font-synthetic-style = "no-italic,no-bold-italic";

        # Send the dedicated User0 prefix from the tmux profile.
        keybind = optional config.programs.tmux.enable "ctrl+alt+shift+super+x=csi:9001~";

        shell-integration-features = "no-cursor,ssh-env,no-ssh-terminfo,sudo,title";
        theme = "light:Modus Operandi,dark:Modus Vivendi";
      };
    };
  };
}

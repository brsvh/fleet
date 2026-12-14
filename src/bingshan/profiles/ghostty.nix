{
  bingshan,
  config,
  home,
  lib,
  ...
}:
let
  inherit (lib)
    head
    optional
    ;

  fonts = config.fonts.fontconfig.defaultFonts;

  monospace = head fonts.monospace;

  monoRegularFallbacks = [
    "LXGW Neo ZhiSong"
    "LXGW Neo ZhiSong Plus"
    "寒蝉锦书明朝JP"
    "KoPubBatang"
    "MaruBuri"
    "GenYoMin2 JP"
    "LXGW WenKai Mono GB"
    "LXGW WenKai Mono"
    "Fusion Kai J"
    "LXGW WenKai Mono KR"
  ];

  monoItalicFamilies = [
    monospace
    "LXGW WenKai Mono GB"
    "LXGW WenKai Mono"
    "Klee"
    "Fusion Kai J"
    "LXGW WenKai Mono KR"
    "LXGW Neo ZhiSong"
    "LXGW Neo ZhiSong Plus"
    "GenYoMin2 JP"
    "MaruBuri"
  ];
in
{
  imports = [
    bingshan.profiles.fonts
    home.profiles.ghostty
  ];

  programs = {
    ghostty = {
      settings = {
        cursor-style = "block";

        font-family = [
          monospace
          "寒蝉锦书宋Text"
        ]
        ++ monoRegularFallbacks;

        font-family-bold = [
          monospace
          "寒蝉锦书宋"
        ]
        ++ monoRegularFallbacks;

        font-family-bold-italic = monoItalicFamilies;
        font-family-italic = monoItalicFamilies;

        font-size = config.gtk.font.size;

        # Keep CJK emphasis upright and native Latin italics intact.
        font-synthetic-style = "no-italic,no-bold-italic";

        # Send the dedicated User0 prefix from the tmux profile.
        keybind = optional config.programs.tmux.enable "ctrl+alt+shift+super+x=csi:9001~";

        shell-integration-features = "no-cursor,ssh-env,no-ssh-terminfo,sudo,title";
        theme = "light:Modus Operandi,dark:Modus Vivendi";
      };
    };
  };
}

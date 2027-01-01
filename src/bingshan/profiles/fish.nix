{
  config,
  home,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    escapeShellArg
    mkIf
    optionalString
    removePrefix
    ;

  inherit (pkgs)
    runCommand
    writeText
    ;

  # Subsets of the standard Modus Operandi and Modus Vivendi palettes.
  palettes = {
    dark = {
      bg-active = "#535353";
      bg-completion = "#2f447f";
      bg-dim = "#1e1e1e";
      bg-main = "#000000";
      bg-red-intense = "#9d1f1f";
      bg-region = "#5a5a5a";
      bg-yellow-intense = "#7a6100";
      blue = "#2fafff";
      blue-cooler = "#00bcff";
      blue-warmer = "#79a8ff";
      cyan = "#00d3d0";
      cyan-cooler = "#6ae4b9";
      cyan-warmer = "#4ae2f0";
      fg-alt = "#c6daff";
      fg-dim = "#989898";
      fg-main = "#ffffff";
      green = "#44bc44";
      green-cooler = "#00c06f";
      magenta = "#feacd0";
      magenta-cooler = "#b6a0ff";
      magenta-warmer = "#f78fe7";
      red = "#ff5f59";
      red-warmer = "#ff6b55";
      yellow = "#d0bc00";
      yellow-warmer = "#fec43f";
    };

    light = {
      bg-active = "#c4c4c4";
      bg-completion = "#c0deff";
      bg-dim = "#f2f2f2";
      bg-main = "#ffffff";
      bg-red-intense = "#ff8f88";
      bg-region = "#bdbdbd";
      bg-yellow-intense = "#f3d000";
      blue = "#0031a9";
      blue-cooler = "#0000b0";
      blue-warmer = "#3548cf";
      cyan = "#005e8b";
      cyan-cooler = "#005f5f";
      cyan-warmer = "#3f578f";
      fg-alt = "#193668";
      fg-dim = "#595959";
      fg-main = "#000000";
      green = "#006800";
      green-cooler = "#00663f";
      magenta = "#721045";
      magenta-cooler = "#531ab6";
      magenta-warmer = "#8f0075";
      red = "#a60000";
      red-warmer = "#972500";
      yellow = "#6f5500";
      yellow-warmer = "#884900";
    };
  };

  hex = removePrefix "#";

  mkFishVariant = section: palette: ''
    [${section}]
    # preferred_background: ${hex palette.bg-main}
    fish_color_autosuggestion ${hex palette.fg-dim}
    fish_color_builtin ${hex palette.magenta-warmer}
    fish_color_cancel ${hex palette.fg-main} --background=${hex palette.bg-red-intense}
    fish_color_command ${hex palette.blue}
    fish_color_comment ${hex palette.fg-dim} --italics
    fish_color_cwd ${hex palette.cyan}
    fish_color_cwd_root ${hex palette.red}
    fish_color_end ${hex palette.green-cooler}
    fish_color_error ${hex palette.red}
    fish_color_escape ${hex palette.magenta-warmer}
    fish_color_function ${hex palette.magenta}
    fish_color_history_current --bold
    fish_color_host ${hex palette.fg-main}
    fish_color_host_remote ${hex palette.yellow-warmer}
    fish_color_keyword ${hex palette.magenta-cooler} --bold
    fish_color_normal ${hex palette.fg-main}
    fish_color_operator ${hex palette.cyan-warmer}
    fish_color_option ${hex palette.cyan-cooler}
    fish_color_param ${hex palette.fg-alt}
    fish_color_quote ${hex palette.blue-warmer}
    fish_color_redirection ${hex palette.magenta} --bold
    fish_color_search_match ${hex palette.fg-main} --bold --background=${hex palette.bg-yellow-intense}
    fish_color_selection ${hex palette.fg-main} --background=${hex palette.bg-region}
    fish_color_status ${hex palette.red}
    fish_color_user ${hex palette.green}
    fish_color_valid_path --underline
    fish_pager_color_completion ${hex palette.fg-main}
    fish_pager_color_description ${hex palette.fg-dim} --italics
    fish_pager_color_prefix ${hex palette.blue} --bold --underline
    fish_pager_color_progress ${hex palette.fg-main} --background=${hex palette.bg-active} --bold
    fish_pager_color_selected_background --background=${hex palette.bg-completion}
    fish_pager_color_selected_completion ${hex palette.fg-main} --bold
    fish_pager_color_selected_description ${hex palette.fg-main} --italics
    fish_pager_color_selected_prefix ${hex palette.blue-cooler} --bold --underline
  '';

  fishTheme = writeText "modus.theme" ''
    # name: 'Modus'

    ${mkFishVariant "light" palettes.light}
    ${mkFishVariant "dark" palettes.dark}
    [unknown]
    fish_color_autosuggestion brblack
    fish_color_builtin brmagenta
    fish_color_cancel -r
    fish_color_command blue
    fish_color_comment brblack --italics
    fish_color_cwd cyan
    fish_color_cwd_root red
    fish_color_end green
    fish_color_error red
    fish_color_escape brmagenta
    fish_color_function magenta
    fish_color_history_current --bold
    fish_color_host --reset
    fish_color_host_remote bryellow
    fish_color_keyword magenta --bold
    fish_color_normal --reset
    fish_color_operator brcyan
    fish_color_option cyan
    fish_color_param --reset
    fish_color_quote brblue
    fish_color_redirection magenta --bold
    fish_color_search_match --bold --background=yellow
    fish_color_selection -r
    fish_color_status red
    fish_color_user green
    fish_color_valid_path --underline
    fish_pager_color_completion --reset
    fish_pager_color_description brblack --italics
    fish_pager_color_prefix blue --bold --underline
    fish_pager_color_progress --bold -r
    fish_pager_color_selected_background -r
    fish_pager_color_selected_completion --bold
    fish_pager_color_selected_description --italics
    fish_pager_color_selected_prefix --bold --underline
  '';

  starshipBaseConfig =
    config.home.file.${config.programs.starship.configPath}.source;

  starshipDarkPath = "${config.xdg.configHome}/starship-modus-vivendi.toml";
  starshipEnabled = config.programs.starship.enable;
  starshipLightPath = "${config.xdg.configHome}/starship-modus-operandi.toml";
  starshipUnknownPath =
    config.programs.starship.configPath;

  mkStarshipConfig =
    name: paletteName:
    runCommand "starship-${name}.toml" { } ''
      printf 'palette = "%s"\n' ${escapeShellArg paletteName} > "$out"
      cat ${starshipBaseConfig} >> "$out"
    '';

  # Override Starship's built-in ANSI names so every module follows Modus,
  # keeping foreground-only black/white styles legible on each background.
  mkStarshipPalette = isDark: palette: {
    black =
      if isDark then
        palette.fg-dim
      else
        palette.fg-main;
    blue = palette.blue;
    bright-black = palette.fg-dim;
    bright-blue = palette.blue-warmer;
    bright-cyan = palette.cyan-cooler;
    bright-green = palette.green-cooler;
    bright-purple = palette.magenta-cooler;
    bright-red = palette.red-warmer;
    bright-white = palette.fg-main;
    bright-yellow = palette.yellow-warmer;
    cyan = palette.cyan;
    green = palette.green;
    purple = palette.magenta;
    red = palette.red;
    white =
      if isDark then
        palette.fg-main
      else
        palette.fg-dim;
    yellow = palette.yellow;
  };
in
{
  imports = [
    home.profiles.fish
    home.profiles.starship
  ];

  programs = {
    fish = {
      completions = {
        modus-theme = ''
          complete -c modus-theme -f -n "not __fish_seen_subcommand_from auto light dark toggle" -a "auto" -d "Follow terminal color theme"
          complete -c modus-theme -f -n "not __fish_seen_subcommand_from auto light dark toggle" -a "light" -d "Use Modus Operandi"
          complete -c modus-theme -f -n "not __fish_seen_subcommand_from auto light dark toggle" -a "dark" -d "Use Modus Vivendi"
          complete -c modus-theme -f -n "not __fish_seen_subcommand_from auto light dark toggle" -a "toggle" -d "Toggle light and dark themes"
        '';
      };

      functions = {
        __modus_sync_starship = {
          body = ''
            set -l mode $fish_terminal_color_theme
            if set -q __modus_theme_override[1]
              set mode $__modus_theme_override
            end

            switch "$mode"
              case light
                set -gx STARSHIP_CONFIG ${escapeShellArg starshipLightPath}
              case dark
                set -gx STARSHIP_CONFIG ${escapeShellArg starshipDarkPath}
              case '*'
                set -gx STARSHIP_CONFIG ${escapeShellArg starshipUnknownPath}
            end

            if status is-interactive; and set -q argv[1]; and test "$argv[1]" = VARIABLE
              commandline -f repaint 2>/dev/null
            end
          '';

          description = "Sync Starship config with the active Modus color theme";
          onVariable = "fish_terminal_color_theme";
        };

        modus-theme = {
          body = ''
            set -l mode $argv[1]
            if test -z "$mode"
              set -l current auto
              if set -q __modus_theme_override[1]
                set current $__modus_theme_override
              end

              echo "mode: $current (terminal: $fish_terminal_color_theme)"
              if set -q STARSHIP_CONFIG
                echo "starship: $STARSHIP_CONFIG"
              end
              return 0
            end

            switch "$mode"
              case auto
                set -eg __modus_theme_override
                fish_config theme choose modus
              case light dark
                set -g __modus_theme_override $mode
                fish_config theme choose --color-theme=$mode modus
              case toggle
                set -l effective $fish_terminal_color_theme
                if set -q __modus_theme_override[1]
                  set effective $__modus_theme_override
                end

                if test "$effective" = dark
                  modus-theme light
                else
                  modus-theme dark
                end
                return $status
              case '*'
                echo "Usage: modus-theme [auto|light|dark|toggle]" >&2
                return 1
            end

            ${optionalString starshipEnabled "__modus_sync_starship"}
          '';

          description = "Switch Fish and Starship between Modus Operandi and Modus Vivendi";
        };
      };

      interactiveShellInit = ''
        set fish_greeting
        fish_config theme choose modus
        ${optionalString starshipEnabled "__modus_sync_starship"}
      '';
    };

    starship = {
      presets = [
        "plain-text-symbols"
      ];

      settings = {
        # Replace hardcoded 256-color and hex defaults with palette colors.
        c = {
          style = "bold bright-blue";
        };

        cpp = {
          style = "bold bright-blue";
        };

        gleam = {
          style = "bold purple";
        };

        haxe = {
          style = "bold bright-yellow";
        };

        mojo = {
          style = "bold bright-red";
        };

        package = {
          style = "bold bright-yellow";
        };

        palettes = {
          modus_operandi = mkStarshipPalette false palettes.light;
          modus_vivendi = mkStarshipPalette true palettes.dark;
        };

        perl = {
          style = "bold bright-blue";
        };

        php = {
          style = "bold bright-purple";
        };

        pulumi = {
          style = "bold purple";
        };

        quarto = {
          style = "bold bright-blue";
        };

        raku = {
          style = "bold bright-blue";
        };

        swift = {
          style = "bold bright-red";
        };

        terraform = {
          style = "bold bright-purple";
        };

        typst = {
          style = "bold cyan";
        };
      };
    };
  };

  xdg = {
    configFile = {
      "fish/themes/modus.theme" = {
        source = fishTheme;
      };

      "starship-modus-operandi.toml" =
        mkIf starshipEnabled
          {
            source = mkStarshipConfig "modus-operandi" "modus_operandi";
          };

      "starship-modus-vivendi.toml" =
        mkIf starshipEnabled
          {
            source = mkStarshipConfig "modus-vivendi" "modus_vivendi";
          };
    };
  };
}

{
  inputs,
  lib,
  pkgs,
  system,
  ...
}:
let
  inherit (inputs)
    steam
    ;

  inherit (lib)
    getExe'
    mkDefault
    mkForce
    ;
in
{
  imports = [
    steam.nixosModules.default
    system.profiles.firewall
    system.profiles.gamemode
    system.profiles.gamescope
  ];

  hardware = {
    graphics = {
      # Steam requires 64-bit and 32-bit graphics drivers regardless of host defaults.
      enable = mkForce true;
      enable32Bit = mkForce true;
    };
  };

  programs = {
    steam = {
      dedicatedServer = {
        openFirewall = mkDefault false;
      };

      enable = mkDefault true;

      extraCompatPackages = with pkgs; [
        proton-ge-bin
      ];

      package = mkDefault (
        pkgs.steam.override {
          extraBwrapArgs = [
            ''"''${steam_home_bwrap_args[@]}"''
          ];

          extraPreBwrapCmds = ''
            steam_home_bwrap_args=()
            if [ -n "''${HOME:-}" ] && [ -d "$HOME" ]; then
              steam_xdg_config="''${XDG_CONFIG_HOME:-$HOME/.config}"
              steam_xdg_cache="''${XDG_CACHE_HOME:-$HOME/.cache}"
              steam_xdg_data="''${XDG_DATA_HOME:-$HOME/.local/share}"
              steam_xdg_state="''${XDG_STATE_HOME:-$HOME/.local/state}"
              steam_home="$steam_xdg_data/steam-home"
              ${getExe' pkgs.coreutils "mkdir"} -p \
                "$steam_home" \
                "$steam_xdg_config" \
                "$steam_xdg_cache" \
                "$steam_xdg_data" \
                "$steam_xdg_state" \
                "$HOME/.local"

              steam_home_bwrap_args+=(
                --bind "$steam_home" "$HOME"
                --bind "$steam_xdg_config" "$steam_xdg_config"
                --bind "$steam_xdg_cache" "$steam_xdg_cache"
                --bind "$HOME/.local" "$HOME/.local"
              )

              if [[ "$steam_xdg_data" != "$HOME/.local/"* ]] && [ "$steam_xdg_data" != "$HOME/.local" ]; then
                steam_home_bwrap_args+=(--bind "$steam_xdg_data" "$steam_xdg_data")
              fi

              if [[ "$steam_xdg_state" != "$HOME/.local/"* ]] && [ "$steam_xdg_state" != "$HOME/.local" ]; then
                steam_home_bwrap_args+=(--bind "$steam_xdg_state" "$steam_xdg_state")
              fi

              if [ -n "''${XAUTHORITY:-}" ] && [[ "$XAUTHORITY" == "$HOME"/* ]] && [ -e "$XAUTHORITY" ]; then
                steam_home_bwrap_args+=(--ro-bind "$XAUTHORITY" "$XAUTHORITY")
              fi

              steam_pwd="$(pwd)"
              if [[ "$steam_pwd" == "$HOME"/* ]] \
                && [[ "$steam_pwd" != "$HOME/.local" ]] && [[ "$steam_pwd" != "$HOME/.local/"* ]] \
                && [[ "$steam_pwd" != "$steam_xdg_config" ]] && [[ "$steam_pwd" != "$steam_xdg_config/"* ]] \
                && [[ "$steam_pwd" != "$steam_xdg_cache" ]] && [[ "$steam_pwd" != "$steam_xdg_cache/"* ]] \
                && [[ "$steam_pwd" != "$steam_xdg_data" ]] && [[ "$steam_pwd" != "$steam_xdg_data/"* ]] \
                && [[ "$steam_pwd" != "$steam_xdg_state" ]] && [[ "$steam_pwd" != "$steam_xdg_state/"* ]]; then
                steam_home_bwrap_args+=(--chdir "$HOME")
              fi
            fi
          '';
        }
      );

      remotePlay = {
        openFirewall = mkDefault false;
      };
    };
  };
}

{
  home,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    getExe'
    mkDefault
    ;
in
{
  imports = [
    home.modules.onlyoffice
  ];

  programs = {
    onlyoffice = {
      enable = mkDefault true;

      extraBwrapArgs = [
        ''"''${onlyoffice_home_bwrap_args[@]}"''
      ];

      # Shadow $HOME with a tmpfs and re-bind existing entries so CEF/NSS
      # writes .pki into XDG_DATA_HOME/pki without creating ~/.pki on host.
      extraPreBwrapCmds = ''
        onlyoffice_home_bwrap_args=()
        if [ -n "''${HOME:-}" ] && [ -d "$HOME" ]; then
          onlyoffice_home="''${HOME%/}"
          onlyoffice_xdg_config="''${XDG_CONFIG_HOME:-$onlyoffice_home/.config}"
          onlyoffice_xdg_cache="''${XDG_CACHE_HOME:-$onlyoffice_home/.cache}"
          onlyoffice_xdg_data="''${XDG_DATA_HOME:-$onlyoffice_home/.local/share}"
          onlyoffice_xdg_state="''${XDG_STATE_HOME:-$onlyoffice_home/.local/state}"
          onlyoffice_pki="$onlyoffice_xdg_data/pki"

          ${getExe' pkgs.coreutils "mkdir"} -p \
            "$onlyoffice_xdg_config" \
            "$onlyoffice_xdg_cache" \
            "$onlyoffice_xdg_data" \
            "$onlyoffice_xdg_state" \
            "$onlyoffice_pki"

          onlyoffice_home_bwrap_args+=(--tmpfs "$onlyoffice_home")

          for onlyoffice_entry in \
            "$onlyoffice_home"/* \
            "$onlyoffice_home"/.[!.]* \
            "$onlyoffice_home"/..?*; do
            if [ ! -e "$onlyoffice_entry" ] && [ ! -L "$onlyoffice_entry" ]; then
              continue
            fi

            if [ "$onlyoffice_entry" = "$onlyoffice_home/.pki" ]; then
              continue
            fi

            if [ -L "$onlyoffice_entry" ]; then
              onlyoffice_home_bwrap_args+=(
                --symlink
                "$(${getExe' pkgs.coreutils "readlink"} "$onlyoffice_entry")"
                "$onlyoffice_entry"
              )
            else
              onlyoffice_home_bwrap_args+=(
                --bind
                "$onlyoffice_entry"
                "$onlyoffice_entry"
              )
            fi
          done

          onlyoffice_home_bwrap_args+=(
            --bind
            "$onlyoffice_pki"
            "$onlyoffice_home/.pki"
          )
        fi
      '';
    };
  };
}

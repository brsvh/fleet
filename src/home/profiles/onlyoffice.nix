{
  config,
  home,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    genAttrs
    getExe'
    mkDefault
    mkIf
    ;

  onlyofficeDesktop = "onlyoffice-desktopeditors.desktop";

  # Register office document formats and the oo-office scheme, leaving
  # PDF, plain text, Markdown, CSV/TSV, and e-book formats to Chrome
  # and Emacs.
  onlyofficeMimeTypes = [
    "application/msword"
    "application/msword-template"
    "application/oxps"
    "application/rtf"
    "application/vnd.apple.keynote"
    "application/vnd.apple.numbers"
    "application/vnd.apple.pages"
    "application/vnd.ms-excel"
    "application/vnd.ms-excel.sheet.binary.macroEnabled.12"
    "application/vnd.ms-excel.sheet.macroEnabled.12"
    "application/vnd.ms-excel.template.macroEnabled.12"
    "application/vnd.ms-powerpoint"
    "application/vnd.ms-powerpoint.presentation.macroEnabled.12"
    "application/vnd.ms-powerpoint.slideshow.macroEnabled.12"
    "application/vnd.ms-powerpoint.template.macroEnabled.12"
    "application/vnd.ms-visio.drawing.macroEnabled.main+xml"
    "application/vnd.ms-visio.drawing.main+xml"
    "application/vnd.ms-visio.stencil.macroEnabled.main+xml"
    "application/vnd.ms-visio.stencil.main+xml"
    "application/vnd.ms-visio.template.macroEnabled.main+xml"
    "application/vnd.ms-visio.template.main+xml"
    "application/vnd.ms-word.document.macroEnabled.12"
    "application/vnd.ms-word.template.macroEnabled.12"
    "application/vnd.ms-xpsdocument"
    "application/vnd.oasis.opendocument.graphics"
    "application/vnd.oasis.opendocument.presentation"
    "application/vnd.oasis.opendocument.presentation-flat-xml"
    "application/vnd.oasis.opendocument.presentation-template"
    "application/vnd.oasis.opendocument.spreadsheet"
    "application/vnd.oasis.opendocument.spreadsheet-flat-xml"
    "application/vnd.oasis.opendocument.spreadsheet-template"
    "application/vnd.oasis.opendocument.text"
    "application/vnd.oasis.opendocument.text-flat-xml"
    "application/vnd.oasis.opendocument.text-template"
    "application/vnd.openxmlformats-officedocument.presentationml.presentation"
    "application/vnd.openxmlformats-officedocument.presentationml.slideshow"
    "application/vnd.openxmlformats-officedocument.presentationml.template"
    "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
    "application/vnd.openxmlformats-officedocument.spreadsheetml.template"
    "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
    "application/vnd.openxmlformats-officedocument.wordprocessingml.template"
    "application/vnd.sun.xml.calc"
    "application/vnd.sun.xml.impress"
    "application/vnd.sun.xml.writer"
    "application/vnd.sun.xml.writer.template"
    "application/wps-office.dps"
    "application/wps-office.dpt"
    "application/wps-office.et"
    "application/wps-office.ett"
    "application/wps-office.wps"
    "application/wps-office.wpt"
    "application/x-hwp"
    "application/x-hwpx"
    "x-scheme-handler/oo-office"
  ];
in
{
  imports = [
    home.modules.onlyoffice
    home.profiles.xdg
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

  xdg = mkIf config.programs.onlyoffice.enable {
    mimeApps = {
      defaultApplications =
        genAttrs onlyofficeMimeTypes
          (_: mkDefault [ onlyofficeDesktop ]);
    };
  };
}

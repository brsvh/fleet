{
  config,
  home,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    makeOverridable
    mkDefault
    ;

  # REVIEW: https://bugzilla.mozilla.org/show_bug.cgi?id=2005167
  nativeMessagingHostLauncher = pkgs.writeShellScript "firefox-native-messaging-hosts" ''
    xdgConfigHome="''${XDG_CONFIG_HOME:-}"

    case "$xdgConfigHome" in
      /*) ;;
      *) xdgConfigHome="${config.xdg.configHome}" ;;
    esac

    nativeMessagingHostsDir="$xdgConfigHome/mozilla/native-messaging-hosts"
    firefoxInner="''${0%/*}/firefox-inner"

    if [ -d "$nativeMessagingHostsDir" ]; then
      legacyNativeMessagingHostsDir="$HOME/.mozilla/native-messaging-hosts"

      exec ${pkgs.bubblewrap}/bin/bwrap \
        --bind / / \
        --dev-bind /dev /dev \
        --ro-bind \
          "$nativeMessagingHostsDir" \
          "$legacyNativeMessagingHostsDir" \
        -- "$firefoxInner" "$@"
    fi

    exec "$firefoxInner" "$@"
  '';

  firefoxPackage = makeOverridable (
    args@{
      appDataDir ? null,
      cfg ? { },
      ...
    }:
    (pkgs.wrapFirefox pkgs.firefox.unwrapped args)
    .overrideAttrs
      (prevAttrs: {
        buildCommand = prevAttrs.buildCommand + ''
          mv "$out/bin/firefox" "$out/bin/firefox-inner"
          install -m 0755 \
            ${nativeMessagingHostLauncher} \
            "$out/bin/firefox"
        '';
      })
  ) { };
in
{
  imports = [
    home.profiles.xdg
  ];

  programs = {
    firefox = {
      enable = mkDefault true;
      package = firefoxPackage;
    };
  };
}

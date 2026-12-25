{
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    mkDefault
    ;
in
{
  home = {
    packages = with pkgs; [
      comma
      nix-du
      nix-output-monitor
      nix-prefetch-scripts
      nix-tree
      nixpkgs-review
      nvd
    ];
  };

  programs = {
    nh = {
      clean = {
        dates = "monthly";
      };

      enable = mkDefault true;
    };

    nix-index = {
      enable = mkDefault true;
    };

    nix-init = {
      enable = mkDefault true;
    };
  };
}

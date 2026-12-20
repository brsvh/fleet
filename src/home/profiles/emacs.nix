{
  home,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    attrValues
    concatMap
    filterAttrs
    getName
    isDerivation
    mkDefault
    optional
    pipe
    removeSuffix
    ;

  inherit (pkgs)
    fetchFromGitHub
    linkFarm
    ;

  sharedLibraryExtension =
    pkgs.stdenv.targetPlatform.extensions.sharedLibrary;

  mkEntry = drv: name: {
    name = "lib${name}${sharedLibraryExtension}";
    path = "${drv}/parser";
  };

  # Use tek's maintained tree-sitter-haskell grammar instead of upstream.
  treeSitterHaskell =
    pkgs.tree-sitter.buildGrammar
      {
        generate = true;
        language = "haskell";

        src = fetchFromGitHub {
          hash = "sha256-BbpNT1E7edx8/cc02J8D1Hl+k0trmyM1jbN3JlhiH+4=";
          owner = "tek";
          repo = "tree-sitter-haskell";
          rev = "d0b03ca15c611504ba8a94f0aaa0fa47cf65a05b";
        };

        version = "1.0.0";
      };

  treeSitterGrammars =
    pipe
      (
        pkgs.tree-sitter-grammars
        // {
          tree-sitter-haskell = treeSitterHaskell;
        }
      )
      [
        (filterAttrs (_: isDerivation))
        attrValues
      ];

  treeSitterGrammarsPath =
    linkFarm "treesit-grammars"
      (
        concatMap (
          drv:
          let
            baseName = removeSuffix "-grammar" (getName drv);
          in
          [ (mkEntry drv baseName) ]
          # Fix markdown-inline grammars for markdown-ts-mode.
          ++ optional (
            baseName == "tree-sitter-markdown_inline"
          ) (mkEntry drv "tree-sitter-markdown-inline")
        ) treeSitterGrammars
      );
in
{
  imports = [
    home.modules.emacs
    home.profiles.git
  ];

  programs = {
    emacs = {
      enable = true;

      extraConfig = ''
        (eval-when-compile
          (require 'use-package))

        (use-package emacs
          :demand t
          :no-require t

          :init
          (add-to-list 'treesit-extra-load-path "${treeSitterGrammarsPath}"))
      '';

      package = mkDefault pkgs.emacs-gtk;
    };

    git = {
      ignores = [
        "*.elc"
        "*.rel"
        "*.~undo-tree~"
        "*_archive"
        "*_flymake.*"
        "*~"
        ".\#*"
        ".org-id-locations"
        "/.emacs.desktop"
        "/.emacs.desktop.lock"
        "/auto/"
        "\#*\#"
        "auto-save-list"
        "tramp"
      ];
    };
  };
}

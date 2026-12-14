{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    mkIf
    mkMerge
    mkOption
    optionalString
    pathExists
    types
    ;

  inherit (pkgs)
    runCommandLocal
    writeText
    ;
in
{
  options = {
    programs = {
      emacs = {
        earlyInitFile = mkOption {
          default = null;

          description = ''
            The user's early init file.
          '';

          type = with types; nullOr path;
        };

        extraEarlyConfig = mkOption {
          default = "";

          description = ''
            Configuration included in the early-default library after
            the user's early init file.
          '';

          type = types.lines;
        };

        initFile = mkOption {
          default = null;

          description = ''
            The user's initialization file.
          '';

          type = with types; nullOr path;
        };
      };
    };
  };

  config =
    let
      cfg = config.programs.emacs;

      isXDG = config.xdg.enable;

      notXDG = !config.xdg.enable;

      hasInitFile =
        file: xdg:
        cfg.enable
        && file != null
        && pathExists file
        && xdg;

      compileElisp =
        source: file:
        let
          extraArgs = optionalString (
            file == "init.el" && cfg.extraConfig != ""
          ) "--load default";
        in
        runCommandLocal "emacs-${file}-byte-code" { } ''
          export HOME="$TMPDIR"
          cp ${source} ${file}
          ${cfg.finalPackage}/bin/emacs \
            --batch \
            --quick \
            ${extraArgs} \
            --funcall batch-byte-compile \
            ${file}
          mkdir -p $out
          cp ${file}c $out/
        '';

      compiledEarlyInitFile = compileElisp cfg.earlyInitFile "early-init.el";

      compiledInitFile = compileElisp cfg.initFile "init.el";
    in
    mkMerge [
      (mkIf (cfg.enable && cfg.extraEarlyConfig != "") {
        programs = {
          emacs = {
            extraPackages = epkgs: [
              (epkgs.trivialBuild {
                pname = "early-default";

                src = writeText "early-default.el" ''
                  ;;; early-default.el --- Early Default Config -*- lexical-binding: t; -*-

                  ${cfg.extraEarlyConfig}

                  ;;; early-default.el ends here
                '';

                version = "0.1.0";
              })
            ];
          };
        };
      })
      (mkIf (hasInitFile cfg.initFile isXDG) {
        xdg = {
          configFile = {
            "emacs/init.el" = {
              source = cfg.initFile;
            };

            "emacs/init.elc" = {
              source = "${compiledInitFile}/init.elc";
            };
          };
        };
      })
      (mkIf (hasInitFile cfg.earlyInitFile isXDG) {
        xdg = {
          configFile = {
            "emacs/early-init.el" = {
              source = cfg.earlyInitFile;
            };

            "emacs/early-init.elc" = {
              source = "${compiledEarlyInitFile}/early-init.elc";
            };
          };
        };
      })
      (mkIf (hasInitFile cfg.initFile notXDG) {
        home = {
          file = {
            ".emacs.d/init.el" = {
              source = cfg.initFile;
            };

            ".emacs.d/init.elc" = {
              source = "${compiledInitFile}/init.elc";
            };
          };
        };
      })
      (mkIf (hasInitFile cfg.earlyInitFile notXDG) {
        home = {
          file = {
            ".emacs.d/early-init.el" = {
              source = cfg.earlyInitFile;
            };

            ".emacs.d/early-init.elc" = {
              source = "${compiledEarlyInitFile}/early-init.elc";
            };
          };
        };
      })
    ];
}

{
  description = "A personal fleet of workstation and server configurations";

  inputs = {
    blank = {
      url = "git+https://github.com/divnix/blank.git?ref=master";
    };

    bun = {
      inputs = {
        flake-parts = {
          follows = "flake-parts";
        };

        nixpkgs = {
          follows = "nixpkgs";
        };

        systems = {
          follows = "systems";
        };

        treefmt-nix = {
          follows = "treefmt";
        };
      };

      url = "git+https://github.com/nix-community/bun2nix.git?ref=master";
    };

    chinese-fonts-overlay = {
      inputs = {
        nixpkgs = {
          follows = "nixpkgs";
        };
      };

      url = "git+https://github.com/brsvh/chinese-fonts-overlay.git?ref=main";
    };

    crane = {
      url = "git+https://github.com/ipetkov/crane.git?ref=refs/tags/v0.24.0";
    };

    deploy = {
      inputs = {
        flake-compat = {
          follows = "flake-compat";
        };

        nixpkgs = {
          follows = "nixpkgs";
        };

        utils = {
          follows = "flake-utils";
        };
      };

      url = "git+https://github.com/serokell/deploy-rs.git?ref=master";
    };

    devshell = {
      inputs = {
        nixpkgs = {
          follows = "nixpkgs";
        };
      };

      url = "git+https://github.com/numtide/devshell.git?ref=main";
    };

    disko = {
      inputs = {
        nixpkgs = {
          follows = "nixpkgs";
        };
      };

      url = "git+https://github.com/nix-community/disko.git?ref=master";
    };

    emacs-bs = {
      inputs = {
        flake-parts = {
          follows = "flake-parts";
        };

        nixpkgs = {
          follows = "nixpkgs";
        };
      };

      url = "git+https://github.com/brsvh/emacs-bs.git?ref=main";
    };

    emacs-elfmt = {
      inputs = {
        flake-parts = {
          follows = "flake-parts";
        };

        nixpkgs = {
          follows = "nixpkgs";
        };
      };

      url = "git+https://github.com/brsvh/emacs-elfmt.git?ref=main";
    };

    emacs-ghostel-dwim = {
      inputs = {
        flake-parts = {
          follows = "flake-parts";
        };

        nixpkgs = {
          follows = "nixpkgs";
        };
      };

      url = "git+https://github.com/brsvh/emacs-ghostel-dwim.git?ref=main";
    };

    emacs-jieba-rs = {
      inputs = {
        crane = {
          follows = "crane";
        };

        flake-parts = {
          follows = "flake-parts";
        };

        nixpkgs = {
          follows = "nixpkgs";
        };

        rust-overlay = {
          follows = "rust-overlay";
        };
      };

      url = "git+https://github.com/brsvh/emacs-jieba-rs.git?ref=main";
    };

    emacs-mbtype = {
      inputs = {
        flake-parts = {
          follows = "flake-parts";
        };

        nixpkgs = {
          follows = "nixpkgs";
        };
      };

      url = "git+https://github.com/brsvh/emacs-mbtype.git?ref=main";
    };

    emacs-overlay = {
      inputs = {
        nixpkgs = {
          follows = "nixpkgs";
        };

        nixpkgs-stable = {
          follows = "nixpkgs";
        };
      };

      url = "git+https://github.com/nix-community/emacs-overlay.git?ref=master";
    };

    emacs-proofread = {
      inputs = {
        flake-parts = {
          follows = "flake-parts";
        };

        nixpkgs = {
          follows = "nixpkgs";
        };
      };

      url = "git+https://github.com/brsvh/emacs-proofread.git?ref=main";
    };

    emacs-tessera = {
      inputs = {
        flake-parts = {
          follows = "flake-parts";
        };

        nixpkgs = {
          follows = "nixpkgs";
        };
      };

      url = "git+https://github.com/brsvh/emacs-tessera.git?ref=main";
    };

    emacs-use-package-keymap = {
      inputs = {
        flake-parts = {
          follows = "flake-parts";
        };

        nixpkgs = {
          follows = "nixpkgs";
        };
      };

      url = "git+https://github.com/brsvh/emacs-use-package-keymap.git?ref=main";
    };

    flake-compat = {
      flake = false;
      url = "git+https://github.com/NixOS/flake-compat.git?ref=master";
    };

    flake-parts = {
      inputs = {
        nixpkgs-lib = {
          follows = "nixpkgs";
        };
      };

      url = "git+https://github.com/hercules-ci/flake-parts.git?ref=main";
    };

    flake-utils = {
      inputs = {
        systems = {
          follows = "systems";
        };
      };

      url = "git+https://github.com/numtide/flake-utils.git?ref=main";
    };

    gnome-shell-theme-modus = {
      inputs = {
        flake-parts = {
          follows = "flake-parts";
        };

        nixpkgs = {
          follows = "nixpkgs";
        };
      };

      url = "git+https://github.com/modus-desktop/gnome-shell-theme-modus.git?ref=main";
    };

    hercules-ci-effects = {
      inputs = {
        flake-parts = {
          follows = "flake-parts";
        };

        nixpkgs = {
          follows = "nixpkgs";
        };
      };

      url = "git+https://github.com/hercules-ci/hercules-ci-effects.git?ref=master";
    };

    home-manager = {
      inputs = {
        nixpkgs = {
          follows = "nixpkgs";
        };
      };

      url = "git+https://github.com/nix-community/home-manager.git?ref=master";
    };

    import-tree = {
      url = "git+https://github.com/denful/import-tree.git?ref=main";
    };

    infix = {
      inputs = {
        nixpkgs = {
          follows = "nixpkgs";
        };
      };

      url = "git+https://github.com/brsvh/infix.git?ref=main";
    };

    lanzaboote = {
      inputs = {
        crane = {
          follows = "crane";
        };

        nixpkgs = {
          follows = "nixpkgs";
        };

        pre-commit = {
          follows = "blank";
        };

        rust-overlay = {
          follows = "rust-overlay";
        };
      };

      url = "git+https://github.com/nix-community/lanzaboote.git?ref=refs/tags/v1.2.0";
    };

    llm-agents = {
      inputs = {
        bun2nix = {
          follows = "bun";
        };

        flake-parts = {
          follows = "flake-parts";
        };

        nixpkgs = {
          follows = "nixpkgs";
        };

        systems = {
          follows = "systems";
        };
      };

      url = "git+https://github.com/numtide/llm-agents.nix?ref=main";
    };

    mailserver = {
      inputs = {
        blobs = {
          follows = "mailserver-blobs";
        };

        flake-compat = {
          follows = "flake-compat";
        };

        git-hooks = {
          follows = "blank";
        };

        nixpkgs = {
          follows = "nixpkgs";
        };
      };

      url = "git+https://gitlab.com/simple-nixos-mailserver/nixos-mailserver.git?ref=main";
    };

    mailserver-blobs = {
      flake = false;
      url = "git+https://gitlab.com/simple-nixos-mailserver/blobs.git?ref=master";
    };

    modus-gtk-theme = {
      inputs = {
        flake-parts = {
          follows = "flake-parts";
        };

        nixpkgs = {
          follows = "nixpkgs";
        };
      };

      url = "git+https://github.com/modus-desktop/modus-gtk-theme.git?ref=main";
    };

    modus-kde = {
      inputs = {
        flake-parts = {
          follows = "flake-parts";
        };

        nixpkgs = {
          follows = "nixpkgs";
        };
      };

      url = "git+https://github.com/modus-desktop/modus-kde.git?ref=main";
    };

    nix-unit = {
      inputs = {
        nix-github-actions = {
          follows = "blank";
        };

        nixpkgs = {
          follows = "nixpkgs";
        };

        treefmt-nix = {
          follows = "blank";
        };
      };

      url = "git+https://github.com/nix-community/nix-unit.git?ref=main";
    };

    nixos = {
      url = "git+https://github.com/NixOS/nixpkgs.git?ref=nixos-unstable";
    };

    nixpkgs = {
      follows = "nixos";
    };

    plasma-manager = {
      inputs = {
        home-manager = {
          follows = "home-manager";
        };

        nixpkgs = {
          follows = "nixpkgs";
        };
      };

      url = "git+https://github.com/nix-community/plasma-manager.git?ref=trunk";
    };

    rust-overlay = {
      inputs = {
        nixpkgs = {
          follows = "nixpkgs";
        };
      };

      url = "git+https://github.com/oxalica/rust-overlay.git?ref=master";
    };

    sops = {
      inputs = {
        nixpkgs = {
          follows = "nixpkgs";
        };
      };

      url = "git+https://github.com/Mic92/sops-nix.git?ref=master";
    };

    steam = {
      inputs = {
        flake-parts = {
          follows = "flake-parts";
        };

        nixpkgs = {
          follows = "nixpkgs";
        };

        systems = {
          follows = "systems";
        };
      };

      url = "git+https://github.com/different-name/steam-config-nix.git?ref=main";
    };

    systems = {
      url = "git+https://github.com/nix-systems/x86_64-linux.git?ref=main";
    };

    treefmt = {
      inputs = {
        nixpkgs = {
          follows = "nixpkgs";
        };
      };

      url = "git+https://github.com/numtide/treefmt-nix.git?ref=main";
    };
  };

  nixConfig = {
    experimental-features = [
      "ca-derivations"
      "flakes"
    ];

    extra-substituters = [
      "https://cache.numtide.com"
      "https://nix-community.cachix.org"
    ];

    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };

  outputs =
    inputs@{
      flake-parts,
      infix,
      nixpkgs,
      ...
    }:
    let
      inherit (flake-parts.lib)
        mkFlake
        ;

      inherit (infix.lib)
        readDir
        ;

      inherit (nixpkgs.lib)
        attrNames
        filter
        map
        pathExists
        pipe
        ;

      projectRoot = ./.;

      flakeModules =
        let
          tree = readDir projectRoot;

          getFlakeModule =
            subdir: projectRoot + /${subdir}/flake-module.nix;

          hasFlakeModule =
            subdir:
            tree.${subdir} == "directory"
            && pathExists (getFlakeModule subdir);
        in
        pipe tree [
          attrNames
          (filter hasFlakeModule)
          (map getFlakeModule)
        ];
    in
    mkFlake
      {
        inherit
          inputs
          ;

        specialArgs = {
          inherit
            projectRoot
            ;

          infix-lib = infix.lib;
        };
      }
      {
        imports = flakeModules;
      };
}

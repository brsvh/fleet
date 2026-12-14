{
  config,
  inputs,
  lib,
  projectRoot,
  self,
  ...
}:
let
  inherit (inputs)
    chinese-fonts-overlay
    emacs-bs
    emacs-ghostel-dwim
    emacs-jieba-rs
    emacs-mbtype
    emacs-overlay
    emacs-proofread
    emacs-tessera
    gnome-shell-theme-modus
    infix
    llm-agents
    modus-gtk-theme
    modus-kde
    nixpkgs
    ;

  inherit (fleet-lib.importers)
    collect
    ;

  inherit (fleet-lib.transformers)
    excludeTopLevelDirs
    filterNix
    removeExtension
    removeInternalPath
    ;

  inherit (lib)
    attrValues
    mkIf
    pipe
    removeAttrs
    ;

  fleet-lib = self.lib;

  home = collect (projectRoot + /src/home) [
    filterNix
    removeExtension
    removeInternalPath
  ];

  system = collect (projectRoot + /src/system) [
    filterNix
    removeExtension
    removeInternalPath
  ];

  fleet = collect (projectRoot + /src) [
    (excludeTopLevelDirs [
      "home"
      "system"
    ])
    removeExtension
  ];

  bingshanUser =
    {
      config,
      ...
    }:
    {
      imports = [
        fleet.bingshan.user
      ];

      systemd = {
        services = {
          home-manager-bingshan =
            mkIf config.services.gvfs.enable
              {
                environment = {
                  # Keep boot-time activation from starting session-scoped GVFS.
                  GIO_USE_VFS = "local";
                };
              };
        };
      };

      users = {
        users = {
          bingshan = {
            extraGroups = [
              "kvm"
              "libvirtd"
            ];
          };
        };
      };
    };

  profilesToList =
    profiles:
    pipe profiles [
      (
        attrs:
        removeAttrs attrs [
          "__path"
        ]
      )
      attrValues
    ];
in
{
  imports = [
    infix.flakeModules.configurations
  ];

  configurations = {
    home = {
      archive = {
        inherit (fleet.archive)
          home
          ;
      };

      bingshan = {
        inherit (fleet.bingshan)
          home
          ;

        profiles = profilesToList fleet.bingshan.profiles;

        specialArgs = {
          inherit (fleet)
            bingshan
            ;
        };
      };

      ops = {
        inherit (fleet.ops)
          home
          ;

        profiles = profilesToList fleet.ops.profiles;

        specialArgs = {
          inherit (fleet)
            ops
            ;
        };
      };

      root = {
        inherit (fleet.root)
          home
          ;

        profiles = profilesToList fleet.root.profiles;

        specialArgs = {
          inherit (fleet)
            root
            ;
        };
      };

      global = {
        nixpkgs = {
          config = {
            allowUnfree = true;
          };

          input = nixpkgs;

          overlays = [
            chinese-fonts-overlay.overlays.default
            emacs-bs.overlays.default
            emacs-ghostel-dwim.overlays.default
            emacs-jieba-rs.overlays.default
            emacs-mbtype.overlays.default
            emacs-overlay.overlays.default
            emacs-proofread.overlays.default
            emacs-tessera.overlays.default
            gnome-shell-theme-modus.overlays.default
            infix.overlays.default
            infix.overlays.emacs-packages
            llm-agents.overlays.shared-nixpkgs
            modus-gtk-theme.overlays.default
            modus-kde.overlays.default
          ];

          system = "x86_64-linux";
        };

        specialArgs = {
          inherit
            home
            inputs
            ;

          inherit (fleet)
            azaleoid
            bingshan
            ops
            root
            ;
        };
      };
    };

    system = {
      azaleoid = {
        inherit (fleet.azaleoid)
          system
          ;

        profiles = profilesToList fleet.azaleoid.profiles;

        users = {
          bingshan = {
            home = config.configurations.home.bingshan // {
              profiles =
                config.configurations.home.bingshan.profiles
                ++ [
                  fleet.bingshan.special-profiles.gnome
                ];
            };

            user = bingshanUser;
          };

          root = {
            inherit (fleet.root)
              user
              ;

            home = config.configurations.home.root;
          };
        };
      };

      camellia = {
        inherit (fleet.camellia)
          system
          ;

        profiles = profilesToList fleet.camellia.profiles;

        users = {
          archive = {
            inherit (fleet.archive)
              user
              ;

            home = config.configurations.home.archive;
          };

          ops = {
            inherit (fleet.ops)
              user
              ;

            home = config.configurations.home.ops;
          };

          root = {
            inherit (fleet.root)
              user
              ;

            home = config.configurations.home.root;
          };
        };
      };

      erythron = {
        inherit (fleet.erythron)
          system
          ;

        profiles = profilesToList fleet.erythron.profiles;

        users = {
          bingshan = {
            home = config.configurations.home.bingshan // {
              profiles =
                config.configurations.home.bingshan.profiles
                ++ [
                  fleet.bingshan.special-profiles.gnome
                ];
            };

            user = bingshanUser;
          };

          root = {
            inherit (fleet.root)
              user
              ;

            home = config.configurations.home.root;
          };
        };
      };

      magnolia = {
        inherit (fleet.magnolia)
          system
          ;

        profiles = profilesToList fleet.magnolia.profiles;

        users = {
          bingshan = {
            home = config.configurations.home.bingshan // {
              profiles =
                config.configurations.home.bingshan.profiles
                ++ [
                  fleet.bingshan.special-profiles.nvidia
                  fleet.bingshan.special-profiles.plasma
                  fleet.bingshan.special-profiles.steam
                  home.modules.krdp
                  {
                    services = {
                      krdp = {
                        enable = true;
                        hostname = "magnolia.tail.bingshan.org";
                      };
                    };
                  }
                ];
            };

            user = bingshanUser;
          };

          root = {
            inherit (fleet.root)
              user
              ;

            home = config.configurations.home.root;
          };
        };
      };

      global = {
        nixpkgs = {
          config = {
            allowUnfree = true;
          };

          input = nixpkgs;

          overlays = [
            chinese-fonts-overlay.overlays.default
            emacs-bs.overlays.default
            emacs-ghostel-dwim.overlays.default
            emacs-jieba-rs.overlays.default
            emacs-mbtype.overlays.default
            emacs-overlay.overlays.default
            emacs-proofread.overlays.default
            emacs-tessera.overlays.default
            gnome-shell-theme-modus.overlays.default
            infix.overlays.default
            infix.overlays.emacs-packages
            llm-agents.overlays.shared-nixpkgs
            modus-gtk-theme.overlays.default
            modus-kde.overlays.default
          ];
        };

        specialArgs = {
          inherit
            home
            inputs
            system
            ;

          inherit (fleet)
            azaleoid
            camellia
            erythron
            magnolia
            bingshan
            ops
            root
            ;
        };
      };
    };
  };
}

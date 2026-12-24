{
  config,
  inputs,
  lib,
  projectRoot,
  self,
  ...
}:
let
  fleet-lib = self.lib;

  inherit (fleet-lib.importers)
    collect
    ;

  inherit (fleet-lib.transformers)
    excludeTopLevelDirs
    filterNix
    removeExtension
    removeInternalPath
    ;

  inherit (inputs)
    chinese-fonts-overlay
    emacs-bs
    emacs-ghostel-dwim
    emacs-jieba-rs
    emacs-mbtype
    emacs-overlay
    emacs-proofread
    emacs-tessera
    emacs-use-package-keymap
    gnome-shell-theme-modus
    infix
    llm-agents
    modus-gtk-theme
    modus-kde
    nixpkgs
    ;

  inherit (lib)
    attrNames
    attrValues
    genAttrs
    map
    pipe
    removeAttrs
    ;

  fleet = collect (projectRoot + /src) [
    (excludeTopLevelDirs [
      "home"
      "system"
    ])
    removeExtension
  ];

  home = collect (projectRoot + /src/home) [
    filterNix
    removeExtension
    removeInternalPath
  ];

  overlays = [
    chinese-fonts-overlay.overlays.default
    emacs-bs.overlays.default
    emacs-ghostel-dwim.overlays.default
    emacs-jieba-rs.overlays.default
    emacs-mbtype.overlays.default
    emacs-overlay.overlays.default
    emacs-proofread.overlays.default
    emacs-tessera.overlays.default
    emacs-use-package-keymap.overlays.default
    gnome-shell-theme-modus.overlays.default
    infix.overlays.default
    infix.overlays.emacs-packages
    llm-agents.overlays.shared-nixpkgs
    modus-gtk-theme.overlays.default
    modus-kde.overlays.default
  ];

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

  system = collect (projectRoot + /src/system) [
    filterNix
    removeExtension
    removeInternalPath
  ];

  mkHome =
    name:
    let
      entry = fleet.${name};
    in
    {
      inherit (entry)
        home
        ;

      profiles = profilesToList (entry.profiles or { });

      specialArgs = {
        ${name} = entry;
      };
    };

  mkSystem =
    name: users:
    let
      entry = fleet.${name};
      userNames = attrNames users;
    in
    {
      inherit
        users
        ;

      inherit (entry)
        system
        ;

      profiles = profilesToList entry.profiles;

      specialArgs =
        genAttrs userNames (user: fleet.${user})
        // {
          ${name} = entry;
        };
    };

  mkUser =
    name: specialProfiles:
    let
      baseHome = config.configurations.home.${name};
      entry = fleet.${name};
    in
    {
      inherit (entry)
        user
        ;

      home =
        if specialProfiles == [ ] then
          baseHome
        else
          baseHome
          // {
            profiles =
              baseHome.profiles
              ++ map (
                profile: entry.special-profiles.${profile}
              ) specialProfiles;
          };
    };
in
{
  imports = [
    infix.flakeModules.configurations
  ];

  configurations = {
    home = {
      archive = mkHome "archive";
      bingshan = mkHome "bingshan";

      global = {
        nixpkgs = {
          inherit
            overlays
            ;

          config = {
            allowUnfree = true;
          };

          input = nixpkgs;
          system = "x86_64-linux";
        };

        specialArgs = {
          inherit
            home
            inputs
            ;
        };
      };

      ops = mkHome "ops";
      root = mkHome "root";
    };

    system = {
      azaleoid = mkSystem "azaleoid" {
        bingshan = mkUser "bingshan" [
          "gnome"
          "syncthing"
        ];
        root = mkUser "root" [ ];
      };

      camellia = mkSystem "camellia" {
        archive = mkUser "archive" [ ];
        ops = mkUser "ops" [ ];
        root = mkUser "root" [ ];
      };

      erythron = mkSystem "erythron" {
        bingshan = mkUser "bingshan" [
          "gnome"
          "syncthing"
        ];
        root = mkUser "root" [ ];
      };

      global = {
        nixpkgs = {
          inherit
            overlays
            ;

          config = {
            allowUnfree = true;
          };

          input = nixpkgs;
        };

        specialArgs = {
          inherit
            home
            inputs
            system
            ;
        };
      };

      magnolia = mkSystem "magnolia" {
        bingshan = mkUser "bingshan" [
          "nvidia"
          "plasma"
          "steam"
          "syncthing"
        ];

        root = mkUser "root" [ ];
      };
    };
  };
}

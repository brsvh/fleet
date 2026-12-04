{
  inputs,
  lib,
  pkgs,
  system,
  ...
}:
let
  inherit (inputs)
    emacs-elfmt
    plasma-manager
    ;

  inherit (emacs-elfmt.packages.${system})
    elfmt
    ;

  inherit (lib)
    baseNameOf
    concatStringsSep
    escapeShellArg
    getExe
    makeBinPath
    map
    pipe
    removeAttrs
    ;

  inherit (lib.generators)
    toINIWithGlobalSection
    ;

  inherit (pkgs)
    mdformat
    writeText
    writeShellScript
    ;

  inherit (pkgs.formats)
    json
    toml
    yaml
    ;

  formatters = [
    elfmt
    mdformatWithPlugins
    pkgs.biome
    pkgs.nixfmt
  ];

  mdformatWithPlugins = mdformat.withPlugins (
    ps: with ps; [
      mdformat-frontmatter
      mdformat-gfm
    ]
  );

  plasmaManagerPackages =
    plasma-manager.packages.${system};
in
rec {
  commands = with pkgs; [
    {
      category = "[deployment]";
      name = "deploy";
      package = deploy-rs;
    }
    {
      category = "[ci]";
      name = "hci";
      package = hci;
    }
    {
      category = "[tools]";
      help = "Convert Plasma configuration file to Nix";
      package = plasmaManagerPackages.default;
    }
    {
      category = "[tools]";
      package = git;
    }
    {
      category = "[tools]";
      package = treefmt;
    }
  ];

  files = {
    biome = rec {
      data = {
        "$schema" =
          "https://biomejs.dev/schemas/${pkgs.biome.version}/schema.json";

        assist = {
          enabled = false;
        };

        formatter = {
          indentStyle = "space";
          indentWidth = 2;
          lineEnding = "lf";
          lineWidth = 80;
        };

        css = {
          parser = {
            tailwindDirectives = true;
          };
        };

        javascript = {
          formatter = {
            arrowParentheses = "always";
            expand = "always";
            operatorLinebreak = "before";
            quoteStyle = "single";
            semicolons = "always";
            trailingCommas = "all";
          };
        };

        linter = {
          enabled = false;
        };
      };

      generator =
        data: (json { }).generate (baseNameOf path) data;

      packages = with pkgs; [
        biome
      ];

      path = "biome.json";
    };

    editorconfig = rec {
      data = {
        root = true;

        "*" = {
          charset = "utf-8";
          end_of_line = "lf";
          indent_size = 8;
          indent_style = "tab";
          insert_final_newline = true;
          max_line_length = 70;
          tab_width = 8;
        };

        "*.el" = {
          indent_size = "unset";
          indent_style = "space";
          tab_width = 2;
        };

        "*.{css,cjs,js,jsx,mjs}" = {
          indent_size = 2;
          indent_style = "space";
          max_line_length = 80;
          tab_width = 2;
        };

        "*.md" = {
          indent_size = 2;
          indent_style = "space";
          max_line_length = 80;
          trim_trailing_whitespace = false;
        };

        "*.nix" = {
          indent_style = "space";
          max_line_length = 80;
          tab_width = 2;
        };
      };

      generator =
        data:
        let
          name = baseNameOf path;

          value = {
            globalSection = {
              root = data.root or true;
            };

            sections = removeAttrs data [
              "root"
            ];
          };
        in
        writeText name (toINIWithGlobalSection { } value);

      packages = with pkgs; [
        editorconfig-checker
      ];

      path = ".editorconfig";
    };

    prek = rec {
      data = {
        default_install_hook_types = [
          "pre-commit"
        ];

        repos = [
          {
            hooks = [
              {
                entry = "treefmt --fail-on-change";
                id = "treefmt";
                language = "system";
                name = "treefmt";
                require_serial = true;

                stages = [
                  "pre-commit"
                ];
              }
            ];

            repo = "local";
          }
        ];
      };

      deps = [
        "treefmt"
      ];

      generator =
        data: (toml { }).generate (baseNameOf path) data;

      hook =
        let
          inherit (pkgs)
            git
            prek
            runtimeShell
            writeScript
            ;

          mkInstall = stage: ''
            if hooksDir="$(
              ${getExe git} -C "$PRJ_ROOT" \
                rev-parse --path-format=absolute --git-path hooks \
                2>/dev/null
            )"; then
              mkdir -p "$hooksDir"
              ln -sf "${mkScript stage}" "$hooksDir/${stage}"
            fi
          '';

          mkScript =
            stage:
            writeScript "prek-${stage}" ''
              #!${runtimeShell}
              if [ "''${PREK:-}" = "0" ] || [ "''${LEFTHOOK:-}" = "0" ]; then
                exit 0
              fi

              repoRoot="$(${getExe git} rev-parse --show-toplevel)" || exit 1
              export PATH=${
                makeBinPath (
                  formatters
                  ++ [
                    git
                    pkgs.treefmt
                  ]
                )
              }:"$PATH"

              gitDir="$(
                ${getExe git} -C "$repoRoot" \
                  rev-parse --absolute-git-dir \
                  2>/dev/null || true
              )"

              if [ -n "$gitDir" ]; then
                if [ -e "$gitDir/MERGE_HEAD" ] \
                  || [ -d "$gitDir/rebase-apply" ] \
                  || [ -d "$gitDir/rebase-merge" ]; then
                  exit 0
                fi

                ref="$(
                  ${getExe git} -C "$repoRoot" \
                    symbolic-ref --quiet --short HEAD \
                    2>/dev/null || true
                )"

                if [ "$ref" = "update_flake_lock_action" ]; then
                  exit 0
                fi
              fi

              exec ${getExe prek} -C "$repoRoot" run --stage "${stage}" "$@"
            '';
        in
        pipe data.default_install_hook_types [
          (map mkInstall)
          (concatStringsSep "\n")
        ];

      packages = with pkgs; [
        git
        prek
      ];

      path = "prek.toml";
    };

    sops = rec {
      data =
        let
          azaleoid = "age16dqp5jglesqrl3g683dv7zkahuaq6h3e9w88je70cgd0rhj53edq2a00xm";

          bingshan = "age170frnnagdmfajd686ahxztn7suxn7890jsqeh4fgpugltrnm4cpqmkdd0h";

          camellia = "age194qvjfwdnntwx9200e5ygepx0fppwh8034ljnzvzhc9zfxn9vfyq90m0z0";

          erythron = "age1svqryg3zmt67c6229sfem69hhe8aqup7v82r9req0vmrhd4mk9ks6gh4an";

          magnolia = "age10eqf23zmmhrdhlcxtk47as2e582e7kws35478rwu466ygjzgm56sd9c4at";
        in
        {
          creation_rules = [
            {
              key_groups = [
                {
                  age = [
                    azaleoid
                  ];
                }
              ];

              path_regex = "^src/azaleoid/etc/sops\\.yaml$";
            }
            {
              key_groups = [
                {
                  age = [
                    bingshan
                  ];
                }
              ];

              path_regex = "^src/bingshan/etc/(sops\\.yaml|fonts/.*\\.(otf|ttf)\\.sops|waywallen/.*\\.sops)$";
            }
            {
              key_groups = [
                {
                  age = [
                    camellia
                  ];
                }
              ];

              path_regex = "^src/camellia/etc/sops\\.yaml$";
            }
            {
              key_groups = [
                {
                  age = [
                    erythron
                  ];
                }
              ];

              path_regex = "^src/erythron/etc/sops\\.yaml$";
            }
            {
              key_groups = [
                {
                  age = [
                    magnolia
                  ];
                }
              ];

              path_regex = "^src/magnolia/etc/sops\\.yaml$";
            }
          ];
        };

      generator =
        data: (yaml { }).generate (baseNameOf path) data;

      packages = with pkgs; [
        age
        sops
        ssh-to-age
      ];

      path = ".sops.yaml";
    };

    treefmt = rec {
      data = {
        formatter =
          let
            biomeScript = writeShellScript "format-with-biome" ''
              set -euo pipefail
              config="$(
                ${pkgs.coreutils}/bin/realpath \
                  --relative-to="$PWD" \
                  ${escapeShellArg (
                    toString (files.biome.generator files.biome.data)
                  )}
              )"
              exec ${getExe pkgs.biome} format --write \
                --config-path="$config" "$@"
            '';

            formatWithBiome = includes: {
              inherit includes;

              command = biomeScript;
            };
          in
          {
            css = formatWithBiome [
              "*.css"
            ];

            javascript = formatWithBiome [
              "*.cjs"
              "*.js"
              "*.jsx"
              "*.mjs"
            ];

            emacs-lisp = {
              command = "elfmt";

              includes = [
                "*.el"
              ];
            };

            markdown = {
              command = "mdformat";

              excludes = [
                ".codex/**/*.md"
              ];

              includes = [
                "*.md"
              ];

              options = [
                "--extensions=frontmatter"
                "--extensions=gfm"
                "--number"
                "--wrap=80"
              ];
            };

            nix = {
              command = "nixfmt";

              includes = [
                "*.nix"
              ];

              options = [
                "--width=50"
              ];
            };
          };
      };

      deps = [
        "biome"
      ];

      generator =
        data: (toml { }).generate (baseNameOf path) data;

      packages = formatters ++ [
        pkgs.treefmt
      ];

      path = "treefmt.toml";
    };
  };
}

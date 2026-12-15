{
  bingshan,
  config,
  home,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    concatMapStringsSep
    concatStringsSep
    escapeShellArg
    filesystem
    filter
    getExe
    getExe'
    hasSuffix
    listToAttrs
    map
    mkForce
    nameValuePair
    optionalString
    pipe
    removePrefix
    removeSuffix
    ;

  inherit (pkgs)
    coreutils
    fontconfig
    rsync
    writeShellScript
    ;

  mkAppendRule =
    {
      family,
      fallbacks,
      lang ? null,
      slant ? null,
      weight ? null,
    }:
    let
      langTest = optionalString (lang != null) ''
        <test name="lang" compare="contains">
          <string>${lang}</string>
        </test>
      '';

      slantTest = optionalString (slant != null) ''
        <test${
          optionalString (
            slant ? qual
          ) " qual=\"${slant.qual}\""
        } name="slant" compare="${slant.compare}">
          <const>${slant.value}</const>
        </test>
      '';

      weightTest = optionalString (weight != null) ''
        <test${
          optionalString (
            weight ? qual
          ) " qual=\"${weight.qual}\""
        } name="weight" compare="${weight.compare}">
          <const>${weight.value}</const>
        </test>
      '';

      familyNodes = concatMapStringsSep "\n" (
        name: "      <string>${name}</string>"
      ) fallbacks;
    in
    ''
      <match target="pattern">
        ${langTest}${weightTest}${slantTest}<test name="family" compare="eq">
          <string>${family}</string>
        </test>
        <edit name="family" mode="append" binding="same">
      ${familyNodes}
        </edit>
      </match>
    '';

  mkDeleteGenericFamilyRule = family: ''
    <match target="pattern">
      <test name="family" compare="eq">
        <string>${family}</string>
      </test>
      <edit name="genericfamily" mode="delete"/>
    </match>
  '';

  mkNoObliqueRule = family: ''
    <match target="font">
      <test name="family" compare="eq">
        <string>${family}</string>
      </test>
      <test target="pattern" name="slant" compare="not_eq">
        <const>roman</const>
      </test>
      <edit name="slant" mode="assign">
        <const>oblique</const>
      </edit>
    </match>
  '';

  mkNoEmboldenRule = family: ''
    <match target="font">
      <test name="family" compare="eq">
        <string>${family}</string>
      </test>
      <test target="pattern" name="weight" compare="more_eq">
        <const>bold</const>
      </test>
      <edit name="weight" mode="assign">
        <const>bold</const>
      </edit>
      <edit name="embolden" mode="assign">
        <bool>false</bool>
      </edit>
    </match>
  '';

  # Keep Hangul-free Chinese primaries before Korean fonts, and keep Korean
  # primaries ahead of fonts with partial/full Hangul coverage (Gen*2 JP,
  # LXGW WenKai) so untagged Korean text stays consistent while preserving
  # zh > ja > ko priority for shared Hanzi and punctuation.
  monoRegular = [
    "寒蝉锦书宋Text"
    "LXGW Neo ZhiSong"
    "LXGW Neo ZhiSong Plus"
    "寒蝉锦书明朝JP"
    "KoPubBatang"
    "MaruBuri"
    "GenYoMin2 JP"
    "LXGW WenKai Mono GB"
    "LXGW WenKai Mono"
    "Fusion Kai J"
    "LXGW WenKai Mono KR"
    "Segoe UI Emoji"
  ];

  monoBold = [
    "寒蝉锦书宋"
    "LXGW Neo ZhiSong"
    "LXGW Neo ZhiSong Plus"
    "寒蝉锦书明朝JP"
    "KoPubBatang"
    "MaruBuri"
    "GenYoMin2 JP"
    "LXGW WenKai Mono GB"
    "LXGW WenKai Mono"
    "Fusion Kai J"
    "LXGW WenKai Mono KR"
    "Segoe UI Emoji"
  ];

  monoItalic = [
    "LXGW WenKai Mono GB"
    "LXGW WenKai Mono"
    "Klee"
    "Fusion Kai J"
    "LXGW WenKai Mono KR"
    "LXGW Neo ZhiSong"
    "LXGW Neo ZhiSong Plus"
    "GenYoMin2 JP"
    "MaruBuri"
    "Segoe UI Emoji"
  ];

  sansRegular = [
    "LXGW 975 Hei SC"
    "LXGW Neo XiHei Screen"
    "KoPubDotum"
    "NanumSquare Neo"
    "GenKiGothic2 JP"
    "GenYoGothic2 JP"
    "LXGW Neo XiHei Screen Full"
    "Segoe UI Emoji"
  ];

  sansItalic = [
    "ChillRoundF"
    "LXGW Neo XiHei Screen"
    "조선굴림체"
    "NanumSquare Neo"
    "GenSenRounded2 JP"
    "GenYoGothic2 JP"
    "LXGW Neo XiHei Screen Full"
    "Segoe UI Emoji"
  ];

  serifRegular = [
    "寒蝉锦书宋Text"
    "LXGW Neo ZhiSong"
    "LXGW Neo ZhiSong Plus"
    "寒蝉锦书明朝JP"
    "KoPubBatang"
    "MaruBuri"
    "GenYoMin2 JP"
    "LXGW WenKai GB"
    "LXGW WenKai"
    "Fusion Kai J"
    "Segoe UI Emoji"
  ];

  serifBold = [
    "寒蝉锦书宋"
    "LXGW Neo ZhiSong"
    "LXGW Neo ZhiSong Plus"
    "寒蝉锦书明朝JP"
    "KoPubBatang"
    "MaruBuri"
    "GenYoMin2 JP"
    "LXGW WenKai GB"
    "LXGW WenKai"
    "Fusion Kai J"
    "Segoe UI Emoji"
  ];

  serifItalic = [
    "ChillKai"
    "YuKyokasho Yoko"
    "Fusion Kai J"
    "조선궁서체"
    "MaruBuri"
    "LXGW WenKai GB"
    "LXGW WenKai"
    "LXGW Neo ZhiSong"
    "LXGW Neo ZhiSong Plus"
    "GenYoMin2 JP"
    "Segoe UI Emoji"
  ];

  capsRegular = [
    "寒蝉锦书宋Text"
    "LXGW Neo ZhiSong"
    "LXGW Neo ZhiSong Plus"
    "寒蝉锦书明朝JP"
    "KoPubBatang"
    "MaruBuri"
    "GenYoMin2 JP"
    "Segoe UI Emoji"
  ];

  capsBold = [
    "寒蝉锦书宋"
    "LXGW Neo ZhiSong"
    "LXGW Neo ZhiSong Plus"
    "寒蝉锦书明朝JP"
    "KoPubBatang"
    "MaruBuri"
    "GenYoMin2 JP"
    "Segoe UI Emoji"
  ];

  # Match roman/regular defaults even when callers omit `slant' or
  # `weight' from the Fontconfig pattern (before FcDefaultSubstitute).
  romanSlant = {
    compare = "eq";
    qual = "all";
    value = "roman";
  };

  italicSlant = {
    compare = "not_eq";
    value = "roman";
  };

  regularWeight = {
    compare = "less";
    qual = "all";
    value = "demibold";
  };

  boldWeight = {
    compare = "more_eq";
    value = "demibold";
  };

  # Clear inferred `genericfamily' once our primary families are in the
  # pattern so Fontconfig 2.18+ does not rank `genericfamily'-tagged
  # system CJK fonts (such as MS Gothic) ahead of our CJK fallbacks.
  primaryFamilies = [
    "Concourse 4"
    "Equity A"
    "Triplicate A Code"
    "Triplicate A Code Caps"
  ];

  patternRules = [
    # Monospace: Triplicate A Code
    {
      fallbacks = monoRegular;
      family = "Triplicate A Code";
      slant = romanSlant;
      weight = regularWeight;
    }
    {
      fallbacks = [
        "寒蝉锦书明朝JP"
        "GenYoMin2 JP"
        "Fusion Kai J"
      ];

      family = "Triplicate A Code";
      lang = "ja";
      slant = romanSlant;
      weight = regularWeight;
    }
    {
      fallbacks = [
        "KoPubBatang"
        "MaruBuri"
        "LXGW WenKai Mono KR"
      ];

      family = "Triplicate A Code";
      lang = "ko";
      slant = romanSlant;
      weight = regularWeight;
    }
    {
      fallbacks = monoBold;
      family = "Triplicate A Code";
      slant = romanSlant;
      weight = boldWeight;
    }
    {
      fallbacks = [
        "寒蝉锦书明朝JP"
        "GenYoMin2 JP"
        "Fusion Kai J"
      ];

      family = "Triplicate A Code";
      lang = "ja";
      slant = romanSlant;
      weight = boldWeight;
    }
    {
      fallbacks = [
        "KoPubBatang"
        "MaruBuri"
        "LXGW WenKai Mono KR"
      ];

      family = "Triplicate A Code";
      lang = "ko";
      slant = romanSlant;
      weight = boldWeight;
    }
    {
      fallbacks = monoItalic;
      family = "Triplicate A Code";
      slant = italicSlant;
    }
    {
      fallbacks = [
        "Klee"
        "Fusion Kai J"
        "GenYoMin2 JP"
      ];

      family = "Triplicate A Code";
      lang = "ja";
      slant = italicSlant;
    }
    {
      fallbacks = [
        "LXGW WenKai Mono KR"
        "MaruBuri"
      ];

      family = "Triplicate A Code";
      lang = "ko";
      slant = italicSlant;
    }

    # Sans: Concourse 4
    {
      fallbacks = sansRegular;
      family = "Concourse 4";
      slant = romanSlant;
    }
    {
      fallbacks = [
        "GenKiGothic2 JP"
        "GenYoGothic2 JP"
      ];

      family = "Concourse 4";
      lang = "ja";
      slant = romanSlant;
    }
    {
      fallbacks = [
        "KoPubDotum"
        "NanumSquare Neo"
      ];

      family = "Concourse 4";
      lang = "ko";
      slant = romanSlant;
    }
    {
      fallbacks = sansItalic;
      family = "Concourse 4";
      slant = italicSlant;
    }
    {
      fallbacks = [
        "GenSenRounded2 JP"
        "GenYoGothic2 JP"
      ];

      family = "Concourse 4";
      lang = "ja";
      slant = italicSlant;
    }
    {
      fallbacks = [
        "조선굴림체"
        "NanumSquare Neo"
      ];

      family = "Concourse 4";
      lang = "ko";
      slant = italicSlant;
    }

    # Serif: Equity A
    {
      fallbacks = serifRegular;
      family = "Equity A";
      slant = romanSlant;
      weight = regularWeight;
    }
    {
      fallbacks = [
        "寒蝉锦书明朝JP"
        "GenYoMin2 JP"
        "Fusion Kai J"
      ];

      family = "Equity A";
      lang = "ja";
      slant = romanSlant;
      weight = regularWeight;
    }
    {
      fallbacks = [
        "KoPubBatang"
        "MaruBuri"
      ];

      family = "Equity A";
      lang = "ko";
      slant = romanSlant;
      weight = regularWeight;
    }
    {
      fallbacks = serifBold;
      family = "Equity A";
      slant = romanSlant;
      weight = boldWeight;
    }
    {
      fallbacks = [
        "寒蝉锦书明朝JP"
        "GenYoMin2 JP"
        "Fusion Kai J"
      ];

      family = "Equity A";
      lang = "ja";
      slant = romanSlant;
      weight = boldWeight;
    }
    {
      fallbacks = [
        "KoPubBatang"
        "MaruBuri"
      ];

      family = "Equity A";
      lang = "ko";
      slant = romanSlant;
      weight = boldWeight;
    }
    {
      fallbacks = serifItalic;
      family = "Equity A";
      slant = italicSlant;
    }
    {
      fallbacks = [
        "YuKyokasho Yoko"
        "Fusion Kai J"
        "GenYoMin2 JP"
      ];

      family = "Equity A";
      lang = "ja";
      slant = italicSlant;
    }
    {
      fallbacks = [
        "조선궁서체"
        "MaruBuri"
      ];

      family = "Equity A";
      lang = "ko";
      slant = italicSlant;
    }

    # Caps: Triplicate A Code Caps (upright across all slants)
    {
      fallbacks = capsRegular;
      family = "Triplicate A Code Caps";
      weight = regularWeight;
    }
    {
      fallbacks = [
        "寒蝉锦书明朝JP"
        "GenYoMin2 JP"
      ];

      family = "Triplicate A Code Caps";
      lang = "ja";
      weight = regularWeight;
    }
    {
      fallbacks = [
        "KoPubBatang"
        "MaruBuri"
      ];

      family = "Triplicate A Code Caps";
      lang = "ko";
      weight = regularWeight;
    }
    {
      fallbacks = capsBold;
      family = "Triplicate A Code Caps";
      weight = boldWeight;
    }
    {
      fallbacks = [
        "寒蝉锦书明朝JP"
        "GenYoMin2 JP"
      ];

      family = "Triplicate A Code Caps";
      lang = "ja";
      weight = boldWeight;
    }
    {
      fallbacks = [
        "KoPubBatang"
        "MaruBuri"
      ];

      family = "Triplicate A Code Caps";
      lang = "ko";
      weight = boldWeight;
    }
  ];

  # Prevent 90-synthetic.conf (loaded after 50-user.conf) from applying
  # artificial oblique shear to upright CJK faces and Triplicate A Code Caps.
  noObliqueFamilies = [
    "ChillKai"
    "ChillRoundF"
    "Fusion Kai J"
    "GenKiGothic2 JP"
    "GenSenRounded2 JP"
    "GenYoGothic2 JP"
    "GenYoMin2 JP"
    "Klee"
    "KoPubBatang"
    "KoPubDotum"
    "LXGW 975 Hei SC"
    "LXGW Neo XiHei Screen"
    "LXGW Neo XiHei Screen Full"
    "LXGW Neo ZhiSong"
    "LXGW Neo ZhiSong Plus"
    "LXGW WenKai"
    "LXGW WenKai GB"
    "LXGW WenKai Mono"
    "LXGW WenKai Mono GB"
    "LXGW WenKai Mono KR"
    "MaruBuri"
    "NanumSquare Neo"
    "Triplicate A Code Caps"
    "YuKyokasho Yoko"
    "寒蝉锦书明朝JP"
    "寒蝉锦书宋"
    "寒蝉锦书宋Text"
    "조선궁서체"
    "조선굴림체"
  ];

  # Keep italic/bold-italic calligraphy and rounded faces at their natural
  # Regular or Medium weights instead of synthetic emboldening.
  noEmboldenFamilies = [
    "ChillKai"
    "LXGW WenKai"
    "LXGW WenKai GB"
    "LXGW WenKai Mono"
    "LXGW WenKai Mono GB"
    "LXGW WenKai Mono KR"
    "조선궁서체"
    "조선굴림체"
  ];

  cjkFamiliesXml = concatStringsSep "\n" (
    [
      ''
        <?xml version="1.0"?>
        <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
        <fontconfig>
          <description>Configure CJK fallbacks and upright emphasis rules</description>
      ''
    ]
    ++ map mkDeleteGenericFamilyRule primaryFamilies
    ++ map mkAppendRule patternRules
    ++ map mkNoObliqueRule noObliqueFamilies
    ++ map mkNoEmboldenRule noEmboldenFamilies
    ++ [
      "</fontconfig>"
    ]
  );

  # Copy decrypted MBType fonts onto persistent disk so graphical sessions
  # never read dangling tmpfs symlinks before sops-nix finishes at login.
  syncMbtypeFonts = writeShellScript "sync-mbtype-fonts" ''
    set -euo pipefail

    src=${escapeShellArg "${config.sops.defaultSymlinkPath}/fonts/MBType"}
    dst=${escapeShellArg "${config.xdg.dataHome}/fonts/MBType"}

    ${getExe' coreutils "mkdir"} -p "$dst"

    changes=$(
      ${getExe rsync} \
        --checksum \
        --chmod=D755,F644 \
        --copy-links \
        --delete \
        --itemize-changes \
        --recursive \
        "$src/" "$dst/"
    )

    if [ -n "$changes" ]; then
      ${getExe' fontconfig "fc-cache"} -f "$dst"
    fi
  '';
in
{
  imports = [
    bingshan.profiles.sops
    home.profiles.fonts
  ];

  fonts = {
    fontconfig = {
      configFile = {
        cjk-families = {
          enable = true;
          priority = 60;
          text = cjkFamiliesXml;
        };

        metric-unaliases = {
          enable = true;
          priority = 30;

          text = ''
            <?xml version="1.0"?>
            <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
            <fontconfig>
              <description>Unset substitutions for similar/metric-compatible families</description>

              <alias binding="same">
                <family>Helvetica</family>
                <accept>
                  <family>Arial</family>
                </accept>
              </alias>
              <alias binding="same">
                <family>Times</family>
                <accept>
                  <family>Times New Roman</family>
                </accept>
              </alias>
              <alias binding="same">
                <family>Courier</family>
                <accept>
                  <family>Courier New</family>
                </accept>
              </alias>

            </fontconfig>
          '';
        };
      };

      defaultFonts = {
        emoji = [
          "Segoe UI Emoji"
        ];

        monospace = [
          "Triplicate A Code"
          "Segoe UI Emoji"
        ];

        sansSerif = [
          "Concourse 4"
          "Segoe UI Emoji"
        ];

        serif = [
          "Equity A"
          "Segoe UI Emoji"
        ];
      };

      subpixelRendering = mkForce "rgb";
    };
  };

  home = {
    packages = with pkgs; [
      applePackages.klee
      applePackages.yu-kyokasho
      buttaiwanPackages.genkigothic2-jp
      buttaiwanPackages.gensenrounded2-jp
      buttaiwanPackages.genyogothic2-jp
      buttaiwanPackages.genyomin2-jp
      cascadia-code
      chilltypePackages.chill-jinshu-mincho-jp
      chilltypePackages.chill-jinshu-song
      chilltypePackages.chill-kai
      chilltypePackages.chill-round-f
      chosunPackages.chosun-gulim
      chosunPackages.chosun-gungseo
      kopusPackages.kopub-batang
      kopusPackages.kopub-dotum
      lxgwPackages."975-hei-sc"
      lxgwPackages.fusionkai-j
      lxgwPackages.neo-zhisong
      lxgwPackages.neoxihei-screen
      lxgwPackages.wenkai
      lxgwPackages.wenkai-gb
      lxgwPackages.wenkai-kr
      microsoftPackages.arial
      microsoftPackages.bahnschrift
      microsoftPackages.calibri
      microsoftPackages.cambria
      microsoftPackages.cambria-math
      microsoftPackages.candara
      microsoftPackages.comic-sans-ms
      microsoftPackages.consolas
      microsoftPackages.constantia
      microsoftPackages.corbel
      microsoftPackages.courier-new
      microsoftPackages.dengxian
      microsoftPackages.ebrima
      microsoftPackages.fangsong
      microsoftPackages.franklin-gothic-medium
      microsoftPackages.gabriola
      microsoftPackages.gadugi
      microsoftPackages.georgia
      microsoftPackages.impact
      microsoftPackages.ink-free
      microsoftPackages.javanese-text
      microsoftPackages.kaiti
      microsoftPackages.leelawadee-ui
      microsoftPackages.lucida-console
      microsoftPackages.lucida-sans-unicode
      microsoftPackages.malgun-gothic
      microsoftPackages.marlett
      microsoftPackages.microsoft-himalaya
      microsoftPackages.microsoft-jhenghei
      microsoftPackages.microsoft-new-tai-lue
      microsoftPackages.microsoft-phagspa
      microsoftPackages.microsoft-sans-serif
      microsoftPackages.microsoft-tai-le
      microsoftPackages.microsoft-yahei
      microsoftPackages.microsoft-yi-baiti
      microsoftPackages.mingliu
      microsoftPackages.mongolian-baiti
      microsoftPackages.ms-gothic
      microsoftPackages.mv-boli
      microsoftPackages.myanmar-text
      microsoftPackages.nirmala
      microsoftPackages.palatino-linotype
      microsoftPackages.sans-serif-collection
      microsoftPackages.segoe-icons
      microsoftPackages.segoe-print
      microsoftPackages.segoe-script
      microsoftPackages.segoe-ui
      microsoftPackages.segoe-ui-symbols
      microsoftPackages.segoe-ui-variable
      microsoftPackages.simhei
      microsoftPackages.simsun
      microsoftPackages.sitka
      microsoftPackages.sylfaen
      microsoftPackages.symbol
      microsoftPackages.tahoma
      microsoftPackages.times-new-roman
      microsoftPackages.trebuchet-ms
      microsoftPackages.verdana
      microsoftPackages.webdings
      microsoftPackages.wingdings
      microsoftPackages.yu-gothic
      naverPackages.maru-buri
      naverPackages.nanum-square-neo
    ];

    sessionVariables = {
      FREETYPE_PROPERTIES = "truetype:interpreter-version=40";
    };
  };

  sops = {
    secrets =
      let
        directory = bingshan.etc.fonts.MBType.__path;
      in
      pipe directory [
        filesystem.listFilesRecursive
        (filter (
          file: hasSuffix ".otf.sops" (toString file)
        ))
        (map (
          file:
          let
            filename = pipe (toString file) [
              (removePrefix "${toString directory}/")
              (removeSuffix ".sops")
            ];
          in
          nameValuePair "fonts/MBType/${filename}" {
            format = "binary";
            # Keep spaces in filenames below a directory store path.
            sopsFile = "${directory}/${filename}.sops";
          }
        ))
        listToAttrs
      ];
  };

  systemd = {
    user = {
      services = {
        sops-nix = {
          Service = {
            ExecStartPost = "${syncMbtypeFonts}";
          };
        };
      };
    };
  };
}

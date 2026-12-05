{
  camellia,
  config,
  pkgs,
  system,
  ...
}:
let
  inherit (config.sops)
    secrets
    ;

  previewsBucket = "chinese-fonts-overlay-previews";
  webfontsBucket = "chinese-fonts-overlay-webfonts";
in
{
  imports = [
    camellia.profiles.sops
    system.modules.garage
    system.profiles.garage
  ];

  services = {
    garage = {
      environmentFile = pkgs.writeText "garage.env" ''
        GARAGE_RPC_SECRET_FILE=${
          secrets."garage/rpc-secret".path
        }
      '';

      provision = {
        buckets = {
          ${previewsBucket} = {
            keys = {
              previews-writer = true;
            };

            maximumSize = 10737418240;
            websiteAccess = true;
          };

          ${webfontsBucket} = {
            keys = {
              webfonts-reader = false;
              webfonts-writer = true;
            };

            maximumSize = 1073741824;
            websiteAccess = true;
          };

          nextcloud = {
            keys = {
              nextcloud = true;
            };
          };
        };

        capacity = 53687091200;
        enable = true;

        keys = {
          nextcloud = {
            id = "GK74f5107bc2ede82b9f049e23";
            secretFile =
              secrets."nextcloud/s3-secret-key".path;
          };

          previews-writer = {
            id = "GKaa3afd6a425450c529e726e4";
            secretFile =
              secrets."garage/previews-writer".path;
          };

          webfonts-reader = {
            id = "GKeb46e862f6527c06f15e2c84";
            secretFile =
              secrets."garage/webfonts-reader".path;
          };

          webfonts-writer = {
            id = "GK25386caffcf8f3e51f8505cf";
            secretFile =
              secrets."garage/webfonts-writer".path;
          };
        };

        rpcSecretFile = secrets."garage/rpc-secret".path;
        zone = "camellia";
      };
    };
  };

  sops = {
    secrets = {
      "garage/previews-writer" = {
        restartUnits = [
          "garage-configure.service"
        ];
      };

      "garage/rpc-secret" = {
        owner = "garage";

        restartUnits = [
          "garage.service"
          "garage-configure.service"
        ];
      };

      "garage/webfonts-reader" = {
        restartUnits = [
          "garage-configure.service"
        ];
      };

      "garage/webfonts-writer" = {
        restartUnits = [
          "garage-configure.service"
        ];
      };
    };
  };

  systemd = {
    services = {
      garage-configure = {
        before = [
          "nextcloud-setup.service"
        ];
      };

      garage-upload-cleanup = {
        after = [
          "garage-configure.service"
        ];

        requires = [
          "garage.service"
        ];

        script = ''
          for bucket in ${previewsBucket} ${webfontsBucket}; do
            ${config.services.garage.package}/bin/garage \
              --rpc-secret-file "$CREDENTIALS_DIRECTORY/rpc-secret" \
              bucket cleanup-incomplete-uploads --older-than 1d "$bucket"
          done
        '';

        serviceConfig = {
          Group = "garage";

          LoadCredential = [
            "rpc-secret:${secrets."garage/rpc-secret".path}"
          ];

          Type = "oneshot";
          User = "garage";
        };
      };
    };

    timers = {
      garage-upload-cleanup = {
        timerConfig = {
          OnCalendar = "daily";
          Persistent = true;
          RandomizedDelaySec = "15m";
        };

        wantedBy = [
          "timers.target"
        ];
      };
    };
  };
}

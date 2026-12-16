{
  camellia,
  config,
  lib,
  system,
  ...
}:
let
  inherit (config.sops)
    secrets
    ;

  inherit (lib)
    toJSON
    ;

  matrixHost = "matrix.bingshan.org";
  serverName = "bingshan.org";

  wellKnownClient = toJSON {
    "m.homeserver" = {
      base_url = "https://${matrixHost}";
    };
  };

  wellKnownServer = toJSON {
    "m.server" = "${matrixHost}:443";
  };
in
{
  imports = [
    camellia.profiles.sops
    system.profiles.nginx
    system.profiles.tuwunel
  ];

  networking = {
    firewall = {
      allowedTCPPorts = [
        443
      ];
    };
  };

  services = {
    matrix-tuwunel = {
      environmentFile =
        secrets."matrix/registration-env".path;

      settings = {
        global = {
          allow_federation = true;
          allow_registration = true;

          cache = {
            # Keep RocksDB caches conservative on a shared 4 GiB host.
            capacity_modifier = 0.5;
          };

          http = {
            ip_source = "rightmost_x_forwarded_for";
          };

          max_request_size = 52428800;
          server_name = serverName;

          trusted_servers = [
            "matrix.org"
          ];

          well_known = {
            client = "https://${matrixHost}";
            server = "${matrixHost}:443";
          };
        };
      };
    };

    nginx = {
      virtualHosts = {
        ${matrixHost} = {
          enableACME = true;
          forceSSL = true;

          locations = {
            "/" = {
              return = "404";
            };

            "^~ /.well-known/matrix/" = {
              proxyPass = "http://127.0.0.1:6167";
            };

            "^~ /_matrix/" = {
              extraConfig = ''
                client_max_body_size 50m;
                proxy_read_timeout 300s;
                proxy_send_timeout 300s;
              '';

              proxyPass = "http://127.0.0.1:6167";
            };
          };
        };

        ${serverName} = {
          enableACME = true;
          forceSSL = true;

          locations = {
            "/" = {
              return = "404";
            };

            "= /.well-known/matrix/client" = {
              extraConfig = ''
                default_type application/json;
                add_header Access-Control-Allow-Origin "*" always;
                return 200 '${wellKnownClient}';
              '';
            };

            "= /.well-known/matrix/server" = {
              extraConfig = ''
                default_type application/json;
                return 200 '${wellKnownServer}';
              '';
            };
          };
        };
      };
    };
  };

  sops = {
    secrets = {
      "matrix/registration-env" = {
        restartUnits = [
          "tuwunel.service"
        ];
      };
    };
  };
}

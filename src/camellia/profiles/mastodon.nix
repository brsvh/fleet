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

  cfg = config.services.mastodon;
  localDomain = "bingshan.org";
  webDomain = "mastodon.bingshan.org";

  mastodonRestartUnits = [
    "mastodon-sidekiq-all.service"
    "mastodon-streaming-1.service"
    "mastodon-web.service"
  ];

  mastodonSecret = {
    owner = cfg.user;
    restartUnits = mastodonRestartUnits;
  };

  vapidPublicKey = "BJk4WGEx5ya7GMH08HCxj-x6px43IXlnIS3KISFj14Ds6mBneG4zkqZB1voDeWwJwS-ggPAyhv-q4LVWAgcXSHs=";
in
{
  imports = [
    camellia.profiles.mailserver
    camellia.profiles.sops
    system.profiles.mastodon
    system.profiles.nginx
  ];

  networking = {
    firewall = {
      allowedTCPPorts = [
        443
      ];
    };
  };

  services = {
    mastodon = {
      inherit
        localDomain
        ;

      activeRecordEncryptionDeterministicKeyFile =
        secrets."mastodon/active-record-encryption-deterministic-key".path;
      activeRecordEncryptionKeyDerivationSaltFile =
        secrets."mastodon/active-record-encryption-key-derivation-salt".path;
      activeRecordEncryptionPrimaryKeyFile =
        secrets."mastodon/active-record-encryption-primary-key".path;

      extraConfig = {
        SINGLE_USER_MODE = "true";
        SMTP_AUTH_METHOD = "plain";
        # Port 465 uses implicit TLS, which is mutually exclusive with STARTTLS.
        SMTP_ENABLE_STARTTLS_AUTO = "false";
        SMTP_OPENSSL_VERIFY_MODE = "peer";
        SMTP_TLS = "true";
        WEB_DOMAIN = webDomain;
      };

      secretKeyBaseFile =
        secrets."mastodon/secret-key-base".path;
      sidekiqThreads = 5;

      smtp = {
        authenticate = true;
        fromAddress = "Mastodon <mastodon@bingshan.org>";
        host = "mail.bingshan.org";
        passwordFile =
          secrets."mastodon@bingshan.org".path;
        port = 465;
        user = "mastodon@bingshan.org";
      };

      streamingProcesses = 1;
      vapidPrivateKeyFile =
        secrets."mastodon/vapid-private-key".path;
      vapidPublicKeyFile = "${pkgs.writeText "mastodon-vapid-public-key" vapidPublicKey}";
      webProcesses = 1;
      webThreads = 5;
    };

    nginx = {
      upstreams = {
        mastodon-streaming = {
          extraConfig = ''
            least_conn;
          '';

          servers = {
            "unix:/run/mastodon-streaming/streaming-1.socket" =
              { };
          };
        };
      };

      virtualHosts = {
        ${localDomain} = {
          enableACME = true;
          forceSSL = true;

          locations = {
            "= /.well-known/host-meta" = {
              return = "301 https://${webDomain}$request_uri";
            };

            "= /.well-known/nodeinfo" = {
              return = "301 https://${webDomain}$request_uri";
            };

            "= /.well-known/webfinger" = {
              return = "301 https://${webDomain}$request_uri";
            };
          };
        };

        ${webDomain} = {
          enableACME = true;
          forceSSL = true;

          extraConfig = ''
            client_max_body_size 99m;
            proxy_read_timeout 120s;
          '';

          locations = {
            "/" = {
              tryFiles = "$uri @mastodon";
            };

            "@mastodon" = {
              extraConfig = ''
                proxy_set_header Forwarded "";
                proxy_set_header Proxy "";
                proxy_pass_header Server;
                proxy_buffering on;
                proxy_redirect off;
                tcp_nodelay on;
              '';

              proxyPass = "http://unix:/run/mastodon-web/web.socket";
              proxyWebsockets = true;
            };

            "^~ /api/v1/streaming" = {
              extraConfig = ''
                proxy_set_header Forwarded "";
                proxy_set_header Proxy "";
                proxy_buffering off;
                proxy_redirect off;
                tcp_nodelay on;
              '';

              proxyPass = "http://mastodon-streaming";
              proxyWebsockets = true;
            };

            "^~ /system/" = {
              alias = "/var/lib/mastodon/public-system/";

              extraConfig = ''
                add_header Cache-Control "public, max-age=2419200, immutable";
                add_header X-Content-Type-Options nosniff;
                add_header Content-Security-Policy "default-src 'none'; form-action 'none'";
              '';
            };

            "~ ^/(?:assets|avatars|emoji|headers|ocr|packs|sounds)/" =
              {
                extraConfig = ''
                  add_header Cache-Control "public, max-age=2419200, must-revalidate";
                '';
              };
          };

          root = "${cfg.package}/public/";
        };
      };
    };
  };

  sops = {
    secrets = {
      "mastodon/active-record-encryption-deterministic-key" =
        mastodonSecret;
      "mastodon/active-record-encryption-key-derivation-salt" =
        mastodonSecret;
      "mastodon/active-record-encryption-primary-key" =
        mastodonSecret;
      "mastodon/secret-key-base" = mastodonSecret;
      "mastodon/vapid-private-key" = mastodonSecret;
      "mastodon@bingshan.org" = mastodonSecret;
    };
  };

  systemd = {
    services = {
      mastodon-init-dirs = {
        after = [
          "sops-install-secrets.service"
        ];
      };
    };
  };

  users = {
    groups = {
      # Grant nginx access to Mastodon's 0750 runtime sockets when configureNginx is false.
      ${cfg.group} = {
        members = [
          config.services.nginx.user
        ];
      };
    };
  };
}

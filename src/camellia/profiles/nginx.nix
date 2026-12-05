{
  system,
  ...
}:
let
  archiveRoot = "/srv/archive";
  archivePublicRoot = "${archiveRoot}/public";
in
{
  imports = [
    system.profiles.nginx
  ];

  networking = {
    firewall = {
      allowedTCPPorts = [
        80
      ];
    };
  };

  services = {
    nginx = {
      recommendedBrotliSettings = true;
      recommendedGzipSettings = true;

      virtualHosts = {
        "archive.bingshan.org" = {
          enableACME = true;
          forceSSL = true;

          locations = {
            "/" = {
              extraConfig = ''
                autoindex on;
                disable_symlinks on;
                limit_except GET { deny all; }
              '';
            };
          };

          root = archivePublicRoot;
        };

        "assets.bingshan.org" = {
          enableACME = true;
          forceSSL = true;

          locations = {
            "/" = {
              return = "404";
            };

            "~ \"^/chinese-fonts-overlay/assets/((?:[a-z0-9_-]+\\.[0-9a-f]{16}\\.(?:css|js|ttf|woff2|svg|pdf)|hoot/[0-9a-f]{16}/(?:reflect\\.js|reflect\\.wasm|wtf8\\.wasm|main\\.wasm)|packages/[0-9a-f]{64}\\.json))$\"" =
              {
                extraConfig = ''
                  set $asset_object $1;
                  limit_except GET HEAD { deny all; }
                  if ($request_uri !~ "^/chinese-fonts-overlay/assets/(?:[a-z0-9_-]+\.[0-9a-f]{16}\.(?:css|js|ttf|woff2|svg|pdf)|hoot/[0-9a-f]{16}/(?:reflect\.js|reflect\.wasm|wtf8\.wasm|main\.wasm)|packages/[0-9a-f]{64}\.json)$") {
                    return 404;
                  }
                  proxy_pass http://127.0.0.1:3902/public/$asset_object;
                  proxy_http_version 1.1;
                  proxy_set_header Host chinese-fonts-overlay-webfonts.web.garage.internal;
                  proxy_set_header Connection "";
                  proxy_read_timeout 60s;
                  brotli_types
                    application/json
                    application/wasm
                    font/ttf
                    image/svg+xml
                    text/css
                    text/javascript;
                  gzip_proxied any;
                  gzip_types
                    application/json
                    application/wasm
                    font/ttf
                    image/svg+xml
                    text/css
                    text/javascript;
                  proxy_hide_header Access-Control-Allow-Origin;
                  proxy_hide_header Cache-Control;
                  add_header Cache-Control "public, max-age=31536000, immutable";
                  add_header Access-Control-Allow-Origin "https://brsvh.org" always;
                  add_header X-Content-Type-Options "nosniff" always;
                  add_header Cross-Origin-Resource-Policy "cross-origin" always;
                '';
              };

            "~ \"^/chinese-fonts-overlay/images/([0-9a-f]{64}\\.webp)$\"" =
              {
                extraConfig = ''
                  set $preview_object $1;
                  limit_except GET HEAD { deny all; }
                  if ($request_uri !~ "^/chinese-fonts-overlay/images/[0-9a-f]{64}\.webp(?:\?retry=[0-9]+)?$") {
                    return 404;
                  }
                  proxy_pass http://127.0.0.1:3902/$preview_object;
                  proxy_http_version 1.1;
                  proxy_set_header Host chinese-fonts-overlay-previews.web.garage.internal;
                  proxy_set_header Connection "";
                  proxy_read_timeout 60s;
                  add_header Cache-Control "public, max-age=31536000, immutable";
                  add_header X-Content-Type-Options "nosniff" always;
                  add_header Cross-Origin-Resource-Policy "cross-origin" always;
                '';
              };
          };

          serverAliases = [
            "assets.brsvh.org"
          ];
        };

        "s3.bingshan.org" = {
          enableACME = true;
          forceSSL = true;

          locations = {
            "/" = {
              return = "404";
            };

            "~ ^/chinese-fonts-overlay-(?:previews|webfonts)(?:/|$)" =
              {
                extraConfig = ''
                  if ($request_uri !~ "^/chinese-fonts-overlay-(?:previews|webfonts)(?:/|\?|$)") {
                    return 404;
                  }
                  client_max_body_size 1000m;
                  client_body_timeout 300s;
                  proxy_pass http://127.0.0.1:3900;
                  proxy_http_version 1.1;
                  proxy_set_header Host $host;
                  proxy_set_header Connection "";
                  proxy_request_buffering off;
                  proxy_buffering off;
                  proxy_max_temp_file_size 0;
                  proxy_read_timeout 300s;
                  proxy_send_timeout 300s;
                '';
              };
          };
        };
      };
    };
  };

  systemd = {
    tmpfiles = {
      rules = [
        # OpenSSH requires the chroot itself to be owned by root.
        "d ${archiveRoot} 0755 root root -"
        "d ${archivePublicRoot} 0755 archive archive -"
      ];
    };
  };
}

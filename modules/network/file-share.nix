{ config, ... }:
let
  inherit (config) user;
  nixos = config.nixos.modules;
  tunnelId = "e5cf891c-e4a0-49cd-882a-d1a35a09fc05";
  port = 8080;
in
{
  nixos.modules.file-share =
    { config, ... }:
    {
      imports = [ nixos.cloudflared ];

      sops = {
        secrets = {
          cloudflared-credentials.sopsFile = ../../secrets/${config.networking.hostName}.yaml;
          file-share-password-hash.sopsFile = ../../secrets/${config.networking.hostName}.yaml;
          file-share-username.sopsFile = ../../secrets/${config.networking.hostName}.yaml;
        };

        templates."caddy.env" = {
          content = ''
            FILE_SHARE_USER=${config.sops.placeholder.file-share-username}
            FILE_SHARE_HASH=${config.sops.placeholder.file-share-password-hash}
          '';

          reloadUnits = [ "caddy.service" ];
        };
      };

      services.cloudflared.tunnels.${tunnelId} = {
        credentialsFile = config.sops.secrets.cloudflared-credentials.path;
        default = "http://127.0.0.1:${toString port}";
      };

      services.caddy = {
        enable = true;
        environmentFile = config.sops.templates."caddy.env".path;

        virtualHosts.":${toString port}".extraConfig = ''
          bind 127.0.0.1
          basic_auth {
            {$FILE_SHARE_USER} {$FILE_SHARE_HASH}
          }
          root * /srv/sync
          file_server browse
        '';
      };

      systemd.services.caddy.serviceConfig = {
        # Mounted before privileges drop, so Caddy needs no way into the 0700 home.
        BindReadOnlyPaths = [
          "${config.users.users.${config.user.username}.home}/${user.dirs.sync}:/srv/sync"
        ];
        CapabilityBoundingSet = "";
        PrivateUsers = true;
        ProtectSystem = "strict";
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
          "AF_UNIX"
        ];
        SystemCallFilter = [ "@system-service" ];
      };
    };
}

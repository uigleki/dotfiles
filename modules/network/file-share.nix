{ config, ... }:
let
  inherit (config) user;
  tunnel = "e5cf891c-e4a0-49cd-882a-d1a35a09fc05";
  port = 8080;
in
{
  nixos.modules.file-share =
    { config, ... }:
    {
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

      services.cloudflared = {
        enable = true;

        tunnels.${tunnel} = {
          credentialsFile = config.sops.secrets.cloudflared-credentials.path;
          default = "http://127.0.0.1:${toString port}";
        };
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

      systemd.services."cloudflared-tunnel-${tunnel}".serviceConfig = {
        CapabilityBoundingSet = "";
        LockPersonality = true;
        MemoryDenyWriteExecute = true;
        PrivateDevices = true;
        PrivateUsers = true;
        ProtectClock = true;
        ProtectControlGroups = true;
        ProtectHome = true;
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectProc = "invisible";
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
          "AF_NETLINK"
          "AF_UNIX"
        ];
        RestrictNamespaces = true;
        RestrictRealtime = true;
        SystemCallArchitectures = "native";
        SystemCallFilter = [ "@system-service" ];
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

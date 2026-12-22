{ config, ... }:
let
  inherit (config) user;
  nixos = config.nixos.modules;
  tunnelId = "e5cf891c-e4a0-49cd-882a-d1a35a09fc05";
in
{
  nixos.modules.file-share =
    { config, ... }:
    let
      inherit (config.users.users.${config.user.username}) home;
    in
    {
      imports = [ nixos.cloudflared ];

      sops = {
        secrets = {
          file-share-password-hash.sopsFile = ../../secrets/${config.networking.hostName}.yaml;
          file-share-tunnel-credentials.sopsFile = ../../secrets/${config.networking.hostName}.yaml;
          file-share-username.sopsFile = ../../secrets/${config.networking.hostName}.yaml;
        };

        templates."dufs.env" = {
          # The password hash must be SHA-512 crypt
          content = ''
            DUFS_AUTH=${config.sops.placeholder.file-share-username}:${config.sops.placeholder.file-share-password-hash}@/:ro
          '';

          restartUnits = [ "dufs.service" ];
        };
      };

      services = {
        cloudflared.tunnels.${tunnelId} = {
          credentialsFile = config.sops.secrets.file-share-tunnel-credentials.path;
          default = "http://127.0.0.1:${toString config.services.dufs.port}";
        };

        dufs = {
          enable = true;
          environmentFile = config.sops.templates."dufs.env".path;

          settings = {
            allow-archive = true;
            allow-search = true;
            compress = "none";
            hidden = [ ".syncthing.*" ];
            log-format = ''$log_level - $http_cf_connecting_ip $remote_user "$request" $status'';
          };
        };
      };

      systemd.services.dufs.serviceConfig = {
        # The home is 0700, so dufs cannot read Sync directly
        BindReadOnlyPaths = [ "${home}/${user.dirs.sync}:${config.services.dufs.servePath}" ];
        PrivateUsers = true;
        ProtectHome = true;
        ProtectProc = "invisible";
        SystemCallArchitectures = "native";
        SystemCallFilter = [ "@system-service" ];
      };
    };
}

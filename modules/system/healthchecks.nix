{
  nixos.modules.server =
    { config, pkgs, ... }:
    {
      sops.secrets.healthcheck-url.sopsFile = ../../secrets/${config.networking.hostName}.yaml;

      systemd = {
        services.healthcheck = {
          description = "Report failed units and low disk space to Healthchecks";
          after = [ "network-online.target" ];
          wants = [ "network-online.target" ];
          path = [ pkgs.curl ];

          serviceConfig = {
            DynamicUser = true;
            LoadCredential = "url:${config.sops.secrets.healthcheck-url.path}";
            Type = "oneshot";
          };

          script = ''
            problems=$(
              systemctl --failed --plain --no-legend | cut --delimiter=' ' --fields=1

              avail=$(df --output=avail --block-size=1G / | tail --lines=1 | tr --delete --complement 0-9)
              if ((avail < 10)); then
                echo "/ has only ''${avail}G free"
              fi
            )

            url=$(<"$CREDENTIALS_DIRECTORY/url")
            if [[ -n $problems ]]; then
              url+=/fail
            fi

            curl --fail --silent --show-error --max-time 10 --retry 5 --data-raw "$problems" "$url"
          '';
        };

        timers.healthcheck = {
          wantedBy = [ "timers.target" ];

          timerConfig = {
            OnBootSec = "5min";
            OnUnitActiveSec = "15min";
          };
        };
      };
    };
}

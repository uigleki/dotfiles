let
  urlFile = "/persist/etc/healthcheck-url";
in
{
  nixos.modules.server =
    { pkgs, ... }:
    {
      systemd = {
        services.healthcheck = {
          description = "Report failed units and low disk space to Healthchecks";
          after = [ "network-online.target" ];
          wants = [ "network-online.target" ];
          unitConfig.ConditionPathExists = urlFile;
          path = [ pkgs.curl ];

          serviceConfig = {
            DynamicUser = true;
            LoadCredential = "url:${urlFile}";
            Type = "oneshot";
          };

          script = ''
            problems=$(
              systemctl --failed --plain --no-legend | cut -d ' ' -f 1

              avail=$(df --output=avail --block-size=1G / | tail -n 1 | tr -dc 0-9)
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

{
  homeManager.modules.desktop =
    { lib, pkgs, ... }:
    let
      check = pkgs.writeShellApplication {
        name = "failed-units";

        runtimeInputs = with pkgs; [
          coreutils
          libnotify
          systemd
        ];

        text = ''
          failed=$(
            {
              systemctl --failed --plain --no-legend
              systemctl --user --failed --plain --no-legend
            } | cut -d ' ' -f 1
          )

          if [[ -n $failed ]]; then
            notify-send --urgency=critical 'Failed units' "$failed"
          fi
        '';
      };
    in
    {
      systemd.user = {
        # repeats until the failure is fixed or cleared with systemctl reset-failed
        services.failed-units = {
          Unit.Description = "Notify about failed units";

          Service = {
            Type = "oneshot";
            ExecStart = lib.getExe check;
          };
        };

        timers.failed-units = {
          Install.WantedBy = [ "graphical-session.target" ];

          Timer = {
            OnActiveSec = "5min";
            OnUnitActiveSec = "1h";
          };

          Unit.PartOf = [ "graphical-session.target" ];
        };
      };
    };
}

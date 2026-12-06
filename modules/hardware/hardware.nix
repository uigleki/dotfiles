{
  nixos.modules.desktop = {
    hardware.bluetooth.enable = true;

    preservation.preserveAt = {
      "/cache".directories = [ "/var/lib/upower" ]; # battery history, rewritten whole on every save

      "/persist".directories = [
        {
          directory = "/var/lib/bluetooth";
          mode = "0700";
        }
        {
          directory = "/var/lib/fwupd";
          user = "fwupd-refresh";
          group = "fwupd-refresh";
        }
        "/var/lib/power-profiles-daemon"
      ];
    };

    security.rtkit.enable = true; # real-time scheduling for PipeWire

    services = {
      fwupd.enable = true;
      power-profiles-daemon.enable = true;
      upower.enable = true;
    };
  };

  homeManager.modules.desktop.home.preservation."/persist".directories = [
    # volumes and default devices
    {
      directory = ".local/state/wireplumber";
      mode = "0700";
    }
  ];
}

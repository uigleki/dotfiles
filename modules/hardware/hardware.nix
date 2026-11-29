{
  nixos.modules.desktop = {
    environment.persistence = {
      "/cache".directories = [ "/var/lib/upower" ]; # battery history, rewritten whole on every save

      "/persist".directories = [
        "/var/lib/bluetooth"
        "/var/lib/fwupd"
        "/var/lib/power-profiles-daemon"
      ];
    };

    hardware.bluetooth.enable = true;
    # real-time scheduling for PipeWire
    security.rtkit.enable = true;

    services = {
      fwupd.enable = true;
      # the graphical-desktop module enables PipeWire itself
      pipewire.jack.enable = true;
      power-profiles-daemon.enable = true;
      upower.enable = true;
    };
  };

  homeManager.modules.desktop.home.persistence."/persist".directories = [
    ".local/state/wireplumber" # volumes and default devices
  ];
}

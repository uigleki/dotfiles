{ config, ... }:
{
  nixos.modules = {
    base = {
      documentation.doc.enable = false;

      services.journald.settings.Journal = {
        MaxRetentionSec = "1month";
        SystemMaxUse = "1G";
      };

      time.timeZone = config.user.timeZone;
    };

    desktop = {
      # a locale subset is built locally; the full set comes from the binary cache, and steam-run already pulls it in
      i18n.extraLocales = "all";

      services.scx-loader = {
        enable = true;
        config.default_sched = "scx_lavd";
      };
    };

    systemd-boot = {
      boot = {
        # boot counting falls back to the previous generation only on a reboot, and the root account is locked,
        # so a failed boot reboots rather than waiting at an emergency shell nobody can enter
        kernelParams = [
          "boot.panic_on_fail" # stage 1 emergency mode panics
          "panic=1" # as nixpkgs' headless profile; on the command line so it holds in stage 1 too
        ];

        loader = {
          efi.canTouchEfiVariables = true;

          systemd-boot = {
            enable = true;
            bootCounting.enable = true;
            configurationLimit = 5; # prevent boot partition running out of space
          };
        };
      };

      # a failed stage 2 mount continues the boot instead
      systemd.enableEmergencyMode = false;
    };
  };
}

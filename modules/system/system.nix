{ config, ... }:
let
  inherit (config) user;
in
{
  nixos.modules = {
    base = {
      documentation.doc.enable = false;

      services.journald.settings.Journal = {
        MaxRetentionSec = "1month";
        SystemMaxUse = "1G";
      };

      time.timeZone = user.timeZone;
    };

    desktop = {
      i18n.extraLocales = [
        "ja_JP.UTF-8/UTF-8"
        "zh_CN.UTF-8/UTF-8"
        "zh_TW.UTF-8/UTF-8"
      ];

      services.scx-loader = {
        enable = true;
        config.default_sched = "scx_lavd";
      };
    };

    systemd-boot.boot.loader = {
      efi.canTouchEfiVariables = true;

      systemd-boot = {
        enable = true;
        bootCounting.enable = true;
        configurationLimit = 5; # prevent boot partition running out of space
      };
    };
  };
}

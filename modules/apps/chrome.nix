{
  nixos.modules.desktop = {
    nixpkgs.config.allowUnfreePackages = [ "google-chrome" ];

    programs.chromium = {
      enable = true;

      extraOpts = {
        DefaultBrowserSettingEnabled = false;
        MetricsReportingEnabled = false;
      };
    };
  };

  homeManager.modules.desktop = {
    home.preservation = {
      # Account sync restores it; snapshots would only keep churn.
      "/cache".directories = [
        {
          directory = ".config/google-chrome";
          mode = "0700";
        }
      ];

      "/persist".directories = [
        # NSS certificates and client keys
        {
          directory = ".local/share/pki";
          mode = "0700";
        }
        {
          directory = ".pki";
          mode = "0700";
        }
      ];
    };

    programs.google-chrome.enable = true;
  };
}

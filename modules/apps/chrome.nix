{
  nixos.modules.desktop = {
    nixpkgs.config.allowUnfreePackages = [ "google-chrome" ];

    programs.chromium = {
      enable = true;
      extraOpts.MetricsReportingEnabled = false;
    };
  };

  homeManager.modules.desktop = {
    home.persistence = {
      # account sync restores it; snapshots would only keep churn
      "/cache".directories = [ ".config/google-chrome" ];

      "/persist".directories = [
        ".local/share/pki" # NSS certificates and client keys
        ".pki"
      ];
    };

    programs.google-chrome.enable = true;
  };
}

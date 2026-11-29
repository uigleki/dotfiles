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
      "/cache".directories = [ ".config/google-chrome" ]; # account sync restores it; snapshots would only keep churn

      "/persist".directories = [
        ".local/share/pki" # NSS certificates and client keys
        ".pki"
      ];
    };

    programs.google-chrome.enable = true;
  };
}

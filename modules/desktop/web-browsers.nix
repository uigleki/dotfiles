{
  nixos.modules.desktop = {
    nixpkgs.config.allowUnfreePackages = [ "google-chrome" ];

    programs.chromium = {
      enable = true;
      extraOpts.MetricsReportingEnabled = false;
    };
  };

  homeManager.modules.desktop =
    { config, ... }:
    {
      home.persistence = {
        # account sync restores them; snapshots would only keep churn
        "/cache".directories = [
          ".config/google-chrome"
          ".config/mozilla"
        ];

        "/persist".directories = [
          ".local/share/pki" # NSS certificates and client keys
          ".pki"
        ];
      };

      programs = {
        firefox = {
          enable = true;

          policies = {
            DisableTelemetry = true;

            FirefoxHome = {
              SponsoredStories = false;
              SponsoredTopSites = false;
            };

            FirefoxSuggest = {
              ImproveSuggest = false;
              SponsoredSuggestions = false;
            };

            UserMessaging = {
              ExtensionRecommendations = false;
              FeatureRecommendations = false;
              MoreFromMozilla = false;
              SkipOnboarding = true;
            };
          };

          profiles.default = {
            search = {
              default = "ddg";
              force = true;
            };

            settings = {
              "browser.ctrlTab.sortByRecentlyUsed" = true;
              "browser.startup.page" = 3;
              "browser.translations.automaticallyPopup" = false;
              "devtools.cache.disabled" = true;
              "devtools.toolbox.host" = "right";
              "font.size.monospace.x-western" = 16;
              "intl.accept_languages" = "zh-cn,zh-tw,zh,en-us,en";
              "media.eme.enabled" = true;
            };
          };
        };

        google-chrome.enable = true;
      };

      xdg.mimeApps.defaultApplicationPackages = [ config.programs.firefox.finalPackage ];
    };
}

{
  homeManager.modules.desktop =
    { config, ... }:
    {
      # Account sync restores it; snapshots would only keep churn.
      home.preservation."/cache".directories = [ ".config/mozilla" ];

      programs.firefox = {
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

          NoDefaultBookmarks = true;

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
            # keep-sorted start
            "browser.ctrlTab.sortByRecentlyUsed" = true;
            "browser.startup.page" = 3;
            "browser.translations.automaticallyPopup" = false;
            "devtools.cache.disabled" = true;
            "devtools.toolbox.host" = "right";
            "font.size.monospace.x-western" = 16;
            "intl.accept_languages" = "zh-cn,zh-tw,zh,en-us,en";
            "media.eme.enabled" = true;
            # keep-sorted end
          };
        };
      };

      xdg.mimeApps.defaultApplicationPackages = [ config.programs.firefox.finalPackage ];
    };
}

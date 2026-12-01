{
  home,
  pkgs,
  ...
}:
{
  imports = [
    home.profiles.firefox
  ];

  home = {
    packages = with pkgs; [
      firefox-devtools-mcp
    ];
  };

  programs = {
    firefox = {
      policies = {
        AIControls = {
          Default = {
            Locked = true;
            Value = "blocked";
          };
        };

        BlockAboutProfiles = true;
        DisableFirefoxAccounts = true;
        DisableFirefoxStudies = true;
        DisablePocket = true;
        DisableTelemetry = true;
        DisplayBookmarksToolbar = "newtab";
        DontCheckDefaultBrowser = true;

        FirefoxHome = {
          Pocket = false;
          SponsoredPocket = false;
          SponsoredStories = false;
          SponsoredTopSites = false;
        };

        OfferToSaveLogins = false;
        OverrideFirstRunPage = "";
        OverridePostUpdatePage = "";
        PasswordManagerEnabled = false;

        Preferences = {
          "browser.profiles.enabled" = {
            Status = "locked";
            Value = false;
          };

          "privacy.userContext.enabled" = {
            Status = "locked";
            Value = false;
          };
        };

        UserMessaging = {
          ExtensionRecommendations = false;
          FeatureRecommendations = false;
          MoreFromMozilla = false;
          SkipOnboarding = true;
        };
      };

      profiles = {
        default = {
          settings = {
            "sidebar.revamp" = true;
            "sidebar.verticalTabs" = true;
          };
        };
      };
    };
  };
}

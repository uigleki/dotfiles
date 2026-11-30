{
  homeManager.modules.base = {
    home.persistence."/persist".directories = [ ".config/gh" ]; # the login token

    programs.gh = {
      enable = true;
      settings.telemetry = "disabled";
    };
  };
}

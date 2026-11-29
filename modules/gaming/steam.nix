{
  nixos.modules.desktop = {
    nixpkgs.config.allowUnfreePackages = [
      "steam"
      "steam-unwrapped"
    ];

    programs.steam = {
      enable = true;
      localNetworkGameTransfers.openFirewall = true;
      remotePlay.openFirewall = true;
    };
  };

  homeManager.modules.desktop = {
    home.persistence = {
      "/cache".directories = [
        ".local/share/Steam"
        ".steam"
      ];

      "/persist".directories = [ ".local/share/Steam/userdata" ]; # local saves and per-game settings
    };

    services.ludusavi.settings.roots = [
      {
        path = "~/.local/share/Steam";
        store = "steam";
      }
    ];
  };
}

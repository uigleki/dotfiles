let
  dataDir = ".local/share/Steam";
in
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
    home.preservation = {
      "/cache".directories = [
        dataDir
        ".steam"
      ];

      "/persist".directories = [ "${dataDir}/userdata" ]; # local saves and per-game settings
    };

    services.ludusavi.settings.roots = [
      {
        path = "~/${dataDir}";
        store = "steam";
      }
    ];
  };
}

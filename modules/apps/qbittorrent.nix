let
  configDir = ".config/qBittorrent";
  port = 26980;

  settings = {
    BitTorrent = {
      "Session\\AddExtensionToIncompleteFiles" = true;
      "Session\\AddTrackersFromURLEnabled" = true;
      "Session\\AdditionalTrackersURL" = "https://ngosang.github.io/trackerslist/trackers_best.txt";
      "Session\\AutoBanBTPlayerPeer" = true;
      "Session\\AutoBanUnknownPeer" = true;
      "Session\\Port" = port;
    };

    LegalNotice.Accepted = true;
  };
in
{
  nixos.modules.desktop.networking.firewall = {
    allowedTCPPorts = [ port ];
    allowedUDPPorts = [ port ];
  };

  homeManager.modules.desktop =
    { pkgs, ... }:
    {
      home = {
        # the same file holds column layouts and transfer stats
        mutableSettings."${configDir}/qBittorrent.conf" = {
          format = "ini";
          inherit settings;
        };

        packages = [ pkgs.qbittorrent-enhanced ];

        preservation."/persist".directories = [
          configDir
          ".local/share/qBittorrent" # torrents and their resume data
        ];
      };

      xdg.mimeApps.defaultApplicationPackages = [ pkgs.qbittorrent-enhanced ];
    };
}

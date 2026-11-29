let
  port = 26980;
in
{
  nixos.modules.desktop.networking.firewall = {
    allowedTCPPorts = [ port ];
    allowedUDPPorts = [ port ];
  };

  homeManager.modules.desktop =
    { config, pkgs, ... }:
    let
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
      home = {
        # the same file holds column layouts and transfer stats, so only the declared keys are enforced on it
        mutableSettings."${config.xdg.configHome}/qBittorrent/qBittorrent.conf" = {
          format = "ini";
          inherit settings;
        };

        packages = [ pkgs.qbittorrent-enhanced ];

        persistence."/persist".directories = [
          ".config/qBittorrent"
          ".local/share/qBittorrent" # torrents and their resume data
        ];
      };

      xdg.mimeApps.defaultApplicationPackages = [ pkgs.qbittorrent-enhanced ];
    };
}

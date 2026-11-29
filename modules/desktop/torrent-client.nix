let
  port = 26980;
in
{
  nixos.modules.desktop.networking.firewall = {
    allowedTCPPorts = [ port ];
    allowedUDPPorts = [ port ];
  };

  homeManager.modules.desktop =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      dir = "${config.xdg.configHome}/qBittorrent";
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
        activation.qbittorrentSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          run mkdir -p ${lib.escapeShellArg dir}
          run ${lib.getExe pkgs.crudini} --ini-options=nospace --merge \
            ${lib.escapeShellArg "${dir}/qBittorrent.conf"} \
            < ${pkgs.writeText "qbittorrent-settings.ini" (lib.generators.toINI { } settings)}
        '';

        packages = [ pkgs.qbittorrent-enhanced ];

        persistence."/persist".directories = [
          ".config/qBittorrent"
          ".local/share/qBittorrent" # torrents and their resume data
        ];
      };

      xdg.mimeApps.defaultApplicationPackages = [ pkgs.qbittorrent-enhanced ];
    };
}

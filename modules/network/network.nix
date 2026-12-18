let
  bufferSize = 16 * 1024 * 1024; # bytes
in
{
  nixos.modules.server.networking.useNetworkd = true;

  nixos.modules.network =
    { config, ... }:
    {
      boot.kernel.sysctl = {
        # keep-sorted start
        "net.core.default_qdisc" = "cake";
        "net.core.rmem_max" = bufferSize;
        "net.core.wmem_max" = bufferSize;
        "net.ipv4.tcp_congestion_control" = "bbr";
        "net.ipv4.tcp_fastopen" = 3;
        # keep-sorted end
      };

      networking = {
        firewall.enable = true; # pinned: a flip would expose every listening port
        # Keep NetworkManager from overriding dnscrypt-proxy in resolv.conf
        networkmanager.dns = "none";
        nftables.enable = true;
      };

      preservation.preserveAt."/persist".directories = [
        {
          directory = config.services.chrony.directory;
          user = "chrony";
          group = "chrony";
          mode = "0750";
        }
      ];

      services = {
        chrony = {
          enable = true;
          enableNTS = true;

          # Three sources let chrony outvote a bad one
          servers = [
            "nts.netnod.se"
            "ptbtime1.ptb.de"
            "time.cloudflare.com"
          ];
        };

        dnscrypt-proxy = {
          enable = true;

          settings = {
            require_dnssec = true;

            # The lowest-latency pick may egress far away, sending CDNs to distant nodes.
            server_names = [
              "cloudflare"
              "quad9-doh-ip4-port443-nofilter-ecs-pri"
            ];
          };
        };

        # networkd turns it on, and it would also query the DHCP-provided servers alongside dnscrypt-proxy.
        resolved.enable = false;
      };
    };
}

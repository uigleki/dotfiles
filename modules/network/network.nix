let
  bufferSize = 16 * 1024 * 1024; # 16 MiB in bytes
in
{
  nixos.modules.network =
    { config, ... }:
    {
      boot.kernel.sysctl = {
        # high-throughput, low-latency networking
        "net.core.default_qdisc" = "cake";
        "net.core.rmem_max" = bufferSize;
        "net.core.wmem_max" = bufferSize;
        "net.ipv4.tcp_congestion_control" = "bbr";
        "net.ipv4.tcp_fastopen" = 3;
      };

      environment.persistence."/persist".directories = [ config.services.chrony.directory ];

      networking = {
        # keep DHCP and NetworkManager from overriding dnscrypt-proxy in resolv.conf
        dhcpcd.extraConfig = "nohook resolv.conf";
        networkmanager.dns = "none";

        firewall.enable = true; # pinned: a flip would expose every listening port
      };

      services = {
        chrony = {
          enable = true;
          enableNTS = true;

          # three sources let chrony outvote a bad one
          servers = [
            "nts.netnod.se"
            "ptbtime1.ptb.de"
            "time.cloudflare.com"
          ];
        };

        dnscrypt-proxy = {
          enable = true;
          settings.require_dnssec = true;
        };
      };
    };
}

{
  nixos.modules.desktop =
    { config, ... }:
    {
      networking = {
        # A NetworkManager hotspot serves DHCP and DNS to the devices that join it.
        firewall = {
          allowedUDPPorts = [ 67 ];

          # Only to NetworkManager's default shared subnet: libvirt's and podman's resolvers also listen on 53.
          extraInputRules = "ip daddr 10.42.0.0/16 meta l4proto { tcp, udp } th dport 53 accept";
        };

        networkmanager = {
          enable = true;

          # A randomized MAC is still trackable while DHCP announces the hostname.
          settings.connection = {
            "ipv4.dhcp-send-hostname" = false;
            "ipv6.dhcp-send-hostname" = false;
          };

          wifi.macAddress = "stable";
        };
      };

      preservation.preserveAt."/persist".directories = [
        {
          directory = "/etc/NetworkManager/system-connections";
          mode = "0700";
        }
        "/var/lib/NetworkManager"
      ];

      users.users.${config.user.username}.extraGroups = [ "networkmanager" ];
    };
}

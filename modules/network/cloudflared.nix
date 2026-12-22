{
  nixos.modules.cloudflared =
    { config, lib, ... }:
    {
      services.cloudflared.enable = true;

      systemd.services = lib.mapAttrs' (
        id: _:
        lib.nameValuePair "cloudflared-tunnel-${id}" {
          serviceConfig = {
            CapabilityBoundingSet = "";
            LockPersonality = true;
            MemoryDenyWriteExecute = true;
            PrivateDevices = true;
            PrivateUsers = true;
            ProtectClock = true;
            ProtectControlGroups = true;
            ProtectHome = true;
            ProtectHostname = true;
            ProtectKernelLogs = true;
            ProtectKernelModules = true;
            ProtectKernelTunables = true;
            ProtectProc = "invisible";

            RestrictAddressFamilies = [
              "AF_INET"
              "AF_INET6"
              "AF_NETLINK"
              "AF_UNIX"
            ];

            RestrictNamespaces = true;
            RestrictRealtime = true;
            SystemCallArchitectures = "native";
            SystemCallFilter = [ "@system-service" ];
          };
        }
      ) config.services.cloudflared.tunnels;
    };
}

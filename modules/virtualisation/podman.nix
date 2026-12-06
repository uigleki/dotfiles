let
  sessionVariables.DOCKER_HOST = "unix://\${XDG_RUNTIME_DIR}/podman/podman.sock";
in
{
  nixos.modules.base =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.podman-compose ];

      preservation.preserveAt."/cache".directories = [ "/var/lib/containers" ];

      virtualisation.podman = {
        enable = true;
        defaultNetwork.settings.dns_enabled = true;
        dockerCompat = true;
      };
    };

  homeManager.modules.base = {
    home = {
      inherit sessionVariables;

      preservation."/cache".directories = [
        {
          directory = ".local/share/containers";
          mode = "0700";
        }
      ];
    };

    systemd.user = { inherit sessionVariables; };
  };
}

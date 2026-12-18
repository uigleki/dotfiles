{ config, lib, ... }:
let
  hooks =
    { lib, pkgs, ... }:
    let
      # The mode variables are set by deploy-rs's activate binary and specified only in its source.
      activate = pkgs.writeShellScript "deploy-rs-activate" ''
        if [[ ''${DRY_ACTIVATE:-} == 1 ]]; then
          action=dry-activate
        elif [[ ''${BOOT:-} == 1 ]]; then
          action=boot
        elif [[ ''${TEST:-} == 1 ]]; then
          action=test
        else
          action=switch
        fi

        exec "$PROFILE/bin/switch-to-configuration" "$action"
      '';
    in
    {
      # A deploy-rs rollback runs the previous generation's hook, and that generation may be the nightly upgrade's.
      system.systemBuilderCommands = ''
        ln --symbolic ${activate} $out/deploy-rs-activate
        ln --symbolic ${lib.getExe' pkgs.deploy-rs "activate"} $out/activate-rs
      '';
    };
in
{
  options.deploy.nodes = lib.mkOption {
    type = lib.types.lazyAttrsOf (lib.types.lazyAttrsOf lib.types.raw);
    default = { };
    description = "deploy-rs node settings by host name, merged over the ones derived from that host.";
  };

  config = {
    perSystem =
      { pkgs, ... }:
      {
        devshell.packages = [ pkgs.deploy-rs ];
      };

    flake.deploy = {
      interactiveSudo = true;
      user = "root";

      nodes = lib.mapAttrs (
        name: settings:
        let
          host = config.flake.nixosConfigurations.${name};
        in
        {
          hostname = host.config.networking.hostName;
          profiles.system.path = host.config.system.build.toplevel;
          sshUser = host.config.user.username;
        }
        // settings
      ) config.deploy.nodes;
    };

    nixos.configurations = lib.mapAttrs (_: _: hooks) config.deploy.nodes;
  };
}

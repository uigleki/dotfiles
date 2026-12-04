{ config, lib, ... }:
let
  servers = lib.filterAttrs (_: host: host.options ? deploy) config.flake.nixosConfigurations;
in
{
  flake.deploy = {
    interactiveSudo = true;
    user = "root";

    nodes = lib.mapAttrs (
      _: host:
      {
        hostname = host.config.networking.hostName;
        profiles.system.path = host.config.system.build.toplevel;
        sshUser = host.config.user.username;
      }
      // host.config.deploy
    ) servers;
  };

  nixos.modules.server =
    { lib, pkgs, ... }:
    let
      # the mode variables are set by deploy-rs's activate binary and specified only in its source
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
      options.deploy = lib.mkOption {
        type = lib.types.lazyAttrsOf lib.types.raw;
        default = { };
        description = "deploy-rs node settings, merged over the ones derived from this host.";
      };

      # a deploy-rs rollback runs the previous generation's hook, and that generation may be the nightly upgrade's
      config.system.systemBuilderCommands = ''
        ln -s ${activate} $out/deploy-rs-activate
        ln -s ${lib.getExe' pkgs.deploy-rs "activate"} $out/activate-rs
      '';
    };
}

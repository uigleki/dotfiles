{
  nixos.modules.server =
    { config, lib, ... }:
    {
      # A new host key breaks known_hosts on every client and deploy; a symlink leaves the key's mode alone, where a bind mount would reset it and sshd would refuse a readable key.
      preservation.preserveAt."/persist".files = lib.concatMap (
        key:
        map
          (file: {
            inherit file;
            how = "symlink";
            configureParent = true;
          })
          [
            key.path
            "${key.path}.pub"
          ]
      ) config.services.openssh.hostKeys;

      # Pin defaults that would lock us out of the VPS if they flipped.
      services.openssh = {
        enable = true;
        openFirewall = true;

        settings = {
          KbdInteractiveAuthentication = false;
          PasswordAuthentication = false;
          PermitRootLogin = "no";
          PubkeyAuthentication = true;
        };
      };

      # A generation that boots without sshd locks us out, so boot counting falls back from it.
      # Requiring sshd itself would rerun systemd-bless-boot on every sshd restart, which fails once the booted entry is garbage-collected.
      systemd.services.sshd-boot-check = {
        description = "Check That sshd Came Up at Boot";
        after = [ "sshd.service" ];
        before = [ "boot-complete.target" ];
        requiredBy = [ "boot-complete.target" ];
        restartIfChanged = false;

        serviceConfig = {
          ExecStart = "${lib.getExe' config.systemd.package "systemctl"} is-active --quiet sshd.service";
          RemainAfterExit = true;
          Type = "oneshot";
        };
      };
    };
}

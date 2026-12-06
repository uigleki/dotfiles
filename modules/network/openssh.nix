{
  nixos.modules.server =
    { config, lib, ... }:
    {
      # a new host key breaks known_hosts on every client and deploy;
      # a symlink leaves the key's mode alone, where a bind mount would reset it and sshd would refuse a readable key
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

      # pin defaults that would lock us out of the VPS if they flipped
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

      # a generation that boots without sshd locks us out, so boot counting falls back from it
      systemd.services.sshd = {
        before = [ "boot-complete.target" ];
        requiredBy = [ "boot-complete.target" ];
      };
    };
}

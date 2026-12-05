{ config, ... }:
let
  inherit (config) user;
in
{
  nixos.modules.base =
    { config, lib, ... }:
    {
      options.user.username = lib.mkOption {
        type = lib.types.singleLineStr;
        default = user.username;
      };

      config = {
        security.sudo-rs.enable = true;

        users.users.${config.user.username} = {
          inherit (user) uid;
          isNormalUser = true;
          extraGroups = [ "wheel" ];
          linger = true;
          openssh.authorizedKeys.keys = user.sshKeys;
        };
      };
    };

  nixos.modules.secrets =
    { config, ... }:
    {
      sops.secrets.password.neededForUsers = true;

      users = {
        mutableUsers = false;
        users.${config.user.username}.hashedPasswordFile = config.sops.secrets.password.path;
      };
    };
}

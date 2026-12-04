{
  nixos.modules.desktop =
    { config, ... }:
    {
      environment.persistence = {
        # the shell's theme, copied again on every wallpaper change
        "/cache".directories = [ "/var/lib/noctalia-greeter" ];

        "/persist".directories = [ "/var/lib/AccountsService" ];
      };

      services.displayManager.noctalia-greeter = {
        enable = true;

        # the shell copies its theme to the greeter on every wallpaper change, which would prompt each time
        passwordlessSyncUsers = [ config.user.username ];
      };
    };
}

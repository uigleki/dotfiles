{
  nixos.modules.desktop =
    { config, ... }:
    {
      environment.persistence = {
        "/cache".directories = [ "/var/lib/noctalia-greeter" ]; # the shell's theme, copied again on every wallpaper change
        "/persist".directories = [ "/var/lib/AccountsService" ];
      };

      services.displayManager.noctalia-greeter = {
        enable = true;

        # the shell copies its theme to the greeter on every wallpaper change, which would prompt each time
        passwordlessSyncUsers = [ config.user.username ];
      };
    };
}

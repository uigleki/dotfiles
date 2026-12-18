{
  nixos.modules.desktop =
    { config, ... }:
    {
      preservation.preserveAt = {
        # The shell's theme, copied again on every wallpaper change.
        "/cache".directories = [
          {
            directory = "/var/lib/noctalia-greeter";
            user = "greeter";
            group = "greeter";
            mode = "0750";
          }
        ];

        "/persist".directories = [
          {
            directory = "/var/lib/AccountsService";
            mode = "0775";
          }
        ];
      };

      services.displayManager.noctalia-greeter = {
        enable = true;

        # The shell copies its theme to the greeter on every wallpaper change, which would prompt each time.
        passwordlessSyncUsers = [ config.user.username ];
      };
    };
}

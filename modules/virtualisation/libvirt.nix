{
  nixos.modules.desktop =
    { config, ... }:
    {
      preservation.preserveAt = {
        "/cache".directories = [
          {
            directory = "/var/lib/libvirt/images";
            mode = "0711";
          }
        ];

        "/persist".directories = [
          "/var/lib/libvirt"
          "/var/lib/swtpm-localca" # existing vTPMs' EK certificates chain to this CA
        ];
      };

      programs.virt-manager.enable = true;

      systemd.tmpfiles.settings.libvirt-autostart."/var/lib/libvirt/qemu/networks/autostart/default.xml".L.argument =
        "/var/lib/libvirt/qemu/networks/default.xml";

      users.users.${config.user.username}.extraGroups = [ "libvirtd" ];

      virtualisation = {
        libvirtd = {
          enable = true;

          qemu = {
            runAsRoot = false;
            swtpm.enable = true;
          };
        };

        spiceUSBRedirection.enable = true;
      };
    };

  homeManager.modules.desktop.dconf.settings."org/virt-manager/virt-manager/connections" = {
    autoconnect = [ "qemu:///system" ];
    uris = [ "qemu:///system" ];
  };
}

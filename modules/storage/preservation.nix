{ inputs, ... }:
let
  roots = [
    # kept like /persist but never snapshotted, for paths whose history is worthless or costly: rebuilt by refetching or recomputing, or churning enough to pin a copy in every snapshot
    # a churning path goes here whole when its irreplaceable part has no fixed subpath to nest in /persist, such as sources beside build outputs or saves inside game prefixes
    "/cache"

    "/persist" # anything else worth keeping
  ];
in
{
  flake-file.inputs.preservation.url = "github:nix-community/preservation";

  nixos.modules = {
    base =
      { config, lib, ... }:
      {
        imports = [ inputs.preservation.nixosModules.default ];

        # a misspelt root is a new root
        assertions = [
          {
            assertion = lib.all (root: lib.elem root roots) (lib.attrNames config.preservation.preserveAt);
            message = "preservation.preserveAt takes only ${toString roots}";
          }
        ];

        preservation.preserveAt = lib.mapAttrs (_: home: {
          commonMountOptions = [ "x-gvfs-hide" ];

          users.${config.user.username} = {
            inherit (home) directories files;
            commonMountOptions = [ "x-gvfs-trash" ];
          };
        }) config.home-manager.users.${config.user.username}.home.preservation;
      };

    preservation =
      {
        config,
        lib,
        utils,
        ...
      }:
      let
        inherit (config.fileSystems."/") device;

        deviceUnit = "${utils.escapeSystemdPath device}.device";
      in
      {
        boot.initrd.systemd = {
          # script verbatim from the impermanence README; find -mtime ages an old root by its last change, so one untouched for 30 days is deleted the boot it retires
          services.wipe-root = {
            after = [
              deviceUnit
              "local-fs-pre.target" # let hibernation resume before touching data
            ];

            before = [ "sysroot.mount" ];
            requires = [ deviceUnit ];
            wantedBy = [ "initrd.target" ];
            unitConfig.DefaultDependencies = false;
            serviceConfig.Type = "oneshot";

            script = ''
              mkdir /btrfs_tmp
              mount ${device} /btrfs_tmp
              trap 'umount /btrfs_tmp' EXIT
              if [[ -e /btrfs_tmp/root ]]; then
                  mkdir --parents /btrfs_tmp/old_roots
                  timestamp=$(date --date="@$(stat --format=%Y /btrfs_tmp/root)" "+%Y-%m-%-d_%H:%M:%S")
                  mv /btrfs_tmp/root "/btrfs_tmp/old_roots/$timestamp"
              fi
              for i in $(find /btrfs_tmp/old_roots/ -maxdepth 1 -mtime +30); do
                  btrfs subvolume delete --recursive "$i"
              done
              btrfs subvolume create /btrfs_tmp/root
            '';
          };

          # an uninitialized ID passes ConditionFirstBoot until systemd-machine-id-commit writes the real one
          tmpfiles.settings.preservation."/sysroot/persist/etc/machine-id".f.argument = "uninitialized";
        };

        fileSystems = lib.genAttrs roots (_: {
          neededForBoot = true;
        });

        preservation = {
          enable = true;

          preserveAt = {
            "/cache" = {
              directories = [
                "/var/cache" # e.g. fwupd metadata, to skip refetching

                {
                  directory = "/tmp";
                  mode = "1777";
                }
                "/var/lib/systemd/coredump"
                {
                  directory = "/var/tmp";
                  mode = "1777";
                }
              ];

              users.root.directories = [ ".cache/nix" ]; # flake inputs, to skip refetching
            };

            "/persist" = {
              directories = [
                # keep-sorted start block=yes
                "/var/lib/lastlog"
                "/var/lib/logrotate"
                # whole: systemd adds state here across releases, and creates credential.secret by rename and refuses it as a symlink
                "/var/lib/systemd"
                "/var/lib/userborn"
                {
                  directory = "/var/lib/machines";
                  mode = "0700";
                }
                {
                  directory = "/var/lib/portables";
                  mode = "0700";
                }
                # keep-sorted end
              ];

              files = [
                {
                  file = "/etc/machine-id";
                  how = "symlink";
                  inInitrd = true;
                  configureParent = true;
                }
              ];
            };
          };
        };

        services = {
          # logrotate replaces its state file by rename, which a bind-mounted file cannot take
          logrotate.extraArgs = lib.mkAfter [
            "--state"
            "/var/lib/logrotate/logrotate.status"
          ];

          # the previous files keep allocated IDs stable across the root wipe;
          # userborn replaces them by rename, which a bind-mounted file refuses but its symlink allows
          userborn = {
            enable = true;
            passwordFilesLocation = "/persist/etc";
          };
        };

        system = {
          etc.overlay.enable = true;
          nixos-init.enable = true;
        };

        # PID 1 mounts the transient ID over the symlink's target, so the stock unit's /etc/machine-id is never a mount point
        systemd.services.systemd-machine-id-commit = {
          unitConfig.ConditionPathIsMountPoint = [
            ""
            "/persist/etc/machine-id"
          ];

          serviceConfig.ExecStart = [
            ""
            "${config.systemd.package}/bin/systemd-machine-id-setup --commit --root /persist"
          ];
        };

        # otherwise /root is first made as a 0755 parent of a preserved path
        users.users.root.createHome = true;
      };
  };

  homeManager.modules.base =
    { lib, ... }:
    let
      entries = lib.mkOption {
        type = with lib.types; listOf (either str (attrsOf anything));
        default = [ ];
      };
    in
    {
      # forwarded to preservation.preserveAt.<root>.users.<username>
      options.home.preservation = lib.genAttrs roots (_: {
        directories = entries;
        files = entries;
      });

      config.home.preservation = {
        "/cache".directories = [
          ".cache"
          "Projects" # the XDG projects directory, where the flake lives
        ];

        "/persist".directories = [
          ".local/share/systemd/timers"
          {
            directory = ".ssh";
            mode = "0700";
          }
        ];
      };
    };
}

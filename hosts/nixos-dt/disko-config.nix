# disko configuration for nixos-dt
# Dual-boot with Windows 11, not yet installed: the tail of the disk is left
# unallocated (~464GiB) for it. Windows reuses the ESP below.
#
# Run during install with:
#   sudo disko --mode disko /root/nix-config/hosts/nixos-dt/disko-config.nix
{...}: {
  disko.devices = {
    disk.main = {
      type = "disk";
      # By-id: both drives are identical 990 PROs and nvme enumeration can
      # swap, which under --mode destroy would wipe the Steam library.
      device = "/dev/disk/by-id/nvme-Samsung_SSD_990_PRO_1TB_S73VNJ0W500381P";
      content = {
        type = "gpt";
        partitions = {
          # 2G, not Windows' 200M: a generation costs ~88M.
          ESP = {
            size = "2G";
            type = "EF00";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
              mountOptions = ["defaults" "umask=0077"];
            };
          };

          # Explicit size, not "100%", so the rest stays free for Windows.
          luks = {
            size = "465G";
            content = {
              type = "luks";
              name = "cryptroot";
              settings = {
                allowDiscards = true;
                # YubiKey FIDO2, enrolled with systemd-cryptenroll after disko.
                # Not TPM2: installing Windows later moves the PCRs a TPM
                # policy would be sealed against. Passphrase stays as fallback.
                crypttabExtraOpts = ["fido2-device=auto" "token-timeout=10"];
              };
              content = {
                type = "btrfs";
                extraArgs = ["-f" "-L" "nixos-dt"];
                subvolumes = {
                  "/root" = {
                    mountpoint = "/";
                    mountOptions = ["compress=zstd" "noatime"];
                  };
                  "/nix" = {
                    mountpoint = "/nix";
                    mountOptions = ["compress=zstd" "noatime"];
                  };
                  "/persist" = {
                    mountpoint = "/persist";
                    mountOptions = ["compress=zstd" "noatime"];
                  };
                };
              };
            };
          };
        };
      };
    };
  };

  fileSystems = {
    # Existing Steam library drive; disko must not format it.
    "/games" = {
      device = "/dev/disk/by-uuid/14FE5399FE5371CA";
      fsType = "ntfs3";
      options = ["defaults" "nofail" "x-systemd.automount" "uid=1000" "gid=1000" "umask=0022" "exec"];
    };
  };

  # Wipe root subvolume on boot; old roots kept 30 days in /old_roots.
}

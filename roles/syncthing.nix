# Syncthing as a user service that syncs home folders through one always-on hub.
{
  config,
  lib,
  ...
}: let
  cfg = config.roles.syncthing;
in {
  options.roles.syncthing = {
    enable = lib.mkEnableOption "Syncthing folder sync through a hub";
    hub = {
      id = lib.mkOption {
        type = lib.types.str;
        description = "Device ID of the always-on hub.";
      };
      addresses = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = ["dynamic"];
        example = ["tcp://192.168.1.10:22000" "dynamic"];
        description = "Where to reach the hub; `dynamic` uses discovery and relays.";
      };
    };
    folders = lib.mkOption {
      type = lib.types.listOf (lib.types.strMatching "^[A-Za-z0-9._-]+$");
      default = [];
      example = ["Sync"];
      description = "Folders under each user's home to sync.";
    };
  };

  config = lib.mkIf cfg.enable {
    home-manager.sharedModules = [
      {
        services.syncthing = {
          enable = true;
          settings = {
            devices.hub = {inherit (cfg.hub) id addresses;};
            folders = lib.genAttrs cfg.folders (name: {
              id = lib.toLower name;
              path = "~/${name}";
              devices = ["hub"];
            });
            options = {
              # Hosts dial out to the hub; don't ask routers for open ports.
              natEnabled = false;
              urAccepted = -1;
            };
          };
        };

        # Device key and index; a new key would need approving on the hub again.
        omninix.persistence.directories = [".local/state/syncthing"] ++ cfg.folders;
      }
    ];
  };
}

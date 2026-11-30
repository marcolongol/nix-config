{
  config,
  lib,
  ...
}: {
  system.stateVersion = "26.11";

  imports = [
    ./disko-config.nix
    ./hardware-config.nix
    ./keyboard-rgb.nix
  ];

  roles = {
    common.enable = true;
    laptop.enable = true;
    desktop.enable = true;
    nfsClient.enable = true;
    impermanent = {
      enable = true;
      persistCoredumps = true;
      wipe = {
        enable = true;
        acknowledgeDataLoss = true;
      };
    };
    gaming.enable = true;
    docker.enable = true;
  };

  omninix.hostUsers.lucas = {
    enable = true;
    extraGroups = ["wheel" "networkmanager" "plugdev" "docker"];
  };

  # eDP-1: BOE 2560x1600 built-in, 180Hz max; 1.6 scale -> 1600x1000 logical (~197 DPI panel)
  home-manager.users = lib.genAttrs config.omninix.activeUsers (_: {
    wayland.windowManager.hyprland.settings.monitor = [
      {
        output = "eDP-1";
        mode = "2560x1600@180";
        position = "0x0";
        scale = 1.0;
        # VRR in fullscreen only, like nixos-dt.
        vrr = 2;
      }
    ];
  });
}

{
  system.stateVersion = "26.11";

  imports = [
    ./disko-config.nix
    ./hardware-config.nix
  ];

  roles = {
    common.enable = true;
    comin = {
      enable = true;
      metrics.enable = true;
    };
    laptop.enable = true;
    omenSpace.enable = true;
    desktop.enable = true;
    nfsClient.enable = true;
    syncthing.enable = true;
    # Peer `nixos-omen` on OPNsense.
    homeVpn = {
      enable = true;
      address = "10.200.0.2/32";
    };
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

  # Networked printer at coworking space (driverless / IPP Everywhere).
  hardware.printers = {
    ensurePrinters = [
      {
        name = "Epson_ET4950";
        location = "EpsonSpot";
        deviceUri = "ipp://EPSONSPOT.local/ipp/print";
        model = "everywhere";
      }
    ];
    ensureDefaultPrinter = "Epson_ET4950";
  };

  # eDP-1: BOE 2560x1600 built-in, 180Hz max; 1.6 scale -> 1600x1000 logical (~197 DPI panel)
  # ASUS VG278 1920x1080@144 on the same desk/dock as nixos-lt, to the left; matched by description.
  home-manager.sharedModules = [
    {
      wayland.windowManager.hyprland.settings.monitor = [
        {
          output = "desc:ASUSTek COMPUTER INC VG278 J5LMQS064651";
          mode = "1920x1080@144";
          position = "0x0";
          scale = 1;
        }
        {
          output = "eDP-1";
          mode = "2560x1600@180";
          position = "1920x0";
          scale = 1.2;
          # VRR in fullscreen only, like nixos-dt.
          vrr = 2;
        }
      ];
    }
  ];
}

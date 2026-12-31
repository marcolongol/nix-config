{
  system.stateVersion = "26.05";

  # Windows shares the ESP but never edits limine.conf.
  boot.loader.limine.extraEntries = ''
    /Windows
      protocol: efi
      path: boot():/EFI/Microsoft/Boot/bootmgfw.efi
  '';

  zramSwap.enable = true;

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
    desktop.enable = true;
    nfsClient.enable = true;
    syncthing.enable = true;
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

  # Log in, unlock and authorise with the YubiKey's FIDO2 PIN and a touch.
  security.pam.u2f.enable = true;

  omninix.hostUsers = {
    lucas = {
      enable = true;
      extraGroups = ["wheel" "networkmanager" "docker"];
    };
  };

  # DP-2: LG ULTRAGEAR 2560x1440, main monitor, max refresh (164.96Hz)
  # HDMI-A-1: Samsung U28H75x 4K, secondary, landscape, 30Hz max over HDMI (1.5 scale -> 2560x1440 logical)
  home-manager.sharedModules = [
    {
      wayland.windowManager.hyprland.settings = {
        monitor = [
          {
            output = "DP-2";
            mode = "2560x1440@164.96";
            position = "0x0";
            scale = 1;
            bitdepth = 10;
            cm = "hdr";
            sdrbrightness = 5;
            vrr = 2;
          }
          {
            output = "HDMI-A-1";
            mode = "3840x2160@30";
            position = "2560x0";
            scale = 1.5;
          }
        ];
      };
    }
  ];
}

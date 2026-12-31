# NVIDIA drivers on top of nixpkgs' module, with optional hybrid graphics (PRIME).
{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.hardware.nvidia-custom;
  offload = cfg.hybrid.enable && cfg.hybrid.mode == "offload";
  mkBusId = gpu: example:
    lib.mkOption {
      type = lib.types.str;
      default = "";
      inherit example;
      description = "Bus ID of the ${gpu} GPU, from `lspci`.";
    };
in {
  options.hardware.nvidia-custom = {
    enable = lib.mkEnableOption "NVIDIA graphics drivers";

    powerManagement = {
      enable = lib.mkEnableOption "saving video memory across suspend";
      finegrained = lib.mkEnableOption "turning the GPU off when idle (offload mode, Turing and newer)";
    };

    hybrid = {
      enable = lib.mkEnableOption "hybrid graphics (NVIDIA Optimus/PRIME)";

      mode = lib.mkOption {
        type = lib.types.enum ["sync" "offload" "reverse-sync"];
        default = "offload";
        description = ''
          - sync: always use the NVIDIA GPU
          - offload: use the integrated GPU, NVIDIA on demand
          - reverse-sync: use NVIDIA as primary, integrated as secondary
        '';
      };

      busId = {
        nvidia = mkBusId "NVIDIA" "PCI:1:0:0";
        intel = mkBusId "Intel" "PCI:0:2:0";
        amd = mkBusId "AMD" "PCI:4:0:0";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    services.xserver.videoDrivers = ["nvidia"];

    hardware = {
      enableRedistributableFirmware = true;

      graphics = {
        enable = true;
        enable32Bit = true;
      };

      nvidia = {
        modesetting.enable = true;
        inherit (cfg) powerManagement;
        open = lib.mkDefault false;

        prime = lib.mkIf cfg.hybrid.enable {
          sync.enable = cfg.hybrid.mode == "sync";
          offload = {
            enable = offload;
            enableOffloadCmd = offload;
          };
          reverseSync.enable = cfg.hybrid.mode == "reverse-sync";

          nvidiaBusId = cfg.hybrid.busId.nvidia;
          intelBusId = cfg.hybrid.busId.intel;
          amdgpuBusId = cfg.hybrid.busId.amd;
        };
      };
    };

    environment = {
      variables = lib.mkIf (!offload) {__GLX_VENDOR_LIBRARY_NAME = "nvidia";};
      systemPackages = [pkgs.mesa-demos pkgs.vulkan-tools];
    };

    # Not in offload mode: initrd loading binds the dGPU before the udev power/control=auto rule
    # runs, so it never runtime-suspends.
    boot.initrd.kernelModules =
      lib.optionals (!offload) ["nvidia" "nvidia_modeset" "nvidia_uvm" "nvidia_drm"];
  };
}

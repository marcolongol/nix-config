# Hyprland desktop, themed by stylix. Needs stylix's NixOS module, and a
# wallpaper (stylix.image) set by the flake using it.
{
  config,
  lib,
  options,
  pkgs,
  ...
}: {
  options.roles.desktop.enable = lib.mkEnableOption "desktop environment (Hyprland, SDDM, Pipewire)";

  config = lib.mkIf config.roles.desktop.enable (lib.mkMerge [
    {
      omninix.requirements = [
        {
          by = "roles.desktop";
          option = "stylix.image";
          module = "stylix's NixOS module (inputs.stylix.nixosModules.stylix)";
        }
      ];

      # The home half themes through stylix too, so it only comes with it (a
      # missing stylix then reports the requirement above, not an HM option error).
      home-manager.sharedModules = lib.optional (options ? stylix.image) ./home;

      environment.systemPackages = [
        # Only the Breeze SDDM theme from plasma-desktop, without Plasma's apps and KCMs.
        # A real directory (not a symlink) so stylix's theme.conf.user can merge into it.
        (pkgs.runCommandLocal "sddm-theme-breeze" {} ''
          mkdir -p $out/share/sddm/themes
          cp -r ${pkgs.kdePackages.plasma-desktop}/share/sddm/themes/breeze $out/share/sddm/themes/
        '')
        pkgs.bibata-cursors
        pkgs.playerctl
      ];

      programs = {
        hyprland = {
          enable = true;
          xwayland.enable = true;
          withUWSM = true;
        };

        hyprlock.enable = true;

        # Tray icon for Wi-Fi and VPN connections.
        nm-applet.enable = true;

        _1password.enable = true;
        _1password-gui = {
          enable = true;
          polkitPolicyOwners = config.omninix.activeUsers;
        };

        seahorse.enable = true;
        solaar.enable = true; # was hardware.logitech.wireless.enableGraphical
      };

      # Native Wayland for Electron/Chromium apps instead of XWayland.
      environment.sessionVariables.NIXOS_OZONE_WL = "1";

      # Backs the waybar profile switcher; laptops get the same D-Bus API from TLP's pd instead.
      services.power-profiles-daemon.enable = lib.mkDefault (!config.roles.laptop.enable);

      # udev rule so swayosd-server (user session) can write /sys/class/backlight
      # for the brightness OSD without root.
      services.udev.packages = [pkgs.swayosd];

      # Graphical boot splash; stylix's plymouth target themes it from the palette.
      boot.plymouth.enable = true;

      # Limine over systemd-boot: its menu is themeable, and stylix's limine target does it.
      boot.loader = {
        efi.canTouchEfiVariables = true;
        limine = {
          enable = true;
          maxGenerations = 10;
        };
      };

      services = {
        # Secret Service daemon (org.freedesktop.secrets). Apps like Anytype
        # (via libsecret) persist their vault key here instead of prompting
        # every boot. The login keyring is unlocked by the SDDM password via
        # pam_gnome_keyring (enabled below). seahorse is the GUI to inspect it.
        gnome.gnome-keyring.enable = true;
        # Trash, network shares and phones (MTP) in Nautilus.
        gvfs.enable = true;
        printing = {
          enable = lib.mkDefault true;
          # Auto-discover IPP/mDNS printers on the current LAN. Pairs with
          # hardware.printers.ensurePrinters: known printers get stable queue
          # names; unknown ones (hotels, coworking, etc.) appear automatically.
          browsed.enable = lib.mkDefault true;
        };
        # colord answers CUPS' color-management D-Bus calls. Without it,
        # cupsd spews "CreateProfile failed: ServiceUnknown" at boot.
        colord.enable = lib.mkDefault true;
        blueman.enable = lib.mkDefault true;
        hypridle.enable = lib.mkDefault true;
        pipewire = {
          enable = true;
          alsa.enable = true;
          pulse.enable = true;
          # No jack.enable: deprecated (it sets LD_LIBRARY_PATH globally).
          # Run a JACK app with `pw-jack <app>` from pipewire.jack instead.
        };
        displayManager = {
          defaultSession = "hyprland-uwsm";
          sddm = {
            enable = true;
            wayland = {
              enable = true;
              compositor = "kwin";
            };
            package = pkgs.kdePackages.sddm;
            # Themed by stylix's sddm target (cursor, font, colours, wallpaper).
            theme = "breeze";
            # QML modules the Breeze theme imports; mirrors the plasma6 module.
            extraPackages = with pkgs.kdePackages; [
              breeze-icons
              kirigami
              libplasma
              plasma-workspace
              plasma5support
              qt5compat
              qtsvg
              qtvirtualkeyboard
            ];
          };
        };
      };

      # ensurePrinters queues are declared by hostname (ipp://NAME.local), so
      # lpadmin exits 1 whenever you are not on the LAN that printer lives on —
      # which fails the whole activation. Unreachable printer is the only
      # realistic failure here, so let exit 1 pass.
      systemd.services.ensure-printers.serviceConfig.SuccessExitStatus = [0 1];

      xdg.portal = {
        enable = true;
        # gtk portal serves org.freedesktop.portal.Settings (appearance, fonts,
        # color-scheme). Hyprland portal alone leaves that interface absent,
        # which breaks waybar's dark-mode detection and GTK app theming.
        extraPortals = [
          pkgs.xdg-desktop-portal-hyprland
          pkgs.xdg-desktop-portal-gtk
        ];
        config.common = {
          default = ["hyprland" "gtk"];
          "org.freedesktop.impl.portal.Settings" = ["gtk"];
        };
      };

      # Unlock the login keyring with the password typed at the SDDM greeter.
      security.pam.services.sddm.enableGnomeKeyring = true;

      # Desktop notification while the YubiKey waits for a touch (GPG sign, SSH, sudo).
      programs.yubikey-touch-detector.enable = true;

      security.rtkit.enable = true;
      hardware.bluetooth.enable = true;
      hardware.graphics.enable = true;
      hardware.keyboard.zsa.enable = true;
      hardware.logitech.wireless.enable = true;

      # MX Master 3: thumb gesture button (CID 0xc3) -> workspace switching.
      # Emits Super+Ctrl+Left/Right, bound in hyprland.nix.
      services.logiops = {
        enable = true;
        config = {
          devices = [
            {
              name = "Wireless Mouse MX Master 3";
              buttons = [
                {
                  cid = 195; # 0xc3 gesture button
                  action = {
                    type = "Gestures";
                    gestures = [
                      {
                        direction = "Right";
                        mode = "OnRelease";
                        action = {
                          type = "Keypress";
                          keys = ["KEY_LEFTMETA" "KEY_LEFTCTRL" "KEY_RIGHT"];
                        };
                      }
                      {
                        direction = "Left";
                        mode = "OnRelease";
                        action = {
                          type = "Keypress";
                          keys = ["KEY_LEFTMETA" "KEY_LEFTCTRL" "KEY_LEFT"];
                        };
                      }
                      {
                        direction = "None";
                        mode = "NoPress";
                      }
                    ];
                  };
                }
              ];
            }
          ];
        };
      };
    }

    (lib.optionalAttrs (options ? stylix.image) {
      stylix = {
        enable = true;
        autoEnable = true;
        polarity = "dark";
        cursor = {
          package = pkgs.bibata-cursors;
          name = "Bibata-Modern-Ice";
          size = 24;
        };
        fonts = {
          monospace = {
            package = pkgs.nerd-fonts.meslo-lg;
            name = "MesloLGS Nerd Font";
          };
          sansSerif = {
            package = pkgs.inter;
            name = "Inter";
          };
          serif = {
            package = pkgs.source-serif;
            name = "Source Serif 4";
          };
          sizes = {
            applications = 10;
            terminal = 8;
            desktop = 10;
            popups = 10;
          };
        };
      };
    })
  ]);
}

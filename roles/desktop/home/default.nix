{
  lib,
  pkgs,
  ...
}: {
  imports = [
    ../../../modules/home/session-path.nix
    ./themes.nix
    ./hyprland.nix
    ./waybar
    ./rofi
    ./browser.nix
    ./lock.nix
    ./clipboard.nix
    ./notifications.nix
    ./chromium.nix
    ./sops.nix
  ];

  # Home side of roles.desktop, applied to every user via home-manager.sharedModules.
  config = {
    # $terminal in hyprland.nix.
    programs.ghostty.enable = lib.mkDefault true;

    home.packages = with pkgs; [
      file-roller
      filezilla
      glib
      grim
      nautilus
      pavucontrol
      playerctl
      slurp
      solaar
      thunderbird
      vlc
      wl-clipboard
    ];

    home.sessionPathAppend = ["$HOME/.local/bin"];

    home.file.".local/bin/" = {
      source = ./scripts;
      recursive = true;
      executable = true;
    };

    services.blueman-applet.enable = true;

    # Password prompts for polkit (pkexec, 1Password system auth, privileged mounts).
    services.hyprpolkitagent.enable = true;

    # Long-running MPRIS dispatcher. Waybar's mpris module polls a player
    # name on D-Bus; without playerctld answering, every poll logs
    # "Unable to replace properties on 0". With it active, the module is
    # quiet and seamlessly switches between players (spotify, mpv, browser).
    services.playerctld.enable = true;

    # On-screen volume/brightness popup. Keys are bound to swayosd-client in
    # hyprland.nix; this runs the server. Brightness write perms come from the
    # swayosd udev rule enabled in roles/desktop/default.nix.
    services.swayosd.enable = true;

    # Removable drives: tray icon and notifications.
    services.udiskie = {
      enable = true;
      # Mount from the tray on click, not on plug-in (nothing is parsed while
      # you're away or the screen is locked).
      automount = false;
    };

    omninix.persistence.directories = [
      ".thunderbird"
      # 1Password GUI comes from roles.desktop.
      ".config/1Password"
      # gnome-keyring: app secrets and Chromium's cookie/password key
      ".local/share/keyrings"
      ".local/state/wireplumber"
    ];
  };
}

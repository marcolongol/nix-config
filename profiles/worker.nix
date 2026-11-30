{
  config,
  lib,
  pkgs,
  ...
}: {
  options.profiles.worker.enable = lib.mkEnableOption "worker profile (for work-related tools)";

  config = lib.mkIf config.profiles.worker.enable {
    home.packages = with pkgs; [
      simplescreenrecorder
      todoist
      webex
    ];

    programs.libreoffice.enable = true;
    # Remmina plus its tray service at login
    services.remmina.enable = true;
    # Upstream unit only Requires the target, so it races Hyprland's WAYLAND_DISPLAY export.
    systemd.user.services.remmina.Unit.After = ["graphical-session.target"];

    omninix.persistence.directories = [
      ".config/remmina"
      ".local/share/remmina"
    ];
  };
}

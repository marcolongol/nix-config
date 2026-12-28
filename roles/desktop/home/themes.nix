{
  config,
  lib,
  pkgs,
  ...
}: {
  gtk = {
    enable = true;
    iconTheme = {
      package = pkgs.whitesur-icon-theme;
      name = "WhiteSur-dark";
    };
  };

  # Stylix uses base03 here, too close to the base05 text to read.
  programs.lazygit.settings.gui.theme.selectedLineBgColor =
    lib.mkForce [config.lib.stylix.colors.withHashtag.base01];
}

{
  config,
  pkgs,
  ...
}: let
  c = config.lib.stylix.colors.withHashtag;
  font = config.stylix.fonts.monospace.name;
in {
  # Stylix's rofi theme is flat; ours is glass.rasi, palette still from stylix.
  stylix.targets.rofi.enable = false;

  programs.rofi = {
    enable = true;
    plugins = with pkgs; [
      rofi-emoji
      rofi-calc
    ];
    theme = toString (pkgs.writeText "glass.rasi" (''
        * {
          bg-base: ${c.base00}99; /* translucent, blurred by Hyprland */
          bg-elev: ${c.base01}cc; /* selected / input pill */
          fg: ${c.base05};
          fg-dim: ${c.base04};
          accent: ${c.base0D};
          accent-soft: ${c.base0D}33;
          accent-bold: bold ${c.base0D};
          urgent-color: ${c.base08};
          font: "${font} 11";
          font-bold: "${font} Bold 11";
        }
      ''
      + builtins.readFile ./glass.rasi));
    settings = {
      modi = "drun,run,window,emoji,calc";
      show-icons = true;
      drun-display-format = "{name}";
      window-format = "{w}  {c}  {t}";
      kb-cancel = "Escape";
    };
  };
}

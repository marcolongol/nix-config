{
  config,
  pkgs,
  ...
}: {
  imports = [
    ./identity.nix
    ./secrets.nix
    ./shell.nix
    ./zen.nix
  ];

  home.stateVersion = "26.05";

  profiles = {
    common.enable = true;
    developer.enable = true;
    worker.enable = true;
  };

  home.packages = with pkgs; [
    anytype
    keymapp
    qgis-ltr
    scrcpy
    signal-desktop
    spotify
    telegram-desktop
    tz
  ];

  programs = {
    # vim-full with vim-sensible; also sets EDITOR
    vim = {
      enable = true;
      defaultEditor = true;
    };

    obsidian.enable = true;

    nixievim.ai.apiKeyFile = config.sops.secrets.anthropic-api-key.path;

    spotify-player.enable = true;
  };

  omninix.persistence = {
    directories = [
      ".android"
      ".cache/spotify-player"
      ".config/Signal"
      ".config/anytype"
      ".config/obsidian"
      ".config/spotify"
      ".local/share/QGIS"
      ".local/share/TelegramDesktop"
      "Personal"
      "Pictures"
      "Work"
    ];
    # Persist only cert.pem; per-tunnel credentials live in sops.
    files = [".cloudflared/cert.pem"];
  };
}

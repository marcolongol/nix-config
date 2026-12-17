# tmux with vi keys, a powerline status bar and session restore. Optional:
# a weather segment (open-meteo) and auto-attaching every zsh.
{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.shell.tmux;
  # Powerline glyphs (MesloLGS Nerd Font)
  sep = ""; # U+E0B0 right-pointing filled
  sep_l = ""; # U+E0B2 left-pointing filled

  weatherScript = w:
    pkgs.writeShellScript "tmux-weather" ''
      cache="/tmp/tmux-weather"
      if [ ! -f "$cache" ] || [ "$(( $(date +%s) - $(date +%s -r "$cache" 2>/dev/null || echo 0) ))" -gt 1800 ]; then
        json=$(curl -sf --max-time 5 "https://api.open-meteo.com/v1/forecast?latitude=${w.latitude}&longitude=${w.longitude}&current=temperature_2m,weathercode&temperature_unit=${w.unit}&timezone=${lib.replaceStrings ["/"] ["%2F"] w.timezone}") || { printf "? N/A" > "$cache"; cat "$cache"; exit 0; }
        temp=$(printf '%s' "$json" | ${pkgs.jq}/bin/jq -r '.current.temperature_2m')
        code=$(printf '%s' "$json" | ${pkgs.jq}/bin/jq -r '.current.weathercode')
        case "$code" in
          0)            icon="☀" ;;
          1|2|3)        icon="⛅" ;;
          45|48)        icon="🌫" ;;
          51|53|55|61|63|65|80|81|82) icon="🌧" ;;
          71|73|75|77|85|86) icon="❄" ;;
          95|96|99)     icon="⛈" ;;
          *)            icon="?" ;;
        esac
        printf '%s %s°${
        if w.unit == "fahrenheit"
        then "F"
        else "C"
      }' "$icon" "$temp" > "$cache"
      fi
      cat "$cache"
    '';
in {
  options.shell.tmux = {
    enable = lib.mkEnableOption "tmux (vi keys, powerline status bar, resurrect/continuum)";
    autoAttach = lib.mkEnableOption "starting every interactive zsh in its own tmux session";
    weather = lib.mkOption {
      type = lib.types.nullOr (lib.types.submodule {
        options = {
          latitude = lib.mkOption {
            type = lib.types.str;
            example = "52.52";
          };
          longitude = lib.mkOption {
            type = lib.types.str;
            example = "13.41";
          };
          timezone = lib.mkOption {
            type = lib.types.str;
            example = "Europe/Berlin";
          };
          unit = lib.mkOption {
            type = lib.types.enum ["celsius" "fahrenheit"];
            default = "celsius";
          };
        };
      });
      default = null;
      description = "Location for the status bar's weather segment (open-meteo); null hides it.";
    };
  };

  config = lib.mkIf cfg.enable {
    programs = {
      tmux = {
        enable = true;
        keyMode = "vi";
        plugins = with pkgs.tmuxPlugins; [
          sensible
          vim-tmux-navigator
          resurrect
          {
            plugin = continuum;
            extraConfig = ''
              set -g @continuum-restore 'on'
            '';
          }
        ];
        extraConfig = ''
          set -g base-index 1
          set -g pane-base-index 1
          set -g renumber-windows on
          set -g mouse on

          # Status bar
          set -g status-interval 60

          # Left: session name
          set -g status-left-length 40
          set -g status-left " #S ${sep}"

          # Window list
          set -g window-status-separator ""
          set -g window-status-format " #I:#W "
          set -g window-status-current-format "${sep} #I:#W ${sep}"

          # Right: weather + time
          set -g status-right-length 80
          set -g status-right "${sep_l} ${lib.optionalString (cfg.weather != null) "#(${weatherScript cfg.weather}) ${sep_l} "}%H:%M  %d %b "

          # Window navigation
          bind -n M-0 select-window -t 0
          bind -n M-1 select-window -t 1
          bind -n M-2 select-window -t 2
          bind -n M-3 select-window -t 3
          bind -n M-4 select-window -t 4

          # Open split panes in the current directory
          bind '"' split-window -v -p 40 -c "#{pane_current_path}"
          bind % split-window -h -p 40 -c "#{pane_current_path}"
        '';
      };

      zsh.initContent = lib.mkIf cfg.autoAttach ''
        # one session per terminal, killed when the terminal closes so they don't pile up
        if [ -z "$TMUX" ] && command -v tmux >/dev/null 2>&1; then
            tmux new-session \; set-option destroy-unattached on
        fi
      '';
    };

    omninix.persistence.directories = [
      ".local/share/tmux"
    ];
  };
}

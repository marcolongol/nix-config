{
  config,
  lib,
  pkgs,
  ...
}: {
  # Relative import: the profile works without the flake's homeModules.
  imports = [
    ./kubernetes.nix
    ../../modules/home/direnv.nix
    ../../modules/home/git.nix
    ../../modules/home/lang
  ];

  options.profiles.developer.enable = lib.mkEnableOption "developer tools and CLI configuration";

  config = lib.mkIf config.profiles.developer.enable {
    shell = {
      direnv.enable = true;
      git.enable = true;
    };

    lang = {
      dotnet.enable = true;
      go.enable = true;
      nodejs.enable = true;
      python.enable = true;
    };

    home.packages = with pkgs; [
      cmake
      curl
      dig
      docker-buildx
      docker-client
      docker-compose
      freetds
      gnumake
      go-task
      knot-dns
      minijinja
      openssl
      postgresql
      psqlodbc
      restic
      rsync
      sox # possible recorder for Claude Code voice mode
      sqlcmd
      systemctl-tui
      tcpdump
      wget
      wl-clipboard
    ];

    programs = {
      # gh plus its git credential helper for github.com
      gh = {
        enable = true;
        settings.git_protocol = "ssh";
      };
      aria2.enable = true;
      dbeaver.enable = true;
      github-copilot-cli.enable = true;
      jq.enable = true;
      lazydocker.enable = true;

      git.settings.core.editor = "nvim";

      lazygit = {
        enable = true;
        settings = {
          gui = {
            nerdFontsVersion = "3";
            showNumstatInFilesView = true;
            showDivergenceFromBaseBranch = "arrowAndNumber";
          };
          # Nix handles updates; method = "never" would still check.
          update.days = 0;
          disableStartupPopups = true;
          git.diffRenderers = [
            {
              colorArg = "always";
              command = "delta --color-only --dark --paging=never";
            }
          ];
          customCommands = [
            {
              key = "<c-g>";
              context = "files";
              description = "Generate AI commit message (copies to clipboard)";
              command = lib.getExe (pkgs.writeShellScriptBin "lazygit-ai-commit" (builtins.readFile ./lazygit-ai-commit.sh));
              output = "terminal";
            }
            {
              # Lazygit's own switch (space) leaves Neovim's cwd behind.
              key = "<c-g>";
              context = "worktrees";
              description = "Open worktree in the parent Neovim";
              command = ''nvim --server "''${NVIM:?open lazygit from Neovim}" --remote-expr "chdir('{{.SelectedWorktree.Path}}')"'';
              output = "none";
            }
          ];
        };
      };

      ssh = {
        enable = true;
        enableDefaultConfig = false;
        settings."*" = {
          ServerAliveInterval = 60;
          ServerAliveCountMax = 3;
          AddKeysToAgent = "yes";
        };
        # Reuse connections; github.com only, as any process of yours can use an open one.
        settings."github.com" = {
          ControlMaster = "auto";
          ControlPath = "~/.ssh/control-%C";
          ControlPersist = "10m";
        };
      };

      mise = {
        enable = true;
        enableZshIntegration = true;
      };
    };

    omninix.persistence.directories = [
      ".config/github-copilot"
      ".copilot"
      ".local/share/DBeaverData"
      ".local/share/mise"
      ".local/state/lazygit"
      ".local/state/mise"
    ];
  };
}

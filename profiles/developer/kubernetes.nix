# Kubernetes half of profiles.developer: cluster CLIs and the local k3d cluster.
{
  config,
  lib,
  pkgs,
  ...
}: {
  imports = [../../modules/home/session-path.nix];

  config = lib.mkIf config.profiles.developer.enable {
    home.packages = with pkgs; [
      cilium-cli
      fluxcd
      k3d
      krew
      kubectl
      kubectx
      kubernetes-helm
      talosctl
      tilt
      (writeShellScriptBin "k3d-dev" (builtins.readFile ./k3d-dev.sh))
    ];

    programs = {
      k9s = {
        enable = true;
        settings.k9s = {
          # Nix handles updates.
          skipLatestRevCheck = true;
          logger.tail = 500;
        };
      };

      kubecolor = {
        enable = true;
        enableAlias = true;
        enableZshIntegration = true;
      };

      kubeswitch = {
        enable = true;
        enableZshIntegration = true;
      };

      zsh.shellAliases = {
        k = "kubectl";
        kn = "kubens";
        kx = "kubectx";
      };
    };

    home.file.".config/k3d/dev-cluster.yaml".source = ./dev-cluster.yaml;

    home.sessionPathAppend = ["$HOME/.krew/bin"];

    omninix.persistence.directories = [
      ".krew"
      ".kube"
    ];
  };
}

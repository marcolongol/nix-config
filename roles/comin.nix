# GitOps with comin: each host pulls a branch and switches itself. Needs comin's
# NixOS module, plus the repo and trusted signing keys set by the flake using it.
{
  config,
  lib,
  options,
  ...
}: let
  cfg = config.roles.comin;
  inherit (config.services) comin;
in {
  options.roles.comin = {
    enable = lib.mkEnableOption "GitOps deploys with comin";
    url = lib.mkOption {
      type = lib.types.str;
      example = "https://github.com/me/nix-config";
      description = "Flake repository to deploy from.";
    };
    branch = lib.mkOption {
      type = lib.types.str;
      default = "main";
      description = "Branch to deploy.";
    };
    gpgPublicKeyPaths = lib.mkOption {
      type = lib.types.nonEmptyListOf lib.types.str;
      description = "GPG public keys; only commits signed by one of them are deployed.";
    };
    metrics = {
      enable = lib.mkEnableOption "pushing comin's metrics to Prometheus, for hosts that roam or sleep and can't be scraped";
      url = lib.mkOption {
        type = lib.types.str;
        example = "https://metrics.example.com/api/v1/write";
        description = "Prometheus remote-write URL.";
      };
    };
  };

  config = lib.mkIf cfg.enable (lib.mkMerge [
    {
      omninix.requirements = [
        {
          by = "roles.comin";
          option = "services.comin";
          module = "comin's NixOS module (inputs.comin.nixosModules.comin)";
        }
      ];

      # Last deployed commit: comin's guard against rollbacks and rewritten
      # history, which a root wipe would otherwise reset on every boot.
      omninix.persistence.directories = ["/var/lib/comin"];
    }

    (lib.optionalAttrs (options ? services.comin) {
      services.comin = {
        enable = true;
        inherit (cfg) gpgPublicKeyPaths;
        exporter.listen_address = lib.mkIf cfg.metrics.enable "127.0.0.1";
        remotes = [
          {
            name = "origin";
            inherit (cfg) url;
            branches.main.name = cfg.branch;
            # No testing-<host> branch: pushing one would deploy it too.
            branches.testing.name = "";
          }
        ];
      };
    })

    (lib.mkIf cfg.metrics.enable {
      services.vmagent = {
        enable = true;
        remoteWrite.url = cfg.metrics.url;
        extraArgs = ["-httpListenAddr=127.0.0.1:8429"];
        prometheusConfig = {
          global.scrape_interval = "1m";
          scrape_configs = [
            {
              job_name = "comin";
              static_configs = [
                {
                  targets = ["127.0.0.1:${toString comin.exporter.port}"];
                  labels.instance = config.networking.hostName;
                }
              ];
            }
          ];
        };
      };
    })
  ]);
}

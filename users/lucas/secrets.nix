{config, ...}: {
  # Default sops file: secrets/users/lucas.yaml.
  profiles.sops = {
    enable = true;
    dir = ../../secrets;
  };

  sops = {
    # Decrypt with the YubiKey's GPG key.
    gnupg.home = "${config.home.homeDirectory}/.gnupg";
    secrets = {
      dockerhub-auth = {};
      github-pat = {};
      anthropic-api-key = {};
    };
    templates = {
      docker-config = {
        path = "${config.home.homeDirectory}/.docker/config.json";
        content = ''
          {
            "auths": {
              "https://index.docker.io/v1/": {
                "auth": "${config.sops.placeholder.dockerhub-auth}"
              }
            }
          }
        '';
        mode = "0600";
      };
      # gh login rendered from the PAT; don't use `gh auth login/logout`
      gh-hosts = {
        path = "${config.home.homeDirectory}/.config/gh/hosts.yml";
        content = ''
          github.com:
            user: marcolongol
            oauth_token: ${config.sops.placeholder.github-pat}
            git_protocol: https
        '';
        mode = "0600";
      };
    };
  };
}

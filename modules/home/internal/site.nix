# Site configuration for every user: the personal values that the shared
# profiles leave to the flake using them. Names and addresses live in users/<name>.
{
  config,
  lib,
  ...
}: {
  config = lib.mkIf config.profiles.mail.enable {
    # docker-mailserver in the homelab cluster, with logins through Authelia.
    accounts.email.accounts."marcolongo.dev" = {config, ...}: {
      userName = config.address;
      imap = {
        host = "mail.marcolongo.dev";
        port = 993;
        authentication = "xoauth2";
      };
      smtp = {
        host = "mail.marcolongo.dev";
        port = 465;
        authentication = "xoauth2";
      };
      thunderbird = {
        enable = true;
        settings = id:
          lib.concatMapAttrs (name: value: {
            "mail.server.server_${id}.oauth2.${name}" = value;
            "mail.smtpserver.smtp_${id}.oauth2.${name}" = value;
          }) {
            useCustomDetails = true;
            # Key for the saved login; the same on both servers, so one login covers them.
            issuer = "auth.marcolongo.dev";
            issuerIdentifier = "https://auth.marcolongo.dev";
            authorizationEndpoint = "https://auth.marcolongo.dev/api/oidc/authorization";
            tokenEndpoint = "https://auth.marcolongo.dev/api/oidc/token";
            # Authelia matches this exactly; Thunderbird's default has no trailing slash.
            redirectionEndpoint = "http://127.0.0.1/";
            clientId = "thunderbird";
            scopes = "openid offline_access mailbox";
            usePKCE = true;
          };
      };
    };
  };
}

{pkgs, ...}: let
  pubKeys = import ./pubkeys.nix;
  gpgPubKey = pkgs.writeText "lucas-gpg-pubkey.asc" pubKeys.gpg.publicKey;
  name = "Lucas Marcolongo";
  email = "lucas@marcolongo.dev";
  personalSignature = {
    showSignature = "append";
    text = name;
  };
in {
  accounts.email.accounts."marcolongo.dev" = {
    primary = true;
    realName = name;
    address = email;
    signature = personalSignature;
    gpg = {
      # Thunderbird wants the 16-digit key ID, the end of the fingerprint.
      key = builtins.substring 24 16 pubKeys.gpg.fingerprint;
      signByDefault = true;
    };
    # Home Manager has no option for this and sets it to false.
    thunderbird.perIdentitySettings = id: {"mail.identity.id_${id}.attachPgpKey" = true;};
  };

  accounts.email.accounts."live.com" = {
    realName = name;
    address = "lucas_marco@live.com";
    signature = personalSignature;
    flavor = "outlook.office365.com";
    thunderbird.enable = true;
  };

  accounts.email.accounts."teoco.com" = {
    realName = name;
    address = "lucas.marcolongo@teoco.com";
    # Domain must be uppercase until https://bugzilla.mozilla.org/show_bug.cgi?id=2111818 is fixed.
    userName = "US\\marcolongol";
    # On-prem Exchange: no public IMAP/SMTP, and EWS only takes NTLM/Negotiate.
    ews = {
      host = "mail-us.teoco.com";
      serviceDescriptionURL = "https://mail-us.teoco.com/EWS/Exchange.asmx";
      authentication = "ntlm";
      tls.enable = true;
    };
    signature = {
      showSignature = "append";
      htmlFormat = true;
      text = builtins.readFile ./teoco-signature.html;
    };
    thunderbird.enable = true;
  };

  programs = {
    # The secret key is on the YubiKey, which only GnuPG can use.
    thunderbird.profiles.default.withExternalGnupg = true;

    gpg = {
      enable = true;
      publicKeys = [
        {
          source = gpgPubKey;
          trust = "ultimate";
        }
      ];
    };

    git.settings = {
      user = {
        inherit name email;
        signingKey = pubKeys.gpg.fingerprint;
      };
      commit.gpgSign = true;
    };

    # settings replaces matchBlocks; keys are upstream ssh_config directives.
    ssh.settings = {
      # sudo there authenticates against the YubiKey plugged in here; root on a host can use a forwarded agent, so only mine.
      "nixos-*".ForwardAgent = true;
      "github.com".User = "git";
    };
  };
}

# WireGuard split tunnel back to a home network (NetworkManager profile `home`),
# off by default: connect from nm-applet or `nmcli connection up home` when away.
{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.roles.homeVpn;
in {
  options.roles.homeVpn = {
    enable = lib.mkEnableOption "WireGuard tunnel to the home network";
    address = lib.mkOption {
      type = lib.types.str;
      example = "10.200.0.2/32";
      description = "This host's tunnel address, as set for its peer on the home server.";
    };
    endpoint = lib.mkOption {
      type = lib.types.str;
      example = "vpn.example.com:51820";
      description = "Home server's public `host:port`.";
    };
    publicKey = lib.mkOption {
      type = lib.types.str;
      description = "Home server's WireGuard public key.";
    };
    allowedIPs = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      example = ["10.200.0.0/24" "192.168.1.0/24"];
      description = "Networks routed through the tunnel: the tunnel subnet and the home LANs.";
    };
    dns = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [];
      example = ["192.168.1.1"];
      description = "DNS servers to use while the tunnel is up.";
    };
    privateKeyFile = lib.mkOption {
      type = lib.types.str;
      example = "/run/secrets/wg-home-private-key";
      description = "Runtime path to this host's private key, e.g. a sops-nix or agenix secret. Never a Nix path: that would copy the key into the world-readable store.";
    };
    autostart = lib.mkEnableOption "bringing the tunnel up at boot";
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = !(lib.hasPrefix builtins.storeDir cfg.privateKeyFile);
        message = "roles.homeVpn.privateKeyFile is in the Nix store, so the key is world-readable; use a runtime secret path";
      }
    ];

    networking.networkmanager = {
      enable = true;
      ensureProfiles.profiles.home = {
        connection = {
          id = "home";
          type = "wireguard";
          interface-name = "home";
          autoconnect = cfg.autostart;
        };
        # Substituted at runtime from privateKeyFile, see below.
        wireguard.private-key = "$HOME_VPN_PRIVATE_KEY";
        "wireguard-peer.${cfg.publicKey}" = {
          inherit (cfg) endpoint;
          allowed-ips = lib.concatStringsSep ";" cfg.allowedIPs;
          # Keeps the NAT mapping open on hotel/mobile networks.
          persistent-keepalive = 25;
        };
        ipv4 =
          {
            method = "manual";
            address1 = cfg.address;
          }
          // lib.optionalAttrs (cfg.dns != []) {
            dns = lib.concatStringsSep ";" cfg.dns;
            # Sends every lookup to the home resolvers while the tunnel is up.
            dns-search = "~.";
          };
        ipv6.method = "disabled";
      };
    };

    # privateKeyFile holds the bare key, not the KEY=value that environmentFiles needs.
    systemd.services.NetworkManager-ensure-profiles.script = lib.mkBefore ''
      HOME_VPN_PRIVATE_KEY="$(cat ${lib.escapeShellArg cfg.privateKeyFile})"
      export HOME_VPN_PRIVATE_KEY
    '';

    environment.systemPackages = [pkgs.wireguard-tools];
  };
}

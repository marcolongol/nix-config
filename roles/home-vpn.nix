# WireGuard split tunnel back to a home network (wg-quick interface `home`),
# off by default: `systemctl start wg-quick-home` when away.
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

    networking.wg-quick.interfaces.home = {
      address = [cfg.address];
      inherit (cfg) dns privateKeyFile autostart;
      peers = [
        {
          inherit (cfg) endpoint publicKey allowedIPs;
          # Keeps the NAT mapping open on hotel/mobile networks.
          persistentKeepalive = 25;
        }
      ];
    };

    environment.systemPackages = [pkgs.wireguard-tools];
  };
}

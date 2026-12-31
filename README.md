<div align="center">

# ❄️ nix-config

**My NixOS machines and Home Manager setup, as one flake.**<br>
Hyprland on the desktop, colours taken from the wallpaper, and a root that's wiped on every boot.

[![CI](https://img.shields.io/github/actions/workflow/status/marcolongol/nix-config/ci.yaml?branch=main&label=CI&style=for-the-badge)](https://github.com/marcolongol/nix-config/actions/workflows/ci.yaml?query=branch%3Amain)
[![License](https://img.shields.io/github/license/marcolongol/nix-config?style=for-the-badge)](LICENSE)
[![Renovate](https://img.shields.io/badge/renovate-enabled-brightgreen?logo=renovatebot&style=for-the-badge)](https://github.com/marcolongol/nix-config/issues/49)
[![Built with Nix](https://img.shields.io/badge/built%20with-Nix-5277C3?logo=nixos&logoColor=white&style=for-the-badge)](https://nixos.org)
[![nixpkgs](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fraw.githubusercontent.com%2Fmarcolongol%2Fnix-config%2Fmain%2Fflake.lock&query=%24.nodes.nixpkgs.original.ref&label=nixpkgs&logo=nixos&logoColor=white&color=5277C3&style=for-the-badge)](flake.nix)

[Desktop](#desktop) · [Machines](#machines) · [Layout](#layout) · [How it fits](#how-it-fits-together) · [Reuse](#reuse-my-roles) · [Secrets](#secrets) · [YubiKey login](#yubikey-login) · [New machine](#adding-a-machine) · [Day to day](#day-to-day)

<img src=".github/assets/desktop.webp" alt="Hyprland desktop with Neovim, fastfetch and btop, themed from an autumn forest wallpaper" width="100%">

</div>

It's built on [omninix](https://github.com/marcolongol/omninix), which discovers the
directories below and wires hosts, roles, users and profiles together.

> [!NOTE]
> It's a personal config, not a template. Borrow whatever patterns are useful. For a
> starting point of your own, use `nix flake init -t github:marcolongol/omninix`.

## Desktop

| | |
|---|---|
| **Compositor** | [Hyprland](https://hypr.land) through UWSM, configured in Lua |
| **Bar, launcher** | [Waybar](https://github.com/Alexays/Waybar), [Rofi](https://github.com/davatorium/rofi) |
| **Notifications, lock** | SwayNC, hyprlock |
| **Theme** | [Stylix](https://github.com/nix-community/stylix), palette taken from the wallpaper |
| **Terminal, shell** | [Ghostty](https://ghostty.org), zsh, [Starship](https://starship.rs), tmux |
| **Editor, browser** | [nixievim](https://github.com/marcolongol/nixievim), [Zen](https://zen-browser.app) |
| **Login, boot** | SDDM, Limine, Plymouth |

**The wallpaper sets the theme.** It's fixed: `stylix.image` in `modules/nixos/internal/site.nix`
points at one file in [`wallpapers/`](wallpapers). Change that line, and Stylix recolours
everything from the bar to the boot splash to match.
These shots are from `nixos-omen`.

<table>
<tr>
<td><img src=".github/assets/lazygit.webp" alt="lazygit showing a diff next to a file tree of the repo"></td>
<td><img src=".github/assets/launcher.webp" alt="Rofi app launcher open over a terminal"></td>
</tr>
</table>

<details>
<summary><b>⌨️ Keybinds</b></summary>
<br>

| Keys | Action |
|---|---|
| <kbd>Super</kbd> <kbd>Enter</kbd> / <kbd>F</kbd> / <kbd>E</kbd> | Terminal / browser / files |
| <kbd>Super</kbd> <kbd>Space</kbd> | App launcher |
| <kbd>Super</kbd> <kbd>Tab</kbd> | Workspace overview |
| <kbd>Super</kbd> <kbd>H</kbd> <kbd>J</kbd> <kbd>K</kbd> <kbd>L</kbd> | Move focus (<kbd>Shift</kbd> moves the window, <kbd>Ctrl</kbd> resizes it) |
| <kbd>Super</kbd> <kbd>1</kbd> … <kbd>0</kbd> | Go to workspace (<kbd>Shift</kbd> takes the window along) |
| <kbd>Super</kbd> <kbd>C</kbd> / <kbd>V</kbd> | Close / float the window |
| <kbd>Super</kbd> <kbd>P</kbd> | Clipboard history |
| <kbd>Super</kbd> <kbd>W</kbd> / <kbd>B</kbd> / <kbd>X</kbd> | Wi-Fi / Bluetooth / power menu |
| <kbd>Super</kbd> <kbd>Esc</kbd> | Lock |
| <kbd>Ctrl</kbd> <kbd>Alt</kbd> <kbd>S</kbd> | Screenshot a region to the clipboard |

The full list is in [`hyprland.nix`](roles/desktop/home/hyprland.nix).

</details>

## Machines

| Host | What it is | Roles |
|---|---|---|
| `nixos-lt` | Laptop | common, comin, laptop, desktop, gaming, docker, nfsClient, syncthing, impermanent (with root wipe) |
| `nixos-dt` | Desktop, LUKS-encrypted | common, yubikeyLogin, comin, desktop, gaming, docker, nfsClient, syncthing, impermanent (with root wipe) |
| `nixos-omen` | HP Omen 15 laptop, LUKS-encrypted | common, yubikeyLogin, comin, laptop, omenSpace, desktop, gaming, docker, nfsClient, syncthing, homeVpn, impermanent (with root wipe) |
| `nixos-vm` | Throwaway VM for testing | common, comin, desktop, nfsClient |
| `nixos-wsl` | WSL distro, logs in as `lucas` | common, comin |

Every host except `nixos-wsl` also gets the `sops` role, from `modules/nixos/internal/secrets.nix`.

Home Manager also builds standalone for non-NixOS machines:
`home-manager switch --flake .#lucas`.

## Layout

```
flake.nix          inputs + flake-parts with omninix.flakeModules.default
hosts/<name>/      one machine: roles, users, monitors, hardware, disko
roles/             what a machine does (system side, some with a home side)
users/lucas/       who I am: profiles, git/ssh/gpg, personal secrets, pubkeys.nix
profiles/          what a user gets (common, developer, mail, worker)
modules/flake/     flake-parts config: formatter, claude-code package
modules/nixos/     imported into every host (GPU drivers, Surfshark, Cloudflare tunnel)
modules/nixos/internal/  this flake only: identity, secrets, site values, harmony-sase
modules/home/      imported for every user (zsh, starship, tmux, git, direnv, languages)
modules/home/internal/   this flake only: site values, claude-code
packages/          own packages, available as pkgs.<name> (surfshark, harmony-sase)
overlays/          nixpkgs overrides (claude-code)
secrets/           sops files: shared.yaml, <host>.yaml, users/<user>.yaml
wallpapers/        stylix wallpapers
```

Every `.nix` file in these directories is picked up automatically. Adding a role,
profile, package or overlay means adding the file, nothing else. Files under an
`internal/` folder are used here but not exported for other flakes: they read this
flake's inputs or hold values specific to these machines. Third-party modules (disko,
impermanence, stylix, comin, nix-index, sops-nix, omen-space, nixievim, zen) are listed once in
`flake.nix` as `extraNixosModules` / `extraHomeModules`. The `impermanent` and `sops`
pieces come from omninix, picked by name in `extraRoles` / `extraProfiles`.

## How it fits together

```mermaid
flowchart LR
  host["🖥️ hosts/nixos-lt"] -->|enables| roles["🧩 roles/<br>desktop, laptop, docker…"]
  host -->|adds| user["👤 users/lucas"]
  user -->|enables| profiles["🎒 profiles/<br>common, developer…"]
  roles -->|system side| nixos["NixOS"]
  roles -->|home side| home["Home Manager"]
  profiles --> home
```

**Hosts pick roles and users:**

```nix
# hosts/nixos-lt/default.nix
{
  roles = {
    common.enable = true;
    laptop.enable = true;
    desktop.enable = true;
    impermanent = {
      enable = true;
      wipe = {
        enable = true;
        acknowledgeDataLoss = true;
      };
    };
  };

  omninix.hostUsers.lucas = {
    enable = true;
    extraGroups = ["wheel" "networkmanager" "docker"];
  };
}
```

**Users pick profiles:**

```nix
# users/lucas/default.nix
{
  profiles = {
    common.enable = true;
    developer.enable = true;
  };
}
```

Each role and profile declares its own `enable` option, so a typo fails the build and
`nix eval .#nixosConfigurations.nixos-dt.config.roles.docker.enable` tells you what's
on.

**Roles with a user side.** `desktop`, `gaming`, `laptop` and `syncthing` ship their Home
Manager half through `home-manager.sharedModules`. Enabling the role on a host gives every
user on it Waybar, Rofi, MangoHud and so on. There's no matching profile to keep in sync.
Hosts set their monitor layout the same way.

### Roles

| Role | What it does |
|---|---|
| `common` | base system: nix settings, SSH, networking, YubiKey support |
| `comin` | GitOps: pulls `main` and switches the host, signed commits only; optionally pushes its metrics to Prometheus |
| `desktop` | Hyprland (UWSM), SDDM, Pipewire, Stylix; home side: Waybar, Rofi, Zen, scripts |
| `laptop` | power management; home side: battery alerts |
| `yubikeyLogin` | log in, unlock, `sudo` and polkit with a YubiKey's FIDO2 PIN and a touch |
| `omenSpace` | OMEN Space for HP OMEN/Victus laptops: GUI, CLI, daemon and patched `hp-wmi` (fan control, performance profiles) |
| `gaming` | Steam, Proton-GE, GameMode; home side: MangoHud, Discord |
| `docker` | Docker daemon, with automatic pruning |
| `nfsClient` | NFS automounts per active user |
| `syncthing` | Syncs home folders through an always-on hub |
| `homeVpn` | WireGuard split tunnel home (NetworkManager profile `home`), started by hand from nm-applet |
| `impermanent` | omninix's role: `/persist` plus an optional btrfs root wipe on every boot |
| `sops` | omninix's role: finds `<host>.yaml` and `shared.yaml` by name |

### Profiles

| Profile | What it does |
|---|---|
| `common` | everyday tools: zsh, tmux, starship, nixievim, ghostty, btop |
| `developer` | git, direnv, languages (.NET, Go, Node, Python), Kubernetes tools and a k3d cluster, lazygit/lazydocker; claude-code on my machines |
| `mail` | Thunderbird with the ThunderAI add-on, and the accounts from `accounts.email` |
| `worker` | work apps (Remmina, Webex, LibreOffice, Todoist) |
| `sops` | omninix's profile: finds a user's secrets in `users/<user>.yaml` |

## Reuse my roles

The roles, profiles and modules here work in any [omninix](https://github.com/marcolongol/omninix)
flake. They never read this flake's inputs, secrets or personal values; those
live under `internal/` and in `users/lucas`. A piece that needs something you
haven't brought (stylix for the desktop, a server for NFS) says so in an error
when you enable it.

They're opinionated (Hyprland, my keybinds, my tool picks), not personal.

```nix
# your flake.nix
inputs.nix-config = {
  url = "github:marcolongol/nix-config";
  inputs = {
    nixpkgs.follows = "nixpkgs";
    home-manager.follows = "home-manager";
    omninix.follows = "omninix";
  };
};

omninix = {
  # Pick pieces by name; your own roles/, profiles/ and modules win on a clash.
  extraRoles = {inherit (nix-config.roles) common desktop;};
  extraProfiles = {inherit (nix-config.profiles) developer;};
  extraHomeModules = {inherit (nix-config.homeModules) tmux;};
};
```

```nix
# hosts/box/default.nix
{inputs, ...}: {
  imports = [inputs.stylix.nixosModules.stylix];
  roles.common.enable = true;
  roles.desktop.enable = true;
  stylix.image = ./wallpaper.png;
  networking.hostName = "box";
}
```

<details>
<summary><b>What each piece needs from you</b></summary>
<br>

| Piece | You bring |
|---|---|
| `roles.comin` | comin's NixOS module and overlay, `url` and `gpgPublicKeyPaths` |
| `roles.common` | nothing; set your hostname, time zone and any extra ports yourself. comma is on if you import nix-index-database |
| `roles.desktop` | `allowUnfree` (1Password), stylix's NixOS module and `stylix.image`. zen is used if you import its HM module, chromium otherwise |
| `roles.nfsClient` | `server` and `shares` |
| `roles.homeVpn` | `address`, `endpoint`, `publicKey`, `allowedIPs`, and a runtime `privateKeyFile`; `dns` is optional |
| `roles.yubikeyLogin` | `credentials` for every active user; drop their password yourself if the YubiKey should be the only way in |
| `roles.syncthing` | `hub.id` and `folders`; `hub.addresses` is optional |
| `roles.gaming` | `allowUnfree` (Steam, Discord); `openFirewall` opens Steam's ports |
| `roles.docker`, `roles.laptop` | nothing (laptop assumes Intel) |
| `roles.omenSpace` | omen-space's NixOS module, and an HP board its driver supports |
| `profiles.common` | nothing; nixievim if you import its HM module and overlay. Brings zsh, tmux, starship and the Nix tools |
| `profiles.developer` | `allowUnfree` (Copilot CLI) |
| `profiles.mail` | your accounts in `accounts.email.accounts`, with `thunderbird.enable` |
| `profiles.worker` | `allowUnfree` (Webex) |
| `nixosModules.nvidia`, `nixosModules.amd` | off until you set `hardware.nvidia-custom.enable` (needs `allowUnfree`) or `hardware.amd-custom.enable` |
| `nixosModules.surfshark` | `allowUnfree` (the package itself is included) |
| `nixosModules.cloudflare-tunnel` | `tunnelId`, `domain`, and a runtime `credentialsFile` |
| `homeModules.zsh` | nothing; note that it aliases cat, top, du and ps |
| `homeModules.tmux` | nothing; `weather` and `autoAttach` are optional |
| `homeModules.{direnv,git,lang,session-path,starship}` | nothing |

In `extraRoles`, `nfsClient`, `homeVpn`, `omenSpace` and `yubikeyLogin` go by their file names:
`nfs-client`, `home-vpn`, `omen-space` and `yubikey-login`.

</details>

Not shared, under `internal/`: my identity and keys, site values (hostname,
time zone, deploy, NAS, mail server, VPN agents, printer, wallpaper), harmony-sase,
and claude-code.

Pin a revision through your lock. Breaking changes to shared pieces are `!`
commits (`git log --grep '!:'`). Built and tested against omninix `release-26.11`.

## Secrets

[sops-nix](https://github.com/Mic92/sops-nix), an input of this flake, does the
decrypting. omninix doesn't bring it or turn it on; its optional `sops` role and profile
only find the files in `secrets/` by name. `modules/nixos/internal/secrets.nix` enables
the role and sets the login password, and `users/lucas/secrets.nix` enables the profile.

| File | Decrypted by | Holds |
|---|---|---|
| `secrets/shared.yaml` | `nixos-lt`, `nixos-dt`, `nixos-omen` (SSH host key, as age), and me (YubiKey GPG) | secrets all hosts need |
| `secrets/<host>.yaml` | that host, and me | the host's own secrets (its default sops file) |
| `secrets/users/lucas.yaml` | the same three hosts, and me | my login password (`hashed-password`, only used by `nixos-lt`), plus Home Manager secrets |

Who can decrypt what is in [`.sops.yaml`](.sops.yaml). `nixos-vm` and `nixos-wsl` have no
key there: the VM uses a throwaway password, and WSL keeps the `sops` role off,
so `lucas` has no password until you run `wsl -u root passwd lucas`.

Home Manager secrets decrypt at login through the YubiKey. Without the key plugged in they stay empty until
`systemctl --user start sops-nix.service`.

Users are immutable (`users.mutableUsers = false`) on every host with the `sops` role.

## YubiKey login

`nixos-omen` and `nixos-dt` have no login password (`roles.yubikeyLogin`). The greeter, lock
screen, `sudo` and polkit take the YubiKey's FIDO2 PIN and a touch. `sudo` tries the YubiKey's
GPG key first, which also works over SSH through agent forwarding.

Elsewhere, `sudo` and the lock screen accept the YubiKey through `pam_ssh_agent_auth`, with the
password as fallback. That part is in `modules/nixos/internal/identity.nix`.

**Adding a key.** Plug in only that key, then:

1. Set a FIDO2 PIN if it has none: `ykman fido access change-pin`.
2. In `nix shell nixpkgs#pam_u2f`, run the `pamu2fcfg` command from `users/lucas/pubkeys.nix`.
   Add its output there under `u2f`, without the leading colon. One registration works on every host.
3. On each LUKS host, enroll it for the disk too, using the LUKS passphrase:
   `sudo systemd-cryptenroll --fido2-device=auto <LUKS partition>`.

**Removing a lost key.** Delete its line under `u2f`. On each LUKS host, find its slot with
`sudo systemd-cryptenroll <LUKS partition>`, then run that again with `--wipe-slot=<slot>`.
Never wipe the `password` slot: that's the passphrase.

> [!CAUTION]
> `ykman fido reset` voids the key's logins, disk unlock and passkeys. Never run it on a key in use.

**Stuck at the lock screen?** After three wrong PINs in a row the key refuses even the right one:
unplug it, plug it back in and try again. Otherwise press <kbd>Ctrl</kbd> <kbd>Alt</kbd> <kbd>F3</kbd>,
log in as `lucas` with the key and run `pkill -USR1 hyprlock`.

<details>
<summary><b>Every key lost</b></summary>
<br>

You need the LUKS passphrase and a NixOS ISO. Boot entries from before the switch still take the
password, but they get cleaned up over time.

1. Boot the ISO, clone this repo, and in `hosts/<name>/default.nix` turn off `yubikeyLogin` and
   `comin`. With `comin` on, the host would go back to `main` and drop the password again.
2. Mount the disks and reinstall the system. Use `--mode mount`: the other modes can erase the disk.
   ```bash
   sudo disko --mode mount hosts/<name>/disko-config.nix
   sudo nixos-install --no-root-passwd --flake .#<name>
   ```
3. Reboot, unlock the disk with the passphrase and log in with the password behind
   `hashed-password` in `secrets/users/lucas.yaml`.
4. Register a new key, then turn both roles back on. If the GPG key is gone too, replace it in
   `pubkeys.nix` and `.sops.yaml` first: `comin` only accepts commits signed with it.

</details>

## Impermanence

`nixos-lt`, `nixos-dt` and `nixos-omen` throw away their root on every boot. Only what's in
`/persist` survives; old roots are kept for 30 days in case something was missed.
Anything that needs to stick is declared next to the config that
uses it:

```nix
omninix.persistence.directories = [".config/remmina"]; # in a user or profile
omninix.persistence.directories = ["/var/lib/docker"]; # in a host or role
```

How the wipe works, its safety checks, and live-USB recovery:
[omninix docs/impermanence.md](https://github.com/marcolongol/omninix/blob/main/docs/impermanence.md).

## Adding a machine

> [!WARNING]
> On a machine that's already running, copy its SSH host keys into `/persist` **before**
> enabling `impermanent`. Without them sops can't decrypt the password and you're locked
> out. Follow omninix's
> [rollout steps](https://github.com/marcolongol/omninix/blob/main/docs/impermanence.md#rolling-it-out-on-a-running-machine-%EF%B8%8F).

<details>
<summary><b>Show the six steps</b></summary>
<br>

1. **Host config.** Create `hosts/<name>/default.nix` plus `disko-config.nix`,
   copying from `nixos-lt`. Start **without** `impermanent.wipe`.
2. **Secrets.** Add a placeholder age key and a `creation_rules` entry for the host in
   `.sops.yaml`, then create `secrets/<name>.yaml` with `sops` if the host needs its own secrets.
   Push a signed commit: comin ignores unsigned ones.
3. **Install** from a NixOS ISO:
   ```bash
   sudo disko --mode disko hosts/<name>/disko-config.nix
   sudo nixos-generate-config --no-filesystems --root /mnt
   cp /mnt/etc/nixos/hardware-configuration.nix hosts/<name>/hardware-config.nix
   sudo nixos-install --flake .#<name>
   ```
4. **Real host key.** The password can't decrypt yet, so log in over SSH with the YubiKey
   and run
   `nix run nixpkgs#ssh-to-age -- -i /persist/etc/ssh/ssh_host_ed25519_key.pub`.
   Then, on a machine with the YubiKey:
   - put that key in `.sops.yaml` in place of the placeholder, and list the host under
     `shared.yaml` and `users/lucas.yaml`;
   - run `sops updatekeys` on `shared.yaml`, `<name>.yaml` and `users/lucas.yaml`;
   - push another signed commit.
5. **Then the wipe.** The `impermanent` role already keeps the SSH host keys and
   `/etc/machine-id` in `/persist`. Reboot, check that the password works and that
   `sudo ls /run/secrets-for-users` lists it, then enable `impermanent.wipe`.
6. **YubiKey login last**, and only on an encrypted disk. Set the Login keyring's password to
   blank, as nothing types it at login any more, then enable `yubikeyLogin`. It removes the
   password, so try it with `sudo nixos-rebuild test --flake .#<name>` before pushing.

</details>

## Day to day

```bash
nh os switch .                  # apply locally
nix flake check                 # what CI runs, plus `nix fmt -- --check .`
nix fmt                         # alejandra
nixos-rebuild build-vm --flake .#nixos-vm
```

- **Deploys:** comin on each host pulls `main` and switches by itself, but only to
  commits signed with my key. PRs, Renovate's included, are therefore merged locally with
  a signed fast-forward, not with GitHub's button.
- **Updates:** Renovate opens PRs for flake inputs, GitHub Actions, Claude Code and the k3d
  cluster image; nothing automerges.
- **CI:** PRs and pushes to `main` check the flake and formatting and evaluate the
  standalone Home Manager config. Pushes that touch `flake.lock`, `roles/common.nix` or
  the WSL host also build the WSL tarball. Each PR gets a comment listing the
  packages it changes per host.
- **Review:** Claude reviews each PR once, and answers when mentioned in a comment.

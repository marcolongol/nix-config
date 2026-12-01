# zen, configured only when its HM module is imported (zen-browser's
# homeModules; this flake does it via extraHomeModules).
{
  lib,
  options,
  pkgs,
  ...
}: {
  config = lib.optionalAttrs (options ? programs.zen-browser) {
    programs.zen-browser = {
      enable = true;
      profiles.default.settings = {
        "dom.webgpu.enabled" = true;
        "gfx.webgpu.ignore-blocklist" = true;
        # The role ships 1Password for logins.
        "signon.rememberSignons" = false;
        "devtools.cache.disabled" = true;
        "devtools.webconsole.persistlog" = true;
        "devtools.netmonitor.ui.default-raw-response" = true;
      };
      nativeMessagingHosts = [pkgs.firefoxpwa];
      policies = let
        mkExtensionSettings = builtins.mapAttrs (_: pluginId: {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/${pluginId}/latest.xpi";
          installation_mode = "force_installed";
        });
      in {
        ExtensionSettings = mkExtensionSettings {
          "{d7742d87-e61d-4b78-b8a1-b469842139fa}" = "vimium-ff";
          "{d634138d-c276-4fc8-924b-40a0ea21d284}" = "1password-x-password-manager";
          "{cf3dba12-a848-4f68-8e2d-f9fadc0721de}" = "google-lighthouse";
          "extension@redux.devtools" = "reduxdevtools";
        };
      };
    };

    stylix.targets.zen-browser.profileNames = ["default"];

    xdg.mimeApps.enable = true;
    xdg.mimeApps.defaultApplications = {
      "text/html" = "zen-beta.desktop";
      "text/xml" = "zen-beta.desktop";
      "application/xhtml+xml" = "zen-beta.desktop";
      "application/vnd.mozilla.xul+xml" = "zen-beta.desktop";
      "x-scheme-handler/http" = "zen-beta.desktop";
      "x-scheme-handler/https" = "zen-beta.desktop";
    };

    omninix.persistence.directories = [
      ".config/zen"
    ];
  };
}

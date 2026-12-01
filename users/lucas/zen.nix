# Applies where the desktop role enables zen.
{
  programs.zen-browser = {
    policies.Homepage = {
      URL = "https://homepage.marcolongo.dev";
      Locked = true;
      StartPage = "homepage";
    };

    # Spaces, pins and containers are owned here; ones made in the zen UI are wiped on switch.
    profiles.default = {
      settings = {
        "browser.download.useDownloadDir" = true;
        "browser.download.deletePrivate" = true;
        "privacy.clearOnShutdown_v2.formdata" = true;
        "findbar.highlightAll" = true;
        "sidebar.visibility" = "hide-launcher";
        "network.trr.mode" = 2;
        "network.trr.uri" = "https://mozilla.cloudflare-dns.com/dns-query";
      };

      containersForce = true;
      containers = {
        Personal = {
          id = 1;
          icon = "fingerprint";
          color = "blue";
        };
        Work = {
          id = 2;
          icon = "briefcase";
          color = "orange";
        };
        Banking = {
          id = 3;
          icon = "dollar";
          color = "green";
        };
        Shopping = {
          id = 4;
          icon = "cart";
          color = "pink";
        };
      };

      spacesForce = true;
      # id kept from nixos-lt so its open tabs survive.
      spaces.Space.id = "2ebc6243-b0c7-4fcf-96cc-b4c6dd9a6b24";

      pinsForce = true;
      pinsForceAction = "remove";
      pins = {
        WhatsApp = {
          id = "185c9eac-d7f2-4d4c-bbb1-d8aa1710c914";
          url = "https://web.whatsapp.com/";
          isEssential = true;
          position = 100;
        };
        Webex = {
          id = "88c6052a-35c5-4429-aa0f-c645437832a4";
          url = "https://web.webex.com/spaces/aHR0cHM6Ly9jb252LWEud2J4Mi5jb20vY29udmVyc2F0aW9uL2FwaS92MS9jb252ZXJzYXRpb25zLzc0ZGQ4NDMwLWRiZDctMTFlZS1iZmM4LTFkYjdlN2I4YjEzOA==";
          isEssential = true;
          position = 101;
        };
        Jira = {
          id = "927436f6-872b-40ab-bf2e-91521f17d955";
          url = "https://teocojiracloud.atlassian.net/jira/software/projects/SMARTCKTS/boards/92?filter=&groupBy=subtask";
          isEssential = true;
          position = 102;
        };
        Confluence = {
          id = "73efe7f4-fdbd-4cfc-a3b8-405b1beafba2";
          url = "https://teococonfluencecloud.atlassian.net/wiki/spaces/CktMgt/pages/24117361/Build+Notes+Conductor+Smart+Circuit+Jenkins";
          isEssential = true;
          position = 103;
        };
      };
    };
  };
}

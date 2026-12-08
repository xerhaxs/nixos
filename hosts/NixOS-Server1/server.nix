{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

{
  services.getty.autologinUser = null;

  nixos.virtualisation.podman.enable = true;

  nixos.server.network.nginx.domain = config.nixos.site.homeDomain;

  nixos.server = {
    entertainment = {
      jellyfin.enable = true;
      lidarr.enable = true;
      nzbhydra2.enable = true;
      radarr.enable = true;
      readarr.enable = true;
      sabnzbd.enable = true;
      sonarr.enable = true;
    };
    fileshare = {
      samba.enable = true;
      share.enable = true;
      webdav.enable = true;
    };
    # Windows installers in German and English, see nixosModules/server/game/README.md
    game.gogrepoc.enable = true;
    management = {
      cockpit.enable = true;
      glance = {
        enable = true;
        calendar.enable = true;
        homeassistant = {
          enable = true;
          # House consumption (W), PV generation (W), battery charge (%).
          entities = [
            "sensor.goodwe_house_consumption"
            "sensor.goodwe_pv_power"
            "sensor.goodwe_battery_state_of_charge"
          ];
        };
        jellyfin.enable = true;
        miniflux.enable = true;
      };
      homeassistant.enable = true;
      update-check.enable = true;
      homebox.enable = true;
      monitoring.enable = true;
    };
    network = {
      mullvad-server.enable = true;
      nginx.enable = true;
      pihole.enable = true;
      unbound.enable = true;
    };
    sync = {
      forgejo.enable = true;
      linkwarden.enable = true;
      radicale.enable = true;
    };
    tools = {
      comfyui.enable = true;
      invidious.enable = true;
      kiwix = {
        enable = true;
        # OpenStreetMap of Germany (StreetZim); newer builds: https://archive.org/details/streetzim-germany
        zimUrls.osm-germany = "https://archive.org/download/streetzim-germany/osm-germany-2026-10-23b.zim";
        updateInterval = "monthly";
      };
      languagetool.enable = true;
      libreddit.enable = true;
      libretranslate.enable = true;
      networkingtoolbox.enable = true;
      ollama = {
        enable = true;
        gpu = "intel";
      };
      searxng.enable = true;
    };
  };
}

{
  config,
  lib,
  pkgs,
  ...
}:

{
  users.groups = {
    api.gid = 998;
    forgejo.gid = 976;
    games.gid = 547;
    gogrepoc.gid = 544;
    grafana.gid = 972;
    hass.gid = 286;
    homebox.gid = 969;
    jellyfin.gid = 996;
    kiwix.gid = 543;
    lidarr.gid = 306;
    linkwarden.gid = 970;
    matter-server.gid = 545;
    media.gid = 546;
    nzbhydra2.gid = 994;
    ollama.gid = 993;
    otbr.gid = 973;
    postgres.gid = 71;
    prometheus.gid = 255;
    radarr.gid = 275;
    radicale.gid = 990;
    readarr.gid = 989;
    sabnzbd.gid = 986;
    share.gid = 984;
    sonarr.gid = 274;
    syncthing.gid = 237;
    tmjf.gid = 980;
    webdav.gid = 322;
  };

  users.users = {
    admin = {
      uid = 1000;
      extraGroups = [
        "games"
        "media"
        "share"
      ];
    };

    forgejo.uid = 979;

    gogrepoc.uid = 544;

    grafana.uid = 196;

    hass.uid = 286;

    homebox.uid = 976;

    jellyfin = {
      uid = 996;
      extraGroups = [
        "media"
        "render"
        "video"
      ];
    };

    jf.uid = 995;

    kiwix = {
      uid = 543;
      group = "kiwix";
    };

    lidarr = {
      uid = 306;
      extraGroups = [ "media" ];
    };

    linkwarden.uid = 970;

    matter-server = {
      isSystemUser = true;
      uid = 545;
      group = "matter-server";
    };

    meli.uid = 994;

    nzbhydra2.uid = 991;

    ollama = {
      uid = 990;
      extraGroups = [
        "render"
        "video"
      ];
    };

    postgres.uid = 71;

    prometheus.uid = 255;

    radarr = {
      uid = 275;
      extraGroups = [ "media" ];
    };

    radicale.uid = 989;

    readarr = {
      uid = 988;
      extraGroups = [ "media" ];
    };

    sabnzbd = {
      uid = 986;
      extraGroups = [ "media" ];
    };

    syncthing = {
      uid = 237;
      extraGroups = [ "share" ];
    };

    sonarr = {
      uid = 274;
      extraGroups = [ "media" ];
    };

    webdav.uid = 322;
  };
}

{
  config,
  lib,
  pkgs,
  userName,
  ...
}:

let
  cfg = config.nixos.server.fileshare.share;

  # Personal data and backups belong to share (jf, meli, Syncthing, admin), the media folders to
  # media (Jellyfin, SABnzbd, the *arr services), the game installers to games (gogrepoc). setgid:
  # new files keep the group of the folder.
  shareDirs = {
    backup = "share";
    document = "share";
    games = "games";
    jf = "share";
    meli = "share";
    music = "media";
    photo = "media";
    video = "media";
  };
in

{
  options.nixos = {
    server.fileshare.share = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        example = true;
        description = "Enable file sharing systems.";
      };
      path = lib.mkOption {
        type = lib.types.str;
        default = "/srv/share";
        example = "/srv/share";
        description = "Set share path.";
      };
      serviceAccess = lib.mkOption {
        type = lib.types.functionTo (lib.types.attrsOf lib.types.anything);
        readOnly = true;
        default = dirs: {
          TemporaryFileSystem = "${cfg.path}:ro";
          BindPaths = map (dir: "${cfg.path}/${dir}") dirs;
        };
        defaultText = lib.literalExpression ''dirs: { TemporaryFileSystem = "<path>:ro"; BindPaths = <path>/<dir>; }'';
        description = "serviceConfig that shows a service only the listed folders of the share path (serviceConfig = serviceAccess [ \"video\" ] // { ... }), the group permissions still apply inside.";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.tmpfiles.rules = lib.mapAttrsToList (
      dir: group: "d ${cfg.path}/${dir} 2770 root ${group} -"
    ) shareDirs;

    users.groups = {
      api = { };
      games = { };
      media = { };
      share = { };
      tmjf = { };
    };

    # On a host where jf is the login user (portable host) the share groups are added to that user.
    users.users = {
      jf =
        if userName == "jf" then
          {
            extraGroups = [
              "games"
              "media"
              "share"
              "tmjf"
            ];
          }
        else
          {
            isSystemUser = true;
            group = "share";
            extraGroups = [
              "games"
              "media"
              "tmjf"
            ];
          };
      meli = {
        isSystemUser = true;
        group = "share";
        extraGroups = [
          "games"
          "media"
          "tmjf"
        ];
      };
    };
  };
}

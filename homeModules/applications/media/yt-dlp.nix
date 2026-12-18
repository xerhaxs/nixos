{
  config,
  lib,
  pkgs,
  ...
}:

{
  options.homeManager = {
    applications.media.yt-dlp = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        example = true;
        description = "Enable yt-dlp.";
      };
    };
  };

  config = lib.mkIf config.homeManager.applications.media.yt-dlp.enable {
    programs.yt-dlp = {
      enable = true;
      # yt-dlp does not know LibreWolf, it reads the profile as Firefox. LibreWolf deletes cookies on
      # exit, logins (YouTube) are only there while it runs.
      settings = lib.mkIf config.programs.librewolf.enable {
        cookies-from-browser = "firefox:${config.home.homeDirectory}/${config.programs.librewolf.profilesPath}/default";
      };
    };
  };
}

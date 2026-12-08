{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:

{
  options.homeManager = {
    applications.education.comaps = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        example = true;
        description = "Enable CoMaps (offline maps with search and routing, maps are downloaded per region in the app).";
      };
    };
  };

  config = lib.mkIf config.homeManager.applications.education.comaps.enable {
    home.packages = with pkgs; [
      comaps
    ];

    home.persistence."/persistent" = lib.mkIf osConfig.nixos.disko.disko-luks-btrfs-tmpfs.enable {
      directories = [
        ".config/CoMaps"
        ".local/share/CoMaps"
      ];
    };
  };
}

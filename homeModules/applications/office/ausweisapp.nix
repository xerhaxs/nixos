{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:

{
  options.homeManager = {
    applications.office.ausweisapp = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        example = true;
        description = "Enable AusweisApp (online ID function of the German ID card). Only takes effect together with nixos.userEnvironment.ausweisapp.enable (firewall port for the smartphone as card reader).";
      };
    };
  };

  config =
    lib.mkIf
      (
        config.homeManager.applications.office.ausweisapp.enable
        && (osConfig.nixos.userEnvironment.ausweisapp.enable or false)
      )
      {
        home.packages = with pkgs; [
          ausweisapp
        ];

        # Settings (AusweisApp2.conf, paired smartphones); the cache is downloaded again.
        home.persistence."/persistent" = lib.mkIf osConfig.nixos.disko.disko-luks-btrfs-tmpfs.enable {
          directories = [
            ".config/AusweisApp"
          ];
        };
      };
}

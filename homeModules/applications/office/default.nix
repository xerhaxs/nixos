{
  config,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    ./ausweisapp.nix
    ./financial.nix
    ./kile.nix
    ./kmymoney.nix
    ./office.nix
    ./okular.nix
    ./skanpage.nix
  ];

  options.homeManager = {
    applications.office = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        example = true;
        description = "Enable office modules bundle.";
      };
    };
  };

  config = lib.mkIf config.homeManager.applications.office.enable {
    homeManager.applications.office = {
      ausweisapp.enable = true;
      financial.enable = true;
      kile.enable = true;
      kmymoney.enable = true;
      office.enable = true;
      okular.enable = true;
      skanpage.enable = true;
    };
  };
}

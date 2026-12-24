{
  config,
  lib,
  userName,
  ...
}:

let
  cfg = config.nixos.userEnvironment.ausweisapp;
  # The app itself comes from the Home Manager module; both have to be enabled.
  userEnabled =
    config.home-manager.users.${userName}.homeManager.applications.office.ausweisapp.enable or false;
in
{
  options.nixos = {
    userEnvironment.ausweisapp = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        example = true;
        description = "Open the firewall for AusweisApp (smartphone as card reader). Only takes effect together with homeManager.applications.office.ausweisapp.enable, which also requires this option.";
      };
    };
  };

  config = lib.mkIf (cfg.enable && userEnabled) {
    # Smartphone as card reader: the phone announces itself by UDP broadcast on this port
    # (same as programs.ausweisapp.openFirewall, without the second copy of the package), only
    # needed at home.
    nixos.system.networking.lan.allowedUDPPorts = [ 24727 ];
  };
}

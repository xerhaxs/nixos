{
  config,
  lib,
  pkgs,
  userName,
  ...
}:

{
  options.nixos = {
    userEnvironment.io.printing = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        example = true;
        description = "Enable printing.";
      };
    };
  };

  config = lib.mkIf config.nixos.userEnvironment.io.printing.enable {
    services.printing = {
      enable = true;
      startWhenNeeded = false;
      # No own printers are shared, nothing to advertise.
      browsing = false;
      # cups-browsed (default with Avahi) turns printers announced in the network into queues, the
      # attack surface of the 2024 CUPS vulnerabilities. CUPS finds IPP Everywhere/AirPrint printers
      # through Avahi itself and creates a temporary queue when printing.
      browsed.enable = false;
      openFirewall = false;
      drivers = with pkgs; [
        #cups-kyocera-ecosys-m2x35-40-p2x35-40dnw
      ];
    };

    services.avahi = {
      enable = true;
      nssmdns4 = true;
      nssmdns6 = true;
      openFirewall = false;
    };
    # mDNS only answers in the home LAN, in foreign networks the host announces nothing.
    nixos.system.networking.lan.allowedUDPPorts = [ 5353 ];

    hardware.sane = {
      enable = true;
      openFirewall = false;
      extraBackends = [ pkgs.sane-airscan ];
      disabledDefaultBackends = [ "escl" ];
    };

    services.udev.packages = [ pkgs.sane-airscan ];

    services.ipp-usb.enable = true;

    users.users."${userName}" = {
      extraGroups = [
        "scanner"
        "lp"
      ];
    };

    environment.persistence."/persistent" = lib.mkIf config.nixos.disko.disko-luks-btrfs-tmpfs.enable {
      directories = [
        "/var/lib/cups"
      ];
    };
  };
}

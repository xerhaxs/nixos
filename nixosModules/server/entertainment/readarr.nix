{
  config,
  lib,
  pkgs,
  ...
}:

{
  options.nixos = {
    server.entertainment.readarr = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        example = true;
        description = "Enable Readarr.";
      };
    };
  };

  config = lib.mkIf config.nixos.server.entertainment.readarr.enable {
    services.readarr = {
      enable = true;
      openFirewall = false;
      user = "readarr";
      group = "readarr";
      settings = {
        server = {
          bindaddress = "127.0.0.1";
          port = 8787;
        };

        update = {
          mechanism = "external";
          automatically = false;
        };

        log = {
          analyticsEnabled = false;
        };
      };
      dataDir = "${config.nixos.server.dataDir}/readarr/";
    };

    # Downloads and the library are both in the video share.
    systemd.services.readarr.serviceConfig =
      config.nixos.system.hardening.unitHardening
      // config.nixos.server.fileshare.share.serviceAccess [ "video" ]
      // {
        UMask = "0007";
      };

    services.nginx = {
      virtualHosts = {
        "readarr.${config.nixos.server.network.nginx.domain}" = {
          forceSSL = true;
          enableACME = true;
          acmeRoot = null;
          kTLS = true;
          http2 = true;
          locations."/" = {
            proxyPass = "http://127.0.0.1:8787";
          };
        };
      };
    };
  };
}

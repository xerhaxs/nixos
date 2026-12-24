{
  config,
  lib,
  pkgs,
  ...
}:

{
  options.nixos = {
    server.entertainment.nzbhydra2 = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        example = true;
        description = "Enable NZBHydra2.";
      };
    };
  };

  config = lib.mkIf config.nixos.server.entertainment.nzbhydra2.enable {
    services.nzbhydra2 = {
      enable = true;
      openFirewall = false;
      dataDir = "${config.nixos.server.dataDir}/nzbhydra2";
    };

    # Only talks to the indexers and hands NZBs to SABnzbd over its API, no share needed.
    systemd.services.nzbhydra2.serviceConfig =
      config.nixos.server.fileshare.share.serviceAccess [ ]
      // {
        UMask = "0007";
      };

    services.nginx = {
      virtualHosts = {
        "nzbhydra.${config.nixos.server.network.nginx.domain}" = {
          forceSSL = true;
          enableACME = true;
          acmeRoot = null;
          kTLS = true;
          http2 = true;
          locations."/" = {
            proxyPass = "http://127.0.0.1:5076";
          };
        };
      };
    };
  };
}

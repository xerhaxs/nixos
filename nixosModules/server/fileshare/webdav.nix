{
  config,
  lib,
  pkgs,
  ...
}:

{
  options.nixos = {
    server.fileshare.webdav = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        example = true;
        description = "Enable Webdav file share.";
      };
    };
  };

  config = lib.mkIf config.nixos.server.fileshare.webdav.enable {
    sops.secrets."webdav-share/user-jf".restartUnits = [ "webdav.service" ];

    systemd.services.webdav.serviceConfig = config.nixos.system.hardening.unitHardening // {
      EnvironmentFile = [
        config.sops.secrets."webdav-share/user-jf".path
      ];
      ProtectSystem = "strict";
      ReadWritePaths = [ "${config.nixos.server.dataDir}/webdav" ];
    };
    # Files of jf, only for the service.
    systemd.tmpfiles.rules = [
      "d ${config.nixos.server.dataDir}/webdav 0700 webdav webdav -"
      "d ${config.nixos.server.dataDir}/webdav/jf 0700 webdav webdav -"
    ];

    services.webdav = {
      enable = true;
      user = "webdav";
      group = "webdav";
      settings = {
        address = "127.0.0.1";
        port = 9123;
        behindProxy = true;
        permissions = "none";
        users = [
          {
            username = "jf";
            password = "{env}ENV_PASSWORD";
            directory = "${config.nixos.server.dataDir}/webdav/jf";
            permissions = "CRUD";
          }
        ];
      };
    };

    services.nginx = {
      virtualHosts = {
        "dav.${config.nixos.server.network.nginx.domain}" = {
          forceSSL = true;
          enableACME = true;
          acmeRoot = null;
          kTLS = true;
          http2 = true;
          locations."/" = {
            proxyPass = "http://127.0.0.1:9123";
          };
        };
        "webdav.${config.nixos.server.network.nginx.domain}" = {
          forceSSL = true;
          enableACME = true;
          acmeRoot = null;
          kTLS = true;
          http2 = true;
          locations."/" = {
            proxyPass = "http://127.0.0.1:9123";
          };
        };
      };
    };
  };
}

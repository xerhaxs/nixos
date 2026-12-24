{
  config,
  lib,
  pkgs,
  ...
}:

{
  options.nixos = {
    server.entertainment.jellyfin = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        example = true;
        description = "Enable Jellyfin.";
      };
    };
  };

  config = lib.mkIf config.nixos.server.entertainment.jellyfin.enable {
    services.jellyfin = {
      enable = true;
      openFirewall = false;
      user = "jellyfin";
      group = "jellyfin";
      dataDir = "${config.nixos.server.dataDir}/jellyfin";
      forceEncodingConfig = false;
      hardwareAcceleration = {
        enable = true;
        device = "/dev/dri/renderD129";
        type = "qsv";
      };

      transcoding = {
        encodingPreset = "auto";
        throttleTranscoding = false;
        threadCount = 4;
        maxConcurrentStreams = 0;
        enableToneMapping = true;
        enableSubtitleExtraction = true;
        enableIntelLowPowerEncoding = false;
        deleteSegments = true;

        enableHardwareEncoding = true;
        hardwareEncodingCodecs = {
          hevc = true;
          av1 = true;
        };

        hardwareDecodingCodecs = {
          vp9 = true;
          vp8 = true;
          vc1 = true;
          mpeg2 = true;
          hevcRExt12bit = true;
          hevcRExt10bit = true;
          hevc10bit = true;
          hevc = true;
          h264 = true;
          av1 = true;
        };

        h265Crf = 28;
        h264Crf = 23;
      };
    };

    # PrivateUsers (nixpkgs default) drops the supplementary group media, the media folders are only
    # accessible through it (imports failed with "path does not exist or is not accessible").
    systemd.services.jellyfin.serviceConfig =
      config.nixos.server.fileshare.share.serviceAccess [
        "music"
        "photo"
        "video"
      ]
      // {
        UMask = lib.mkForce "0007";
        PrivateUsers = lib.mkForce false;
        # .NET sizes its heap by the memory it sees: without a limit the guide refresh (XMLTV) grew to
        # 105 GB and pushed Server1 into swap. The garbage collector follows the cgroup limit; ffmpeg
        # runs in the same cgroup, cached file pages are reclaimed and do not count against it.
        MemoryMax = "32G";
      };

    environment.systemPackages = with pkgs; [
      jellyfin
      jellyfin-web
      jellyfin-ffmpeg
    ];

    services.nginx = {
      virtualHosts = {
        "jellyfin.${config.nixos.server.network.nginx.domain}" = {
          forceSSL = true;
          enableACME = true;
          acmeRoot = null;
          kTLS = true;
          http2 = true;
          locations."/" = {
            proxyPass = "http://127.0.0.1:8096";
            extraConfig = ''
              proxy_buffering off;
              proxy_request_buffering off;
              proxy_read_timeout 3600s;
              proxy_send_timeout 3600s;
              proxy_connect_timeout 3600s;

              client_max_body_size 256G;

              proxy_http_version 1.1;
            '';
          };
        };
      };
    };

  };
}

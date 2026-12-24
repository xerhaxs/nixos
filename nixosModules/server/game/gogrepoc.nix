{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.nixos.server.game.gogrepoc;
  stateDir = "${config.nixos.server.dataDir}/gogrepoc";
  filters = [
    "-os"
  ]
  ++ cfg.os
  ++ [ "-lang" ]
  ++ cfg.languages;
in

{
  options.nixos = {
    server.game.gogrepoc = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        example = true;
        description = "Enable gogrepoc: downloads new and updated GOG installers (with DLCs, without extras) of the account. Login once by hand (README).";
      };

      directory = lib.mkOption {
        type = lib.types.str;
        default = "${config.nixos.server.fileshare.share.path}/games/GoG_Games";
        description = "Folder with one subfolder per game.";
      };

      os = lib.mkOption {
        type = lib.types.listOf (
          lib.types.enum [
            "windows"
            "linux"
            "mac"
          ]
        );
        default = [ "windows" ];
        description = "Operating systems of the installers.";
      };

      languages = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [
          "de"
          "en"
        ];
        description = "Languages of the installers.";
      };

      interval = lib.mkOption {
        type = lib.types.str;
        default = "Sun 03:00";
        description = "OnCalendar of the update.";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    users.users.gogrepoc = {
      isSystemUser = true;
      group = "gogrepoc";
      extraGroups = [ "games" ];
      home = stateDir;
    };
    users.groups.gogrepoc = { };

    systemd.services.gogrepoc = {
      description = "Download new and updated GOG installers";
      wants = [ "network-online.target" ];
      after = [ "network-online.target" ];
      startAt = cfg.interval;
      # Skipped until the login has created the token.
      unitConfig.ConditionPathExists = "${stateDir}/gog-token.dat";
      serviceConfig =
        config.nixos.system.hardening.unitHardening
        // config.nixos.server.fileshare.share.serviceAccess [ "games" ]
        // {
          Type = "oneshot";
          User = "gogrepoc";
          Group = "gogrepoc";
          WorkingDirectory = stateDir;
          # The game folders belong to the group games (setgid), new files stay readable over SMB.
          UMask = "0007";
          Nice = 10;
          IOSchedulingClass = "idle";
        };
      script = ''
        ${lib.getExe pkgs.gogrepoc} update ${lib.escapeShellArgs filters}
        ${lib.getExe pkgs.gogrepoc} download ${lib.escapeShellArg cfg.directory} -skipextras ${lib.escapeShellArgs filters}
      '';
    };

    systemd.timers.gogrepoc.timerConfig.Persistent = true;

    systemd.tmpfiles.rules = [
      "d ${stateDir} 0700 gogrepoc gogrepoc -"
    ];

    environment.systemPackages = [
      pkgs.gogrepoc
    ];
  };
}

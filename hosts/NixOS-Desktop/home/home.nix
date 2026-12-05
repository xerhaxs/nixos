{
  config,
  lib,
  pkgs,
  plasma-manager,
  ...
}:

{
  imports = [
    plasma-manager.homeModules.plasma-manager
  ];

  programs.plasma = {
    # Idle: lock after 15 minutes, displays (LG and Denon) off 5 minutes later, standby after 30.
    # All three are skipped while sleep and screen locking are blocked manually in the battery applet.
    kscreenlocker = {
      autoLock = true;
      timeout = 15;
    };
    powerdevil.AC = {
      autoSuspend = {
        action = lib.mkForce "sleep";
        idleTimeout = 1800;
      };
      turnOffDisplay = {
        idleTimeout = lib.mkForce 1200;
        idleTimeoutWhenLocked = lib.mkForce 300;
      };
    };
    workspace = {
      wallpaperSlideShow = lib.mkForce {
        path = "${config.xdg.userDirs.pictures}/Desktopbilder/Kanada";
        interval = 600;
      };
    };
  };

  homeManager.applications = {
    enable = true;
    development = {
      bottles.enable = true;
      hex.enable = true;
    };
    editing = {
      "3dprinting".enable = true;
      blender.enable = true;
    };
    gaming.hytale.enable = true;
    # Rode Procaster on the Behringer UMC22, only connected here (docs/microphone.md).
    media.easyeffects.enable = true;
    tools.backintime.enable = true;
  };

  homeManager.desktop.favoritesExclude = [ "com.github.flxzt.rnote" ];

  # Audio goes out as PCM and follows the selected output (Denon 5.1 or monitor speakers).
  # Ctrl+P toggles passthrough to the Denon; the stream then ignores the system volume.
  programs.mpv.bindings."Ctrl+p" =
    "no-osd cycle-values audio-spdif \"ac3,eac3,dts,dts-hd,truehd\" \"\"; show-text \"Passthrough: \${?audio-spdif==:off}\${!audio-spdif==:on}\"";
}

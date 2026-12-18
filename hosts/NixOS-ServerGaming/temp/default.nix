{
  config,
  lib,
  pkgs,
  ...
}:

# Runs here only for testing. To remove it: delete this folder and its import in ../default.nix and
# the DNS record.
{
  nixos.server.game.countdown = {
    enable = true;
    # Dates with the time zone offset: the countdown runs from start to target.
    start = "2026-12-13T15:00:00+01:00";
    target = "2026-12-18T17:00:00+01:00";
    title = "Bis du wieder zu Hause bist";
    subtitle = "und wir uns endlich wiedersehen.";
    doneText = "Wir sind wieder zusammen! <3";
  };
}

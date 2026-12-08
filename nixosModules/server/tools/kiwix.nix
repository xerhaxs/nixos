{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.nixos.server.tools.kiwix;
  dir = "${config.nixos.server.dataDir}/kiwix";
  library = "${dir}/library.xml";

  # Each source lands in managed/<key>/. A finished download replaces the other ZIM files of the same
  # key, on disk and in the library; books added by hand are never touched.
  update = pkgs.writeShellApplication {
    name = "kiwix-update";
    runtimeInputs = with pkgs; [
      aria2
      coreutils
      curl
      gawk
      gnugrep
      kiwix-tools
    ];
    text = ''
      managed=${dir}/managed
      failed=0

      book_id() {
        { kiwix-manage ${library} show 2>/dev/null || true; } | awk -v p="$1" '/^id:/ { id = $2 } /^path:/ && $2 == p { print id }'
      }

      # fetch <key> <file name> <aria2 arguments...>
      fetch() {
        local key=$1 file=$2 target=$managed/$1
        shift 2
        mkdir -p "$target"
        # aria2 keeps a .aria2 control file next to an unfinished download and resumes it.
        if [ ! -f "$target/$file" ] || [ -f "$target/$file.aria2" ]; then
          echo "$key: downloading $file"
          if ! aria2c --quiet --dir="$target" --continue=true --auto-file-renaming=false \
            --allow-overwrite=true --file-allocation=none --max-tries=5 "$@"; then
            echo "$key: download of $file failed" >&2
            failed=1
            return
          fi
        fi
        for old in "$target"/*.zim; do
          [ "$old" = "$target/$file" ] && continue
          id=$(book_id "$old")
          [ -n "$id" ] && kiwix-manage ${library} remove "$id"
          echo "$key: removing $(basename "$old")"
          rm -f "$old" "$old.aria2"
        done
        if [ -z "$(book_id "$target/$file")" ]; then
          kiwix-manage ${library} add "$target/$file"
        fi
      }

      for entry in ${lib.escapeShellArgs cfg.zims}; do
        section=''${entry%%/*} book=''${entry#*/}
        base=https://download.kiwix.org/zim/$section
        file=$(curl -fsSL --retry 3 "$base/" | grep -oE "\"''${book}_[0-9]{4}-[0-9]{2}\.zim\"" | tr -d '"' | sort | tail -n 1) || true
        if [ -z "$file" ]; then
          echo "$book: no file found in $base/" >&2
          failed=1
          continue
        fi
        # The metalink lists the mirrors and the checksum, aria2 verifies the file with it.
        fetch "$book" "$file" --follow-metalink=mem --check-integrity=true "$base/$file.meta4"
      done

      ${lib.concatStrings (
        lib.mapAttrsToList (key: url: ''
          fetch ${lib.escapeShellArg key} ${lib.escapeShellArg (baseNameOf url)} --out=${lib.escapeShellArg (baseNameOf url)} ${lib.escapeShellArg url}
        '') cfg.zimUrls
      )}
      exit "$failed"
    '';
  };
in

{
  options.nixos = {
    server.tools.kiwix = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        example = true;
        description = "Enable kiwix server.";
      };

      zims = lib.mkOption {
        type = lib.types.listOf (lib.types.strMatching "[a-z]+/[^/]+");
        default = [ ];
        example = [ "wikipedia/wikipedia_de_all_nopic" ];
        description = "ZIM files kept at their newest version by kiwix-update, as folder/name: the folder on download.kiwix.org/zim and the file name without the date.";
      };

      zimUrls = lib.mkOption {
        type = lib.types.attrsOf lib.types.str;
        default = { };
        example = {
          osm-germany = "https://archive.org/download/streetzim-germany/osm-germany-2026-10-23b.zim";
        };
        description = "Further ZIM files by fixed URL; a new URL replaces the old file of the same name.";
      };

      updateInterval = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "monthly";
        description = "OnCalendar of kiwix-update. null: only by hand (systemctl start kiwix-update).";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    services.kiwix-serve = {
      enable = true;
      openFirewall = false;
      address = "127.0.0.1";
      port = 2793;
      libraryPath = library;
      extraArgs = [ ];
    };

    systemd.services.kiwix-serve.serviceConfig = {
      DynamicUser = lib.mkForce false;
      User = "kiwix";
      Group = "kiwix";
    };

    systemd.services.kiwix-update = lib.mkIf (cfg.zims != [ ] || cfg.zimUrls != { }) {
      description = "Download new versions of the ZIM files";
      wants = [ "network-online.target" ];
      after = [ "network-online.target" ];
      startAt = lib.mkIf (cfg.updateInterval != null) cfg.updateInterval;
      serviceConfig = {
        Type = "oneshot";
        User = "kiwix";
        Group = "kiwix";
        ExecStart = lib.getExe update;
        ExecStartPost = "+${config.systemd.package}/bin/systemctl try-restart kiwix-serve.service";
        Nice = 10;
        IOSchedulingClass = "idle";
      };
    };

    systemd.timers.kiwix-update = lib.mkIf (cfg.updateInterval != null) {
      timerConfig.Persistent = true;
    };

    systemd.tmpfiles.rules = [
      "d ${dir} 0700 kiwix kiwix -"
      "d ${dir}/managed 0700 kiwix kiwix -"
    ];

    environment.systemPackages = with pkgs; [
      kiwix-tools
    ];

    services.nginx = {
      virtualHosts = {
        "kiwix.${config.nixos.server.network.nginx.domain}" = {
          forceSSL = true;
          enableACME = true;
          acmeRoot = null;
          kTLS = true;
          http2 = true;
          locations."/" = {
            proxyPass = "http://127.0.0.1:2793";
          };
        };
      };
    };
  };
}

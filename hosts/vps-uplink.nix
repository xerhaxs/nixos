# Uplink of a VPS, the argument is the attribute in the private site.nix.
# The network card is matched by name pattern, no interface name is needed. With ipv4Gateway the
# addresses are static (Contabo shows gateway and netmask in the customer panel), without it they
# come from DHCP.
name:

{
  config,
  lib,
  pkgs,
  ...
}:

let
  net = config.nixos.site.${name};
  gateway = net.ipv4Gateway or null;
  ipv6 = net.ipv6 or null;
  prefixLength = net.ipv4PrefixLength or 32;

  pow2 = n: lib.foldl' (acc: _: acc * 2) 1 (lib.range 1 n);
  octet =
    index:
    let
      bits = lib.min 8 (lib.max 0 (prefixLength - index * 8));
    in
    toString (256 - pow2 (8 - bits));
  netmask = lib.concatMapStringsSep "." octet (lib.range 0 3);
in

{
  networking.useNetworkd = true;

  systemd.network.networks."10-uplink" = {
    matchConfig.Name = "en* eth*";
    networkConfig = {
      DHCP = if gateway == null then "ipv4" else "no";
      IPv6AcceptRA = gateway == null;
    };
    dhcpV4Config.UseDNS = false;
    address =
      lib.optional (gateway != null) "${net.ipv4}/${toString prefixLength}"
      ++ lib.optional (ipv6 != null) "${ipv6}/${toString (net.ipv6PrefixLength or 64)}";
    routes =
      lib.optional (gateway != null) {
        Gateway = gateway;
        GatewayOnLink = true;
      }
      ++ lib.optional (ipv6 != null) {
        Gateway = "fe80::1";
        GatewayOnLink = true;
      };
  };

  nixos.system.initrdssh.ip =
    if gateway == null then "dhcp" else "${net.ipv4}::${gateway}:${netmask}:::none";

  nixos.system.networking.vps = true;

  # TURN must not relay to the VPS itself: traffic to the own address runs over lo, which the
  # firewall trusts, and would reach every local service.
  services.coturn.extraConfig = lib.mkIf config.services.coturn.enable (
    lib.concatMapStrings (address: "denied-peer-ip=${address}\n") (
      lib.optional (net ? ipv4) net.ipv4 ++ lib.optional (ipv6 != null) ipv6
    )
  );

  # Contabo's router forgets the IPv6 neighbor entry of an idle VPS and then fails to resolve it
  # again ("No route to host" from outside, IPv4 unaffected). Regular outgoing traffic from the
  # global address keeps the entry alive.
  systemd.services.ipv6-keepalive = lib.mkIf (ipv6 != null) {
    description = "Keep the IPv6 neighbor entry at the provider's router alive";
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "-${pkgs.iputils}/bin/ping -6 -c 1 -W 2 -I ${ipv6} 2620:fe::fe";
      DynamicUser = true;
      AmbientCapabilities = [ "CAP_NET_RAW" ];
      CapabilityBoundingSet = [ "CAP_NET_RAW" ];
    };
  };

  systemd.timers.ipv6-keepalive = lib.mkIf (ipv6 != null) {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnBootSec = "30s";
      OnUnitActiveSec = "30s";
      AccuracySec = "1s";
    };
  };
}

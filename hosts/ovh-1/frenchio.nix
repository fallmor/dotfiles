{ config, lib, ... }:
let
  port = 7777;
in
{
  virtualisation.oci-containers = {
    backend = "podman";
    containers.frenchio = {
      # v1.7.1
      image = "ghcr.io/aymene69/frenchio@sha256:436e9c0a26191724d37f84019059e8e5b6a6a44fe5a190b2db28addfb479e7e8";
      ports = [ "127.0.0.1:${toString port}:${toString port}" ];
      environment = {
        PORT = toString port;
        QBITTORRENT_ENABLE = "false";
      };
    };
  };

  # Stremio exige du HTTPS hors localhost
  systemd.services.frenchio-funnel = {
    after = [ "tailscaled.service" ];
    wants = [ "tailscaled.service" ];
    wantedBy = [ "multi-user.target" ];
    # Réessaie jusqu'à ce que la machine soit connectée à Tailscale
    startLimitIntervalSec = 0;
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStartPre = "${lib.getExe config.services.tailscale.package} wait";
      ExecStart = "${lib.getExe config.services.tailscale.package} funnel --bg --yes ${toString port}";
      TimeoutStartSec = 30;
      Restart = "on-failure";
      RestartSec = 60;
    };
  };
}

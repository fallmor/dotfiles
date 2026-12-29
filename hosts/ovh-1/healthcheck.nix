{ pkgs, ... }:
{
  # Sans signal du serveur, healthchecks.io envoie une alerte
  systemd.services.healthcheck = {
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    unitConfig.ConditionPathExists = "/etc/healthcheck-url";
    path = [ pkgs.curl ];
    serviceConfig = {
      Type = "oneshot";
      DynamicUser = true;
      LoadCredential = "url:/etc/healthcheck-url";
      TimeoutStartSec = 60;
    };
    script = ''
      url=$(cat "$CREDENTIALS_DIRECTORY/url")
      failed=$(systemctl list-units --failed --plain --no-legend | cut -d' ' -f1)
      disk=$(df --output=pcent / | tr -dc 0-9)

      if [ -n "$failed" ] || [ "$disk" -ge 85 ]; then
        url="$url/fail"
      fi

      # L'adresse passe par stdin pour rester hors de la liste des processus
      printf 'url = "%s"\n' "$url" |
        curl -fsS -m 10 --retry 3 -o /dev/null --data-raw "disque: $disk%, en échec: ''${failed:-aucun}" -K -
    '';
  };

  systemd.timers.healthcheck = {
    wantedBy = [ "timers.target" ];
    timerConfig.OnCalendar = "*:0/5";
  };
}

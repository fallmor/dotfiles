{ lib, pkgs, ... }:
{
  home.packages = with pkgs; [
    fastfetch # résumé du système avec logo
    glow # affiche le Markdown joliment
    dust
    duf # du et df lisibles
    procs # ps moderne
    hyperfine # benchmark de commandes
    xh # curl pour les API, en couleur
    jless # navigateur JSON
    gping # ping avec graphe

    # DevOps
    kubecolor # kubectl en couleur
    dive # explore les couches d'une image Docker
    sops
    age # secrets chiffrés dans git
    just # make, en plus simple pour lancer des tâches
    pre-commit
    tflint
    argocd
    k6 # tests de charge

    # bdd
    pgcli
    litecli # clients Postgres / MySQL / SQLite avec autocomplétion
    usql # un seul client pour toutes les bases
    harlequin # IDE SQL dans le terminal
    duckdb # SQL directement sur des CSV/Parquet/JSON
    sqlite
    postgresql # pour psql, pg_dump
    redis # pour redis-cli
  ];

  # Historique du shell cherchable, avec la durée et le dossier de chaque commande
  programs.atuin = {
    enable = true;
    flags = [ "--disable-up-arrow" ];
  };
  programs.yazi = {
    enable = true;
    enableZshIntegration = true;
  };
  programs.tealdeer = {
    # tldr
    enable = true;
    settings.updates.auto_update = true;
  };
  # Ctrl-R revient à atuin plutôt qu'à fzf
  programs.fzf.historyWidget.command = "";

  programs.zsh.shellAliases.kubectl = "kubecolor";

  # À charger après compinit et avant zsh-autosuggestions
  programs.zsh.initContent = lib.mkOrder 600 ''
    source ${pkgs.zsh-fzf-tab}/share/fzf-tab/fzf-tab.plugin.zsh
  '';
}

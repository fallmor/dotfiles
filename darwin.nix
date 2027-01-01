{ pkgs, ... }:
{
  imports = [ ./modules/stylix.nix ];

  nixpkgs.hostPlatform = "aarch64-darwin";
  # vault et vscode ne sont pas libres
  nixpkgs.config.allowUnfree = true;
  # À retirer quand nixpkgs-unstable aura les corrections de gfxstream et geos
  nixpkgs.overlays = [
    (_: prev: {
      colima = prev.colima.override { krunkit = null; };
      geos = prev.geos.overrideAttrs { checkFlags = [ "ARGS=-E unit-geom-Envelope" ]; };
    })
  ];

  # Determinate gère déjà Nix : nix-darwin ne doit pas y toucher
  nix.enable = false;

  system.primaryUser = "mor";
  users.users.mor.home = "/Users/mor";
  networking.hostName = "air-de-mor";

  # Sans ça, zsh ne trouve pas les paquets installés par nix-darwin
  programs.zsh.enable = true;

  security.pam.services.sudo_local.touchIdAuth = true;

  fonts.packages = with pkgs.nerd-fonts; [
    jetbrains-mono
    symbols-only
  ];

  # Apps graphiques, installées dans /Applications/Nix Apps
  environment.systemPackages = with pkgs; [
    git
    ghostty-bin
    utm
    zed-editor
    pear-desktop
    (pkgs.callPackage ./pkgs/stremio.nix { })
    pkgs.shottr
  ];

  # Compilé sur place : trop lourd pour la VM
  home-manager.users.mor.home.packages = [ pkgs.vault ];

  # Modèles locaux pour OpenCode, lancé au démarrage de la session.
  # Le contexte par défaut (~4K) est trop court pour les prompts d'OpenCode.
  home-manager.users.mor.services.ollama = {
    enable = true;
    environmentVariables.OLLAMA_CONTEXT_LENGTH = "32768";
  };

  system.defaults = {
    dock = {
      autohide = true;
      show-recents = false;
      tilesize = 48;
    };
    finder = {
      AppleShowAllExtensions = true;
      ShowPathbar = true;
      ShowStatusBar = true;
      FXPreferredViewStyle = "Nlsv";
    };
    screencapture = {
      location = "~/Pictures/Screenshots";
      type = "png";
      disable-shadow = true;
    };
    NSGlobalDomain = {
      KeyRepeat = 2;
      InitialKeyRepeat = 15;
      ApplePressAndHoldEnabled = false;
    };
  };

  # Version du format au premier install, ne jamais la changer
  system.stateVersion = 6;
}

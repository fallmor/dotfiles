{ pkgs, ... }:
{
  nixpkgs.hostPlatform = "aarch64-darwin";
  # vault et vscode ne sont pas libres
  nixpkgs.config.allowUnfree = true;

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

  stylix = {
    enable = true;
    base16Scheme = "${pkgs.base16-schemes}/share/themes/gruvbox-dark-hard.yaml";
    fonts.monospace = {
      package = pkgs.nerd-fonts.jetbrains-mono;
      name = "JetBrainsMono Nerd Font";
    };
  };
  stylix.enableReleaseChecks = false;

  home-manager.users.mor.stylix.targets.neovim.enable = false;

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

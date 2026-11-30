{ pkgs, ... }:
{
  nixpkgs.hostPlatform = "aarch64-darwin";

  # Determinate gère déjà Nix : nix-darwin ne doit pas y toucher
  nix.enable = false;

  system.primaryUser = "mor";
  users.users.mor.home = "/Users/mor";
  networking.hostName = "air-de-mor";

  environment.systemPackages = with pkgs; [ git neovim nixd nixfmt ];

  # Sans ça, zsh ne trouve pas les paquets installés par nix-darwin
  programs.zsh.enable = true;

  security.pam.services.sudo_local.touchIdAuth = true;

  # Version du format au premier install, ne jamais la changer
  system.stateVersion = 6;
}

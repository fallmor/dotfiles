{ config, pkgs, ... }:
{
  # Pas de programs.neovim : il génère son propre init.lua, en conflit avec LazyVim
  home.packages = [ pkgs.neovim ];
  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
  };
  programs.zsh.shellAliases = {
    vi = "nvim";
    vim = "nvim";
  };

  # Lien vers le dépôt, pas une copie dans /nix/store : lazy.nvim réécrit lazy-lock.json
  xdg.configFile."nvim".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos-config/home/nvim";
}

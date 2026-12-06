{ pkgs, username, ... }:
{
  stylix = {
    enable = true;
    base16Scheme = "${pkgs.base16-schemes}/share/themes/gruvbox-dark-hard.yaml";
    fonts.monospace = {
      package = pkgs.nerd-fonts.jetbrains-mono;
      name = "JetBrainsMono Nerd Font";
    };
    enableReleaseChecks = false;
  };

  home-manager.users.${username}.stylix.targets.neovim.enable = false;
}

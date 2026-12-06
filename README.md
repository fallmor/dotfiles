# dotfiles

Configuration Nix du Mac (`air-de-mor`) et de la VM NixOS (`vm-m5`), avec home-manager et stylix partagés.

```bash
nh darwin switch     # Mac  (sudo darwin-rebuild switch --flake ~/dotfiles)
nh os switch         # VM   (sudo nixos-rebuild switch --flake ~/dotfiles)
nix flake update     # mettre à jour les entrées
nix fmt              # formater
```

# dotfiles

Mes configurations Nix, avec home-manager et stylix.

| Machine | Rôle |
|---|---|
| `air-de-mor` | Mac M5 (nix-darwin) |
| `vm-m5` | VM NixOS sur le Mac (UTM, i3) |
| `ovh-1` | VPS OVH (OpenTofu, nixos-anywhere) |

## Appliquer

```bash
nh darwin switch     # Mac
nh os switch         # VM
```

## Mettre à jour

```bash
nix flake update
```

## VPS

Depuis `infra/ovh` :

```bash
just order
just install    # installer NixOS (efface le disque)
just deploy     # appliquer la config
```

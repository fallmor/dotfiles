{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    hello-go = {
      url = "git+ssh://git@github.com/fallmor/hello-go";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Branche testée sur macOS (pas encore de 26.11 pour Mac)
    nixpkgs-darwin.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };
  };

  outputs =
    {
      nixpkgs,
      nixpkgs-darwin,
      hello-go,
      nix-darwin,
      home-manager,
      nix-index-database,
      stylix,
      ...
    }:
    {
      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt;
      formatter.aarch64-darwin = nixpkgs-darwin.legacyPackages.aarch64-darwin.nixfmt;

      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit hello-go; };
        modules = [ ./configuration.nix ];
      };

      darwinConfigurations.air-de-mor = nix-darwin.lib.darwinSystem {
        modules = [
          ./darwin.nix
          home-manager.darwinModules.home-manager
          {
            # home-manager réutilise le nixpkgs du système au lieu d'en évaluer un second
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            # Un fichier déjà présent (ex. ~/.zshrc) est renommé au lieu de bloquer
            home-manager.backupFileExtension = "before-hm";
            home-manager.users.mor = import ./home;
          }
          nix-index-database.darwinModules.nix-index
          { programs.nix-index-database.comma.enable = true; }
          stylix.darwinModules.stylix
        ];
      };
    };
}

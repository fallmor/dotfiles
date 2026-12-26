{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    hello-go = {
      url = "github:fallmor/hello-go";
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
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };
    comin = {
      url = "github:nlewo/comin";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };
    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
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
      disko,
      comin,
      rex,
      ...
    }:
    let
      homeManagerSettings =
        { username, ... }:
        {
          # home-manager réutilise le nixpkgs du système au lieu d'en évaluer un second
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          # Un fichier déjà présent (ex. ~/.zshrc) est renommé au lieu de bloquer
          home-manager.backupFileExtension = "before-hm";
          home-manager.users.${username} = import ./home;
          home-manager.sharedModules = [ rex.homeModules.default ];
        };
    in
    {
      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt;
      formatter.aarch64-darwin = nixpkgs-darwin.legacyPackages.aarch64-darwin.nixfmt;

      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit hello-go; };
        modules = [ ./configuration.nix ];
      };

      # Sur unstable comme le Mac, pour partager home-manager et stylix
      nixosConfigurations.vm-m5 = nixpkgs-darwin.lib.nixosSystem {
        specialArgs = {
          inherit hello-go;
          username = "morfall";
        };
        modules = [
          ./hosts/vm-m5/configuration.nix
          disko.nixosModules.disko
          home-manager.nixosModules.home-manager
          homeManagerSettings
          nix-index-database.nixosModules.nix-index
          { programs.nix-index-database.comma.enable = true; }
          stylix.nixosModules.stylix
          comin.nixosModules.comin
          { nixpkgs.overlays = [ comin.overlays.default ]; }
        ];
      };

      nixosConfigurations.ovh-1 = nixpkgs-darwin.lib.nixosSystem {
        specialArgs.username = "mor";
        modules = [
          ./hosts/ovh-1/configuration.nix
          disko.nixosModules.disko
        ];
      };

      darwinConfigurations.air-de-mor = nix-darwin.lib.darwinSystem {
        specialArgs.username = "mor";
        modules = [
          ./darwin.nix
          home-manager.darwinModules.home-manager
          homeManagerSettings
          nix-index-database.darwinModules.nix-index
          { programs.nix-index-database.comma.enable = true; }
          stylix.darwinModules.stylix
        ];
      };
    };
}

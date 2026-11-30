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
  };

  outputs = { nixpkgs, nixpkgs-darwin, hello-go, nix-darwin, ... }: {
    formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt;
    formatter.aarch64-darwin = nixpkgs-darwin.legacyPackages.aarch64-darwin.nixfmt;

    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      specialArgs = { inherit hello-go; };
      modules = [ ./configuration.nix ];
    };

    darwinConfigurations.air-de-mor = nix-darwin.lib.darwinSystem {
      modules = [ ./darwin.nix ];
    };
  };
}

{
  description = "NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{
    nixpkgs,
    home-manager,
    plasma-manager,
    agenix,
    ...
  }:

  let
    vars = import ./config/vars.nix;
  in
  {
    nixosConfigurations.${vars.hostname} = nixpkgs.lib.nixosSystem {
      system = vars.system;

      specialArgs = {
        inherit inputs vars;
      };

      modules = [
        ./configuration.nix

        # Home Manager
        home-manager.nixosModules.default

        # Agenix
        agenix.nixosModules.default

        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;

            extraSpecialArgs = {
              inherit inputs vars;
            };

            users.${vars.username} = import ./home.nix;
          };
        }
      ];
    };
  };
}

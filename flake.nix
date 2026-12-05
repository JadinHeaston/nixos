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
    hostsDir = ./hosts;

    hostNames = builtins.attrNames (
      nixpkgs.lib.filterAttrs
        (_: type: type == "directory")
        (builtins.readDir hostsDir)
    );

    mkHost = hostname:
      let
        hostDir = hostsDir + "/${hostname}";
        vars = import (hostDir + "/vars.nix");
      in
      nixpkgs.lib.nixosSystem {
        system = vars.system;

        specialArgs = {
          inherit inputs vars;
        };

        modules = [
          ./configuration.nix

          ./hosts/default.nix

          (hostDir + "/hardware-configuration.nix")

          home-manager.nixosModules.default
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

  in
  {
    nixosConfigurations = nixpkgs.lib.genAttrs hostNames mkHost;
  };
}

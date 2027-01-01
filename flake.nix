{
  description = "PauLinux";
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable"; # The source of our packages

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    nixos-hardware.inputs.nixpkgs.follows = "nixpkgs";

    stylix.url = "github:nix-community/stylix";
    stylix.inputs.nixpkgs.follows = "nixpkgs";

    wlctl.url = "github:aashish-thapa/wlctl";
    wlctl.inputs.nixpkgs.follows = "nixpkgs";

    dvr-patched.url = "git+https://git.sljusard.com/sljusard/dvr-patched-flake.git";
    dvr-patched.inputs.nixpkgs.follows = "nixpkgs";

    foxone.url = "github:Firnschnee/FoxOne";
    foxone.flake = false;

    betterfox.url = "github:yokoffing/Betterfox";
    betterfox.flake = false;
  };

  outputs = { self, nixpkgs, home-manager, stylix, ... }@inputs: {
    nixosConfigurations = {
      framework = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [
          ./configuration.nix
          inputs.nixos-hardware.nixosModules.framework-13-7040-amd
          stylix.nixosModules.stylix
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              backupFileExtension = "backup";
              useUserPackages = true;
              extraSpecialArgs = { inherit inputs; };
              users.pau = import ./home.nix;
            };
          }
        ];
      };
    };
  };
}

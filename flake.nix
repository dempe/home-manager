{
  description = "Home Manager configuration of cld";

  inputs = {
    # Specify the source of Home Manager and Nixpkgs.
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, home-manager, ... }:
    let
      mkHome =
        { system, module }:
        home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.${system};
          modules = [ module ];
        };
    in
    {
      homeConfigurations."cld@dagobah.local" = mkHome {
        system = "aarch64-darwin";
        module = ./hosts/mac.nix;
      };

      # Fallback for hosts without their own entry: home-manager tries
      # "$USER@$(hostname)" first, then "$USER".
      homeConfigurations."cld" = mkHome {
        system = "x86_64-linux";
        module = ./hosts/wsl.nix;
      };
    };
}

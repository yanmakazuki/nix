{
  description = "macOS settings for Kazukis-MacBook-Air";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager/master";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    rust-overlay.url = "github:oxalica/rust-overlay";
    rust-overlay.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { nix-darwin, home-manager, rust-overlay, ... }: {
    darwinConfigurations."Kazukis-MacBook-Air" = nix-darwin.lib.darwinSystem {
      modules = [
        { nixpkgs.overlays = [ rust-overlay.overlays.default ]; }
        ./configuration.nix
        home-manager.darwinModules.home-manager
      ];
    };
  };
}

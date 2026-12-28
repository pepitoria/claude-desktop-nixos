{
  description = "Claude Desktop for NixOS, repackaged from Anthropic's official .deb";

  # Only used to build the package on its own. The NixOS module builds it with
  # the host's own nixpkgs.
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    in {
      packages.${system}.default = pkgs.callPackage ./package.nix { };
      nixosModules.default = ./module.nix;
    };
}

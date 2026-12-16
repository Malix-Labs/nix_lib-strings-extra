{
  description = "An extension of Nix lib for strings";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    template-nix = {
      url = "github:Malix-Labs/Template-Nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
      };
    };
  };

  nixConfig = {
    extra-experimental-features = [
      "nix-command"
      "flakes"
      "pipe-operators"
    ];
    lint-url-literals = "warn";
    log-lines = 50;
  };

  outputs =
    inputs@{
      nixpkgs,
      flake-parts,
      template-nix,
      ...
    }:
    let
      inherit (nixpkgs) lib;

      directory_source = ./src;

      characters = import "${directory_source}/characters.nix" { inherit lib; };
      parse = import "${directory_source}/parse.nix" { inherit lib characters; };
      case = import "${directory_source}/case.nix" { inherit lib parse; };
    in
    (flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ template-nix.flakeModules.default ];
    })
    // characters
    // parse
    // case;
}

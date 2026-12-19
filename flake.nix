{
  description = "Firmware builds for Braiins Forge products";

  inputs = {
    self.submodules = true;
    forge-micro.url = "path:./forge-micro";
    nixpkgs.follows = "forge-micro/nixpkgs";
  };

  outputs =
    {
      self,
      forge-micro,
      nixpkgs,
    }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      # The packages hold the unstamped files, which report the version
      # `unstamped`. The apps of the same name stamp a copy with the
      # version that forge-micro reads from this repository's tags and
      # write it to build/, because a nix build cannot read the tags.
      forgeAxeFiles = {
        inherit (forge-micro.packages.${system}) forge-axe-image forge-axe-uf2;
      };
    in
    {
      packages.${system} = forgeAxeFiles;
      apps.${system} = {
        inherit (forge-micro.apps.${system}) forge-axe-image forge-axe-uf2;
      };
      checks.${system} = forgeAxeFiles;
      formatter.${system} = pkgs.nixfmt;
    };
}

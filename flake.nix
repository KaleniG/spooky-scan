{
  description = "Spooky Scan, an iPhone game, on a PC with keyboard, mouse or gamepad";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      packages.${system} = rec {
        spooky-scan = pkgs.callPackage ./package.nix { };
        default = spooky-scan;
      };

      overlays.default = final: _prev: {
        spooky-scan = final.callPackage ./package.nix { };
      };

      # programs.spooky-scan.enable = true;
      nixosModules.default = import ./nix/module.nix [ "environment" "systemPackages" ];
      homeManagerModules.default = import ./nix/module.nix [ "home" "packages" ];

      checks.${system} = {
        build = self.packages.${system}.default;
        shellcheck = pkgs.runCommand "shellcheck" { } ''
          ${pkgs.shellcheck}/bin/shellcheck ${./spooky-scan} ${./make-zip} ${./android/build.sh}
          touch $out
        '';
      };
    };
}

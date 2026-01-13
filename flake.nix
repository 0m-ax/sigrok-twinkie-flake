{
  description = "A devShell with a patched version of libsigrok";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let

        sigrokOverlay = (
          final: prev: {
            libsigrok = prev.libsigrok.overrideAttrs (oldAttrs: {

              version = "2026-01-13-custom";

              src = final.fetchFromGitHub {
                owner = "vpalatin";
                repo = "libsigrok";
                rev = "a6b07d7e28fe445afccf36922ef7d20e63e54fe6";
                sha256 = "NpeqB2agrun0FRLLcUvWfoo/yqjHT22JFJkssM1F7Rk=";
              };

              patches = (oldAttrs.patches or [ ]) ++ [
                ./8147e36b8ffa48a23cf898332c351f6a6d85484b.patch
              ];
            });
          }
        );

        pkgs = import nixpkgs {
          inherit system;
          overlays = [ sigrokOverlay ];
        };
      in
      {

        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            libsigrok
            sigrok-cli
            pulseview
          ];

          shellHook = ''
            echo "Sigrok development environment loaded."
            sigrok-cli --version
          '';
        };
      }
    );
}

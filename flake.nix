{
  description = "RaveloxMIDI - RTP MIDI proxy";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.05";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };
        raveloxmidi = pkgs.stdenv.mkDerivation {
          pname = "raveloxmidi";
          version = "0.10.3";

          src = self;

          nativeBuildInputs = [
            pkgs.autoconf
            pkgs.automake
            pkgs.libtool
            pkgs.pkg-config
            pkgs.git
          ];

          buildInputs = [
            pkgs.avahi
            pkgs.alsa-lib
          ];

          preConfigure = ''
            cd raveloxmidi
            touch README
            autoreconf -fi
          '';

          configureFlags = [
            "--disable-dependency-tracking"
          ];

          installPhase = ''
            mkdir -p $out/bin
            cp src/raveloxmidi $out/bin/
          '';
        };
      in
      {
        packages = {
          default = raveloxmidi;

          docker-image = let
            pimidi = raveloxmidi;
          in
            pkgs.dockerTools.buildLayeredImage {
              name = "pimidi";
              config = {
                Cmd = [ "${pimidi}/bin/raveloxmidi" ];
              };
            };
        };

        devShells.default = pkgs.mkShell {
          buildInputs = [
            pkgs.autoconf
            pkgs.automake
            pkgs.libtool
            pkgs.pkg-config
            pkgs.avahi
            pkgs.alsa-lib
          ];
        };
      }
    );
}

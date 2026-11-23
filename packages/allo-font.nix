{
  installFonts,
  fetchzip,
  stdenv,
}: let
  version = "1.0.3";
in
  stdenv.mkDerivation {
    pname = "Allo Font";
    inherit version;

    src = fetchzip {
      url = "https://github.com/joshpuckett/allo/releases/download/v${version}/Allo-${version}.zip";
      hash = "sha256-wKyKi7vS95W32sUq7ws0bZa0MwJIPUdo0dAykMGdL/g=";
    };

    dontInstallWebfonts = true;

    nativeBuildInputs = [
      installFonts
    ];
  }

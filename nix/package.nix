# pyqt5_to_pyqt6.py with the QGIS 4 and PyQt6 bindings it introspects.
{
  lib,
  fetchurl,
  makeWrapper,
  qgis,
  stdenvNoCC,
}:

let
  qgis-unwrapped = qgis.unwrapped;

  pythonEnv = qgis-unwrapped.py.withPackages (
    ps: qgis-unwrapped.pythonBuildInputs ++ [ ps.tokenize-rt ]
  );

  # The Docker images fetch this from QGIS master on every build. Pinning a
  # commit keeps two builds identical. Bump with: nix store prefetch-file <url>
  qgisRev = "12b5a43ac32e71cb4f34a543da7097d489d87f4d";
  script = fetchurl {
    url = "https://raw.githubusercontent.com/qgis/QGIS/${qgisRev}/scripts/pyqt5_to_pyqt6/pyqt5_to_pyqt6.py";
    hash = "sha256-xnNLkJvynQbB0XPtA/A+Tuh6vykwiTKj8LGDMoj4N94=";
  };
in
stdenvNoCC.mkDerivation {
  pname = "pyqgis4-checker";
  version = "0-unstable-${builtins.substring 0 7 qgisRev}";

  dontUnpack = true;

  nativeBuildInputs = [ makeWrapper ];

  # The same command name as the Docker images, so their instructions apply.
  installPhase = ''
    runHook preInstall

    makeWrapper ${lib.getExe pythonEnv} $out/bin/pyqt5_to_pyqt6.py \
      --add-flags ${script} \
      --set PYTHONPATH ${qgis-unwrapped}/share/qgis/python

    runHook postInstall
  '';

  passthru = {
    inherit qgisRev script;
    qgisVersion = qgis.version;
  };

  meta = {
    description = "Check and migrate QGIS plugins from PyQt5 to PyQt6 and QGIS 4";
    homepage = "https://github.com/qgis/pyqgis4-checker";
    # The script is part of QGIS.
    license = lib.licenses.gpl2Plus;
    mainProgram = "pyqt5_to_pyqt6.py";
    platforms = lib.platforms.linux;
  };
}

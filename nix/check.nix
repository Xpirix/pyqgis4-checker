{
  pyqgis4-checker,
  runCommand,
}:

runCommand "pyqgis4-checker-dry-run" {
  nativeBuildInputs = [ pyqgis4-checker ];
  fixture = ../tests/fixtures/qt5_plugin;
} (builtins.readFile ./check.sh)

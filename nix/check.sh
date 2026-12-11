#!/usr/bin/env bash
# Runs the checker on a PyQt5 fixture and checks it used both the PyQt6 and the
# QGIS bindings.
# shellcheck disable=SC2154  # fixture and out come from the derivation.
set -euo pipefail

export HOME="${TMPDIR}"
log="${TMPDIR}/checker.log"

cp -r "${fixture}" "${TMPDIR}/plugin"
chmod -R u+w "${TMPDIR}/plugin"

pyqt5_to_pyqt6.py --dry_run --logfile "${log}" "${TMPDIR}/plugin"
cat "${log}"

expect() {
    if ! grep -qF "$1" "${log}"; then
        echo "error: the log does not contain: $1" >&2
        exit 1
    fi
}

expect "add 'AlignmentFlag' before 'AlignLeft'"
expect "add 'MessageLevel' before 'Info'"

if grep -qF "QGIS classes not available" "${log}"; then
    echo "error: the QGIS bindings did not load, so the check was partial" >&2
    exit 1
fi

touch "${out}"

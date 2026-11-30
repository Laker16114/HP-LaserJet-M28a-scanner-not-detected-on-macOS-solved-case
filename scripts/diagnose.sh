#!/bin/bash
# Read-only diagnostics except for writing a local report. No network upload.
set -u
if [ "$(uname -s)" != Darwin ]; then
  echo 'This helper requires macOS.' >&2; exit 1
fi
umask 077
REPORT=$(mktemp "$HOME/Desktop/HP-scanner-diagnostics.XXXXXX") || exit 1
APP='/Library/Image Capture/Devices/HP Scanner 3.app'
{
  echo '=== SYSTEM ==='; date; sw_vers; uname -m
  echo '=== PRINTERS ==='; system_profiler SPPrintersDataType; lpstat -p -v
  echo '=== HP USB TREE ==='; ioreg -r -n 'HP LaserJet MFP M28-M31' -l -w 0
  echo '=== SCANNER DRIVER ==='; ls -la '/Library/Image Capture/Devices/'
  if [ -d "$APP" ]; then
    plutil -p "$APP/Contents/Info.plist"
    find "$APP/Contents/MacOS" -type f -exec file {} \;
    codesign -dv --verbose=4 "$APP" 2>&1
    codesign --verify --deep --strict --verbose=2 "$APP"
    spctl --assess --type execute --verbose=4 "$APP"
  fi
  echo '=== HP PACKAGE RECEIPTS ==='
  pkgutil --pkgs | grep -Ei 'hewlett|com\.hp|hp\.printer' | while IFS= read -r pkg; do pkgutil --pkg-info "$pkg"; done
  echo '=== PROCESSES ==='
  ps -axo pid,comm | grep -Ei 'icdd|ippusbd|cupsd|HP Scanner|Image Capture|ChatGPT|Google Chrome'
  echo '=== DISCOVERY LOGS (LAST 5 MINUTES) ==='
  log show --last 5m --style compact --info --predicate 'eventMessage CONTAINS[c] "exclusive access" OR process == "ippusbd" OR process == "icdd" OR process == "HP Scanner 3"' | tail -n 300
} > "$REPORT" 2>&1
printf 'Report saved: %s\nReview and redact private information before sharing.\n' "$REPORT"

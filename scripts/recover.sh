#!/bin/bash
# Optional guided recovery; run only while no printer operation is active.
set -u
if [ "$(uname -s)" != Darwin ]; then
  echo 'This helper requires macOS.' >&2; exit 1
fi
printf '%s\n' 'Save all work. Finish all print/scan jobs and firmware updates.' \
  'Disconnect the printer USB cable and fully quit ChatGPT, Google Chrome,' \
  'Image Capture and other scanning tools manually.'
read -r -p 'Done? Type yes to continue: ' reply
[ "$reply" = yes ] || exit 0
if pgrep -x ChatGPT >/dev/null || pgrep -x 'Google Chrome' >/dev/null || pgrep -x 'Image Capture' >/dev/null; then
  echo 'One of the applications is still running. Quit it and retry.' >&2; exit 1
fi
killall 'HP Scanner 3' 2>/dev/null || true
killall icdd 2>/dev/null || true
printf '%s\n' 'The IPP-over-USB process may serve other printers as well.'
read -r -p 'Restart this process too (administrator password required)? [y/N] ' reply
case "$reply" in y|Y|yes|YES) sudo killall ippusbd || echo 'No process stopped or permission denied.' ;; esac
printf '%s\n' 'Power-cycle the printer, wait until it is ready, then reconnect USB.'
read -r -p 'Press Enter after reconnecting: ' reply
open -a 'Image Capture'
echo 'Try a preview and save a scan. Keep ChatGPT and Chrome closed for this test.'

# HP LaserJet M28a scanner not detected on macOS (Apple Silicon) — solved case

[Русский](README.ru.md) · [Deutsch](README.de.md)

**Status:** USB scanning restored in Apple Image Capture, without paid software, a virtual machine or a third-party scanner driver. This is a report of one successful recovery, not a universal fix or an official HP or Apple utility.

## Quick recovery

Try the reversible steps below before considering a firmware update.

1. Save your work and ensure no printing, scanning or firmware update is in progress. Disconnect the printer's USB cable.
2. Fully quit the ChatGPT desktop app, Google Chrome and Image Capture (Cmd+Q). Close other scanner utilities as well. If you are reading these instructions in one of these apps, copy the commands first.
3. Run in Terminal:

   ```bash
   killall "HP Scanner 3" 2>/dev/null
   killall icdd 2>/dev/null
   sudo killall ippusbd
   ```

   The last command requires an administrator password; it stops the current macOS IPP-over-USB process, not its permanent configuration. It may affect other USB printers temporarily. A message saying a process is not running is not necessarily a failure.
4. Power-cycle the printer, wait until it is ready, and reconnect it using a stable USB port (preferably directly or through a reliable adapter).
5. Keep ChatGPT and Chrome closed and run:

   ```bash
   open -a "Image Capture"
   ```

6. Select the scanner, preview a page and save a test scan. If it is still missing, restart the Mac without reopening previous windows and test again. Do not repeatedly flash firmware or disable macOS security.

An optional guided helper is provided in [`scripts/recover.sh`](scripts/recover.sh). You can also use the manual commands above.

## Tested environment

| Component | Observed value |
|---|---|
| Date of case | 2026-11-30 |
| Printer | HP LaserJet MFP M28a (USB-only) |
| USB vendor/product ID | `03f0:bf2a` |
| Mac | MacBook Air M1 (ARM64) |
| macOS | 27.2.1, build 26B131, as reported by `sw_vers` |
| HP print driver | 1.7.0 |
| HP Scanner 3 | 4.28.1, build 210907 |
| HP Utility | 5.51.0 |
| Firmware | 20180809 → 20210121 |

## Symptoms and evidence

Printing worked, but Apple Image Capture, HP Easy Scan and NAPS2 (Apple, SANE and eSCL options) could not detect the scanner. Reinstalling the HP software did not change the scanner driver version. The ARM64 scanner executable and its HP signature passed verification; Gatekeeper reported `accepted` and `Notarized Developer ID`.

The macOS printer report contained:

```text
Scanning support: Yes
Scanning app (bundleID path): -
Scanning app version: -
Scanner UUID: -
```

The USB device exposed a printer interface and three HP LEDM interfaces. The scanner discovery log showed zero local and zero Bonjour devices. The local IPP-over-USB listener existed, but requests to the eSCL capabilities and status endpoints returned `Empty reply from server`.

Two particularly useful log excerpts (identifying details omitted):

```text
Google Chrome: failed to open HP LaserJet MFP M28-M31:
provider is already opened for exclusive access by pid [redacted], ChatGPT

ippusbd: send_request: WritePipe error:
kIOReturnNoDevice (no such device)
```

The first message confirms a USB access conflict between those applications at that instant. It does **not** show that ChatGPT blocked the scanner driver. The second confirms failed USB writes from the bridge; the underlying cause was not established.

## Actual recovery chronology

- Moving to another USB port stopped repeated spontaneous disconnect/reconnect events.
- The original HP driver was installed and the printer was able to print.
- Third-party scanning apps did not find the device and were removed.
- The printer firmware was successfully updated from 20180809 to 20210121 using HP's updater; a printed Configuration Report confirmed the new version. **Scanning was still unavailable immediately after the firmware update.**
- After quitting ChatGPT and Chrome, restarting the scanning and IPP-over-USB processes, and reconnecting/power-cycling the printer, Image Capture detected it in the shared devices section.
- Preview, color scanning, PDF and JPEG export and resolution adjustment were verified by the user.

Because several changes were applied together, the necessary and sufficient fix is unknown. The independent contribution of the firmware update, application shutdown and process restart was not isolated. Long-term stability and whether the problem returns with ChatGPT or Chrome running were not established at publication time.

## Diagnostics

Run the optional read-only diagnostic script (writes a local text report):

```bash
bash scripts/diagnose.sh
```

Or inspect these commands manually:

```bash
sw_vers
system_profiler SPPrintersDataType
lpstat -v
ioreg -r -n "HP LaserJet MFP M28-M31" -l -w 0
codesign --verify --deep --strict --verbose=2 \
  "/Library/Image Capture/Devices/HP Scanner 3.app"
log show --last 5m --style compact --predicate \
  'eventMessage CONTAINS[c] "exclusive access" OR process == "ippusbd" OR process == "icdd"'
```

The diagnostic report may contain usernames, device identifiers, paths and other private information. Review and redact it before sharing. Neither script uploads anything. The helpers are newly prepared from the case; they have not been independently tested on macOS. Their manual recovery commands were used in the successful case.

## Firmware caution

Do not treat firmware flashing as the first troubleshooting step. It can render a device unusable if interrupted or if the wrong package is used. Use only a model-appropriate package from [HP Support](https://support.hp.com/drivers) and follow HP's instructions. The historical 20210121 version is documented here because it was installed in this case, not because it is recommended as the latest or safest release. No firmware binaries are distributed here. Do not disable Gatekeeper or SIP.

## Contributing

If this helps, report your printer model, macOS version, whether you tried the recovery without flashing firmware, and which steps changed the result. Please do not share unredacted logs, serial numbers or scanned personal documents.

This case was documented with ChatGPT assistance. It is not affiliated with HP, Apple or OpenAI.

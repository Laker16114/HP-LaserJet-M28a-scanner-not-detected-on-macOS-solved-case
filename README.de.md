# HP LaserJet M28a unter macOS nicht als Scanner erkannt – gelöster Fall

[English](README.md) · [Русский](README.ru.md)

**Ergebnis:** USB-Scannen mit Apples „Digitale Bilder“ funktioniert wieder, ohne kostenpflichtige Software, virtuelle Maschine oder zusätzlichen Scanner-Treiber. Dies ist ein Erfahrungsbericht, keine allgemeine Erfolgsgarantie.

## Schnelle Wiederherstellung

Diese reversiblen Schritte zuerst versuchen, noch vor einem Firmware-Update.

1. Dokumente sichern und sicherstellen, dass kein Druck-, Scan- oder Firmware-Update-Vorgang läuft. USB-Kabel des Druckers abziehen.
2. ChatGPT, Google Chrome, „Digitale Bilder“ und andere Scanprogramme vollständig beenden (Cmd+Q). Befehle vorher kopieren.
3. Im Terminal ausführen:

   ```bash
   killall "HP Scanner 3" 2>/dev/null
   killall icdd 2>/dev/null
   sudo killall ippusbd
   ```

   Der letzte Befehl benötigt ein Administratorkennwort und beendet vorübergehend den IPP-over-USB-Prozess. Er deaktiviert den Dienst nicht dauerhaft und kann andere USB-Drucker kurzzeitig betreffen. Ein nicht laufender Prozess ist nicht unbedingt ein Fehler.
4. Drucker aus- und wieder einschalten, auf Betriebsbereitschaft warten und an einem zuverlässigen USB-Anschluss verbinden.
5. ChatGPT und Chrome geschlossen lassen und ausführen:

   ```bash
   open -a "Image Capture"
   ```

6. Vorschau und Speicherung eines Testscans prüfen. Falls der Scanner fehlt, Mac ohne Wiederherstellung der zuvor offenen Fenster neu starten.

Optional: `bash scripts/recover.sh`. Gatekeeper und SIP nicht deaktivieren.

## Getestete Konfiguration

| Komponente | Beobachteter Wert |
|---|---|
| Datum | 30.11.2026 |
| Drucker | HP LaserJet MFP M28a (nur USB) |
| USB-ID | `03f0:bf2a` |
| Mac | MacBook Air M1, ARM64 |
| macOS | 27.2.1, Build 26B131 (laut `sw_vers`) |
| Druckertreiber | 1.7.0 |
| HP Scanner 3 | 4.28.1, Build 210907 |
| HP Utility | 5.51.0 |
| Firmware | 20180809 → 20210121 |

## Diagnose und Verlauf

Drucken war möglich, aber „Digitale Bilder“, HP Easy Scan und NAPS2 (Apple, SANE, eSCL) erkannten den Scanner nicht. Der HP-Treiber enthielt ARM64-Code, die Signatur war gültig und Gatekeeper akzeptierte ihn als notarisiert. Der macOS-Bericht meldete Scan-Unterstützung, aber keine Scanner-UUID und keine zugeordnete Scan-App. HP-LEDM-USB-Schnittstellen waren vorhanden. eSCL-Abfragen an den lokalen IPP-over-USB-Dienst erhielten keine Antwort.

Anonymisierte Log-Auszüge:

```text
Google Chrome: failed to open HP LaserJet MFP M28-M31:
provider is already opened for exclusive access by pid [redacted], ChatGPT

ippusbd: send_request: WritePipe error:
kIOReturnNoDevice (no such device)
```

Ein Wechsel des USB-Anschlusses beseitigte spontane Verbindungsabbrüche. Die Neuinstallation des Treibers brachte keine Änderung. Ein Firmware-Update mit dem offiziellen HP-Programm war erfolgreich, behob das Scanproblem jedoch zunächst nicht. Nach dem Beenden der Anwendungen, dem Neustart der Prozesse und der erneuten USB-Verbindung wurde der Scanner unter den freigegebenen Geräten in „Digitale Bilder“ erkannt. Vorschau, Farbscan, PDF, JPEG und Auflösungseinstellungen wurden geprüft.

**Die genaue Ursache ist nicht bewiesen:** Mehrere Maßnahmen wurden gemeinsam durchgeführt. Das Log belegt einen USB-Zugriffskonflikt zwischen Anwendungen, aber nicht, dass ChatGPT den Scan-Treiber blockiert hat. Ob das Firmware-Update erforderlich war und ob das Problem beim erneuten Start der Anwendungen zurückkehrt, ist unbekannt.

## Weitere Diagnose

```bash
bash scripts/diagnose.sh
```

Das Skript schreibt einen lokalen Bericht, verändert keine Einstellungen und lädt nichts hoch. Vor einer Veröffentlichung personenbezogene Daten, Seriennummern und Pfade entfernen. Die Skripte wurden nachträglich erstellt und nicht separat unter macOS getestet; die manuellen Wiederherstellungsbefehle wurden im erfolgreichen Fall verwendet.

Firmware-Updates können das Gerät bei Fehlern unbrauchbar machen. Nur passende offizielle Pakete von [HP](https://support.hp.com/drivers) verwenden. Die Version 20210121 ist hier dokumentiert, aber keine Empfehlung für die aktuellste oder sicherste Version. Keine Firmware-Dateien werden verteilt.

Wenn die Anleitung hilft, gerne Modell, macOS-Version und wirksame Schritte melden. Bitte keine ungeschwärzten Logs oder persönlichen Dokumente veröffentlichen.

Mit Unterstützung von ChatGPT dokumentierter unabhängiger Erfahrungsbericht.

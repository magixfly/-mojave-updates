# Mojave Core – Online-Updates

Der Core (ESP32-S3 im Arrma Mojave) holt sich hier Firmware und SD-Dateien selbst:
Core-Webseite → Reiter **System** → **Online-Update** → „Nach Updates suchen“ → „Jetzt aktualisieren“.

- `manifest.json` – Inhaltsliste: Firmware-Version, Dateien mit Größe und MD5-Prüfsumme
- `firmware/` – Firmware-Dateien (`Core_V…bin`)
- `sd/` – Dateien, die 1:1 auf die SD-Karte kommen (`sd/player.html.gz` → `/player.html.gz`)
- `tools/manifest.py` – erzeugt `manifest.json` neu

Der Core lädt nur Dateien, deren Prüfsumme anders ist als auf der SD. Die Firmware nur, wenn die Version anders ist.

## THERMOGRIP (Senderheizung, Pico 2 W)

Ordner `thermogrip/` – der Pico holt sich hier neue Firmware selbst (`version.json` + Dateien mit Größe und CRC32).
Keine `config.txt` hochladen (WLAN-Passwörter).

## C-20T Head Tracking (ESP32-S3)

Ordner `c20t/` – Webseite des Geräts → Karte **Firmware update** → „Check now“ / „Update now“ (braucht Internet über HOME_SSID).
- `c20t/manifest.json` – Version, Datei, Größe, MD5, Neuerungen (`notes`)
- `c20t/firmware/` – nur die aktuelle `C20T_HeadTracking_V….bin`
- Neue Version: `python3 c20t/publish.py VERSION update.bin "Neuerung 1" …` (Build aus magixfly-firmware-builds)

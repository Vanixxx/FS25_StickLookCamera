# StickLook Camera (FS25)

Repository: https://github.com/Vanixxx/FS25_StickLookCamera

Absolute Joystick-Blicksteuerung für den Landwirtschafts-Simulator 25.
Die **Position/Richtung des Joysticks bestimmt direkt die Blickrichtung** der
Fahrzeugkamera – Stick nach hinten = Blick nach hinten, nach rechts = nach rechts usw.
Zusätzlich: Twist-Achse für Zoom (Außenkamera) bzw. FOV (Innenkamera),
Blickpunkt speichern, Rückblick auf Taste und vieles per settings.xml/Konsole einstellbar.

> Status: Vorabversionen (0.x). Version 1.0 folgt als erster offizieller Release.

## Funktionen
- Absolute Blicksteuerung: X = links/rechts (voller Ausschlag = nach hinten), Y = hoch/runter
- Nichtlineare X-Kurve (`yawExponent`) für feinfühlige Mitte und schnellen Rand
- Blickpunkt setzen/zurücksetzen, Rückblick 180° auf Taste, Aus/Ein
- Standard-Modus (aus): normale inkrementelle Kamerabewegung
- Twist/Buttons: Innen = FOV, Außen = Zoom, mit Beschleunigung und proportionaler Skalierung
- Kurze Einblendung des aktuellen FOV-/Zoom-Werts
- Alle Werte per `settings.xml` und Konsole einstellbar; wirken global auf alle Fahrzeuge

## Installation
1. Release-ZIP `FS25_StickLookCamera.zip` herunterladen: https://github.com/Vanixxx/FS25_StickLookCamera/releases
2. In den Mods-Ordner legen: `Dokumente/My Games/FarmingSimulator2025/mods/`.
3. Im Spiel aktivieren. Achsen/Tasten unter Optionen → Steuerung (Suche „StickLook") zuweisen.

## Einstellungen (settings.xml)
Beim ersten Laden legt der Mod die Datei an:
`Dokumente/My Games/FarmingSimulator2025/modSettings/FS25_StickLookCamera/settings.xml`
Gruppen: `look` (Umschauen), `twist` (FOV/Zoom-Tempo), `zoom` (Grenzen/Skalierung),
`impulse` (Beschleunigung), `display` (FOV/Zoom-Anzeige an/aus).
Eine kommentierte Vorlage liegt unter `src/docs/settings_default.xml`.

## Konsolenbefehle
- `slSet_<name> <wert>` – einzelne Einstellung setzen (z. B. `slSet_yawExponent 1.6`).
  Ohne Wert wird der aktuelle Wert angezeigt.
- `slInfo` – alle Werte anzeigen
- `slReload` – settings.xml neu einlesen
- `slSaveConfig` – aktuelle Werte in settings.xml speichern
- `slResetConfig` – Standardwerte wiederherstellen
- `slState` / `slDebug on|off` – Diagnose (werden vor 1.0 entfernt)

## Repository-Aufbau
- `src/` – Mod-Quellen (das wird zur Mod-ZIP)
- `assets/` – Quell-Grafiken (z. B. Icon-PNG)
- `CHANGELOG.md` – Änderungsverlauf
- `LICENSE` – Lizenz (CC BY-NC 4.0)

## Mod-ZIP bauen
Den **Inhalt** von `src/` (nicht den Ordner selbst) in eine ZIP packen,
sodass `modDesc.xml` im ZIP-Wurzelverzeichnis liegt. Dateiname: `FS25_StickLookCamera.zip`.

## Lizenz
CC BY-NC 4.0 – siehe `LICENSE`.

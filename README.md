# StickLook Camera (FS25)

Repository: https://github.com/Vanixxx/FS25_StickLookCamera

Absolute Joystick-Blicksteuerung für den Landwirtschafts-Simulator 25.
Die **Position/Richtung des Joysticks bestimmt direkt die Blickrichtung** der Fahrzeugkamera:

- Stick **vor/zurück** = Blick nach **unten/oben**
- Stick **links/rechts** = Blick **zur Seite**, mit zunehmendem Ausschlag bis **nach hinten**

Zusätzlich: Twist-Achse für Zoom (Außenkamera) bzw. FOV (Innenkamera),
Blickpunkt speichern, Rückblick auf Taste und vieles per settings.xml/Konsole einstellbar.

> Status: Vorabversionen (0.x). Version 1.0 folgt als erster offizieller Release.

## Funktionen
- Absolute Blicksteuerung: links/rechts = Blick zur Seite (voller Ausschlag = nach hinten), vor/zurück = Blick runter/hoch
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
Winkel in Grad. Kommentierte Vorlage: [docs/settings_default.xml](docs/settings_default.xml).
Jede Einstellung ist auch live per Konsole setzbar: `slSet_<name> <wert>`.

**Umschauen (`look`)**
- `maxYaw` – voller X-Ausschlag in Grad, 180 = Blick nach hinten (Standard: 180)
- `maxPitch` – voller Y-Ausschlag in Grad, hoch/runter (Standard: 45)
- `yawSensitivity` – Empfindlichkeit links/rechts, >1 = Maximum früher (Standard: 1.0)
- `yawExponent` – X-Achsen-Kurve: 1 = linear, >1 fein um die Mitte + schnell zum Rand (Standard: 1.0)
- `pitchSensitivity` – Empfindlichkeit hoch/runter (Standard: 1.0)
- `deadzone` – Totzone in der Stick-Mitte, 0..1 (Standard: 0)
- `smoothSpeed` – Glättung Absolut-Modus, niedrig = weich (Standard: 4.0)
- `standardSpeed` – Schwenktempo im Aus-/Standard-Modus, Grad pro Sekunde (Standard: 120)
- `inputSmoothSpeed` – Eingangsfilter gegen Achs-Zittern, niedrig = ruhiger (Standard: 12.0)
- `invertX` – links/rechts umkehren (Standard: false)
- `invertY` – hoch/runter umkehren (Standard: false)

**Twist – innen FOV, außen Zoom-Tempo (`twist`)**
- `twistFovSpeed` – FOV-Änderung innen, Grad pro Sekunde bei vollem Twist (Standard: 40)
- `fovMin` – engstes Blickfeld innen, Grad (Spiel-Minimum 60) (Standard: 60)
- `fovMax` – weitestes Blickfeld innen, Grad (Standard: 90)
- `twistZoomSpeed` – Zoom-Geschwindigkeit außen (Standard: 40)
- `invertTwist` – Twist-Richtung umkehren (Standard: false)

**Zoom – Außenkamera (`zoom`)**
- `zoomMinClamp` – nächester Zoom (Standard: 5)
- `zoomMaxClamp` – weitester Zoom (Standard: 100)
- `zoomProportional` – true = Schritt an Distanz koppeln, nah/fern gleiches Gefühl (Standard: true)
- `zoomRefDistance` – Referenzdistanz für die Skalierung (Standard: 15)
- `zoomScaleMin` – min. Distanz-Skalierung (ganz nah) (Standard: 0.3)
- `zoomScaleMax` – max. Distanz-Skalierung (ganz fern) (Standard: 20)
- `zoomScaleExponent` – Stärke des Distanz-Effekts, 1.0 = stark, kleiner = fern langsamer (Standard: 0.5)

**Impuls / Beschleunigung (`impulse`)**
- `fovStepDeg` – FOV-Schritt innen pro einzelnem Impuls, Grad (Standard: 2)
- `zoomStep` – Zoom-Schritt außen pro einzelnem Impuls (Standard: 0.15)
- `zoomAccelWindow` – ms: Impulse in dieser Zeit gelten als „schnell" (Standard: 250)
- `zoomAccelStep` – Zuwachs des Faktors pro schnellem Impuls (Standard: 0.6)
- `zoomAccelMax` – max. Beschleunigungsfaktor, 1.0 = keine (Standard: 6)
- `zoomAccelRampPerSec` – wie schnell die Beschleunigung aufbaut (Standard: 3)
- `zoomAccelDecayPerSec` – wie schnell sie bei Pause zurückfällt (Standard: 8)

**Anzeige (`display`)**
- `showInfo` – FOV-/Zoom-Wert beim Ändern kurz einblenden (Standard: true)

## Konsolenbefehle
Live-Tuning in der Entwickler-Konsole:
- `slSet_<name> <wert>` – einzelne Einstellung setzen (ohne Wert: aktuellen Wert anzeigen), z. B. `slSet_yawExponent 1.6`. Namen siehe Abschnitt „Einstellungen".
- `slInfo` – alle Werte anzeigen
- `slReload` – settings.xml neu einlesen
- `slSaveConfig` – aktuelle Werte in settings.xml speichern
- `slResetConfig` – Standardwerte wiederherstellen

## Mod-ZIP bauen
Den **Inhalt** von `src/` (nicht den Ordner selbst) in eine ZIP packen,
sodass `modDesc.xml` im ZIP-Wurzelverzeichnis liegt. Dateiname: `FS25_StickLookCamera.zip`.

## Lizenz
CC BY-NC 4.0 – siehe `LICENSE`.

# StickLook Camera – Changelog

## 0.15.15
- ModHub-Anpassungen (GIANTS TestRunner / Guidelines):
  - descVersion auf 111 angehoben.
  - Beschreibung (EN/DE) nach Script-Mod-Vorlage (Description / Hotkeys / GitHub); alle 10 Aktionen gelistet, Hinweis auf fehlende Tastenvorbelegung.
  - Eindeutiger globaler Klassenname: JoystickCamera -> StickLookCamera; Spezialisierungsname stickLookCamera.
  - spec.actionEvents in onLoad initialisiert.
  - print() entfernt (Versionsmarker weg); Fallback-Meldung via Logging.warning statt print.
  - Packaging build.ps1: Release-ZIP nur aus Positivliste (ohne docs/).

## 0.15.14
- Diagnosebefehle `slDebug`/`slState` und die Debug-Einblendung entfernt (Aufräumen Richtung 1.0).

## 0.15.13
- Alle Einstellungen wirken jetzt konsistent global auf alle Fahrzeuge (direkt aus der zentralen Tabelle gelesen). Fahrzeug-Zwischenspeicher und applyAll/applySettings entfernt. Nur die Blickpunkte (baseYaw/basePitch) bleiben pro Fahrzeug.

## 0.15.12
- Einstellungsaenderungen (Konsole/settings.xml/Reset/Reload) wirken jetzt auf ALLE geladenen Fahrzeuge, nicht nur auf das aktuelle.

## 0.15.11
- Diagnose: `slDebug on/off` blendet live den X-Achswert, das berechnete amount und den Exponenten ein (zur Fehlersuche der yawExponent-Kurve).

## 0.15.10
- Diagnosebefehl `slState`: zeigt den live angewendeten Zustand (An/Aus, yawExponent, yawSensitivity, deadzone, maxYaw).

## 0.15.9
- Konsole: `slSet_<name>` ohne Wert zeigt jetzt den aktuell eingestellten Wert an.

## 0.15.8
- Neue Einstellung `yawExponent` (X-Achsen-Kurve): 1 = linear, >1 = feinfühlig um die Mitte und schneller zum Anschlag (z.B. 1.6 ≈ 50% Stick → 60°, 100% → 180°).

## 0.15.7
- Neues Mod-Icon.

## 0.15.6
- Fix: Mit deadzone = 0 wurde die FOV-/Zoom-Anzeige nie ausgeblendet (Steuerung galt als "immer aktiv"). Kleine Mindest-Totzone (0.001) eingebaut; „kein Input" zählt wieder als kein Input.

## 0.15.5
- Neuer Konsolenbefehl `slResetConfig`: stellt alle Standardwerte wieder her (live; dauerhaft mit `slSaveConfig`).

## 0.15.4
- Standardwerte geändert: deadzone = 0, zoomMaxClamp = 100.

## 0.15.3
- Konsolenbefehle umgebaut: pro Einstellung `slSet_<name> <wert>` (z.B. `slSet_maxYaw 200`). Beim Tippen von "slSet_" werden alle vorgeschlagen. Generisches `slSet <name>` (ohne Vorschlaege) entfernt.
- fovMin-Standard auf 60 (Spiel-Minimum).
- Doppelte slSaveConfig-Registrierung entfernt.

## 0.15.2
- FOV-/Zoom-Anzeige per settings.xml ein-/ausschaltbar (`display showInfo`), auch per `sl_showInfo true/false`.
- Transparenz der Anzeige auf 70%.

## 0.15.1
- Zoom-Anzeige ergänzt (Außenkamera) analog zur FOV-Anzeige.
- Einblendung insgesamt dezenter: kleiner, weiter unten, leicht transparent.

## 0.15.0
- Kurze FOV-Anzeige: beim Ändern des Blickfelds (Innenkamera) wird der aktuelle FOV-Wert eingeblendet und blendet nach ~1,5 s sanft aus.

## 0.14.1
- Neuer Konsolenbefehl `slSaveConfig`: schreibt die aktuellen Werte (inkl. per `slSet` geänderter) formatiert zurück in die settings.xml.

## 0.14.0
- Alle Einstellungen aus settings.xml sind jetzt per Konsole setzbar: generisch `slSet <name> <wert>` und je Einstellung `sl_<name> <wert>`.
- `slReload` liest die settings.xml wirklich neu ein und wendet sie sofort an (auch nach manueller Datei-Aenderung).
- `slInfo` listet alle aktuellen Werte.
- maxYaw kann jetzt ueber 180 Grad gesetzt werden (interne Begrenzung folgt dem Wert).
- Neues Mod-Icon.
- settings.xml ist die einzige Konfigurationsquelle (Werte wirken live auf das aktuelle Fahrzeug).

## 0.13.0
- settings.xml wird jetzt schön formatiert und kommentiert angelegt (eine Einstellung pro Zeile, mit Standardwerten).
- Debug-Funktionen entfernt (Kamera-Dump, Diagnose-Logs, debug-Schalter).
- Changelog ergänzt, alte Versionen werden archiviert.

## 0.12.x
- modSettings-Loader: liest/erzeugt `modSettings/FS25_StickLookCamera/settings.xml`.
- Crash-Fixes: fehlender Helfer-Block wiederhergestellt, Loader komplett absturzsicher, Timing korrigiert.
- Fehlende l10n-Texte für Achsenrichtungen (_1/_2) ergänzt.
- Versions-Meldung beim Laden.

## 0.11.0
- Konsolenbefehle zum Live-Tunen: `slZoomSpeed`, `slZoomRef`, `slZoomExp`, `slZoomMin`, `slZoomMax`, `slFovSpeed`, `slReload`, `slInfo`.

## 0.10.x
- Twist-Achse: Innenkamera = FOV, Außenkamera = Zoom.
- Zoom/FOV auch per Tasten; Encoder-Beschleunigung (schnelles Drehen = schneller).
- Zoom-Begrenzung (Min/Max) und proportionaler Zoom (nah/fern gleichmäßiges Gefühl).

## 0.9.x
- Höhere Glättung; Eingangsfilter gegen Achs-Zittern.

## 0.6 – 0.8
- Blickpunkt-Interpolation (voller Ausschlag erreicht immer das Maximum).
- Tastenstaffelung: 3s setzen / 5s Standard / 7s aus-ein (später 2/3/4s), Live-Feedback.
- Eigene Tasten: Blickpunkt setzen/zurücksetzen, Aus/Ein, Rückblick 180°.
- Standard-Modus bei „Aus": normale inkrementelle Kamerabewegung.
- Umbenennung in „StickLook Camera", neues Icon.

## 0.0 – 0.5
- Erststart: absolute Joystick-Blicksteuerung (Stick-Richtung = Blickrichtung).
- Getrennte Achsen: X = links/rechts (stärker = weiter nach hinten), Y = vor = runter / zurück = hoch.
- Blickmittelpunkt setzen, Empfindlichkeit, erste Tasten.

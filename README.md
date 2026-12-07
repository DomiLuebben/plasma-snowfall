# Winter Snowfall — KDE Plasma 6 Wallpaper Plugin

Ein natives KDE Plasma 6 Wallpaper-Plugin (`com.domi.snowfall`), das dein gewähltes Hintergrundbild mit sanftem, mehrschichtigem 60-fps-Schneefall und optionaler Schnee-Anhäufung kombiniert.

## Features

- **Eigenes Hintergrundbild** mit wählbarer Skalierung (`PreserveAspectCrop`, `PreserveAspectFit`, `Stretch`, `Tile`, `Pad`)
- **Mehrschichtiger Schneefall** mit Tiefeneffekt (Größe, Geschwindigkeit, Opazität), sanftem Sinus-Wiegen und Windböen
- **Optionale Schnee-Anhäufung** am unteren Bildschirmrand (weiche Schneedecke mit Konfigurationsoptionen für Höhe & Wachstumsrate)
- **Optionaler Dock-Schnee** auf Höhe einer Dock-Oberkante (`Dock-Höhe ab unten` und `Dock-Breite` einstellbar)
- Vollständig konfigurierbar direkt über **Desktop und Hintergrundbild einrichten…**

## Installation

```bash
kpackagetool6 -t Plasma/Wallpaper -i .
```

Zum Aktualisieren nach Änderungen:

```bash
kpackagetool6 -t Plasma/Wallpaper -u .
```

Danach **Rechtsklick auf den Desktop → Desktop und Hintergrundbild einrichten… → Hintergrundbild-Typ: Winter Snowfall**.

## Lizenz

GPLv3+

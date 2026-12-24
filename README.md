# Bruchbude

Ein Einbruchsspiel in einer Spielzeugstadt aus dem Bausatz. Du schaust schräg von oben, Häuser klappen auf wie Puppenhäuser, und du räumst die Bank aus: leise mit Dietrich und Quakente oder laut mit Dynamit.

**Spielen:** https://ercan1987.github.io/bruchbude/ (Rechner und Handy, hoch oder quer)

## Steuerung
- Tippen oder klicken: hinlaufen und benutzen. Halten: hinterherlaufen
- WASD oder Pfeile: laufen, E: benutzen, 1 bis 3: Werkzeuge, M: Ton, Mausrad oder zwei Finger: Zoom

## Entwickeln
Godot 4.8, GL-Compatibility-Renderer. Alle Formen entstehen aus Code, es gibt keine 3D-Dateien.

- `scripts/kit.gd`: Baukasten für runde Formen
- `scripts/city.gd`: Stadt, Wege, Sichtlinien, Aufklappen der Bank
- `scripts/game.gd`: Ablauf, Steuerung, Kamera, Grafik-Automatik
- `scripts/figure.gd`, `guard.gd`, `car.gd`: Figuren, Wachen und Polizei, Autos
- `scripts/hud.gd`, `sfx.gd`: Anzeige, Klänge
- `tools/make_sound.py`: erzeugt Klänge und Musik
- `tests/lauf.sh bruch 640x360`: spielt alle Abläufe durch. `ehrlich`: Testspieler ohne Schummeln. `look`: Bilder nach `/tmp`
- `web/bauen.sh`: baut die Webversion nach `docs/`

Wo das Projekt steht und was als Nächstes kommt: [STAND.md](STAND.md)

Schriften: Bowlby One und Nunito (SIL Open Font License).

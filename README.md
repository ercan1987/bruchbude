# Bruchbude

Ein Einbruchsspiel in einer Spielzeugstadt aus dem Bausatz, mit endlos vielen Leveln. Du räumst Bäckereien, Hotels, Schlösser und Ämter aus, flüchtest mit dem Auto quer über den Basteltisch und baust mit der Beute deine krumme Bude aus. Leise mit Dietrich, Wurst und Tarnung oder laut mit Dynamit, Seife und Hechtrolle. Jedes Level wertet nach Punkten, höchstens gibt es fünf Sterne. Jedes zehnte Level ist ein Meisterstück: Bank, Museum, Villa, Keksfabrik, Goldzug, Zoo.

**Spielen:** https://ercan1987.github.io/bruchbude/ (Rechner und Handy, hoch oder quer)

## Steuerung
- **Bruch:** Tippen oder klicken: hinlaufen und benutzen. Halten: hinterherlaufen. WASD oder Pfeile: laufen, E: benutzen, Leertaste oder rechte Maustaste: hechten, 1 bis 7: Werkzeuge, Mausrad oder zwei Finger: Zoom
- **Schloss:** im grünen Feld tippen (oder E)
- **Flucht:** Finger oder Maus ziehen, Pfeile oder A und D: lenken. Leertaste: Seife werfen, Umschalt: Turbo
- M: Ton

## Entwickeln
Godot 4.8, GL-Compatibility-Renderer. Alle Formen entstehen aus Code, es gibt keine 3D-Dateien.

- `scripts/buehne.gd`, `malen.gd`: Grundlage für Szenen und Anzeigen
- `scripts/levels.gd`, `scripts/orte/level.gd`: Plan und Baukasten der Level. `scripts/karte.gd`, `karte_hud.gd`: Levelkarte, Start und Ergebnis
- `scripts/game.gd`, `hud.gd`: der Bruch. `scripts/city.gd`, `scripts/orte/`: die Meisterstücke
- `scripts/fahrt.gd`, `fahrt_hud.gd`, `kram.gd`: die Flucht
- `scripts/bude.gd`, `bude_hud.gd`, `kasse.gd`: Zuhause, Ausbau, Speichern
- `scripts/figure.gd`, `guard.gd`, `hund.gd`, `pinguin.gd`, `strauss.gd`, `schwein.gd`, `rudi.gd`, `saug.gd`, `car.gd`: alles, was sich bewegt
- `scripts/kit.gd`: Baukasten für runde Formen. `scripts/sfx.gd`, `tools/make_sound.py`: Klänge und Musik
- `node tests/web.js <Test> 640x360`: Tests im Browser, ohne Godot. `lesen`: Schreibfehler, `bruch`: Bank, `tempo`: andere Orte, `neues`: Werkzeuge, Zoo, Drehs und ganzer Kreislauf, `jagen`: Flucht, `hutte`: Karte und Bude, `echte`: Testspieler ohne Schummeln, `bauen`: baut viele Level und prüft sie, `spiel`: Testdieb spielt Level, `fotos` und `innen`: Bilder
- `node tests/klick.js`: klickt die fertige Version durch, mit Adresse auch die Live-Seite
- `web/packen.py`: aktualisiert `docs/` ohne Godot. `web/bauen.sh`: baut mit Godot

Wo das Projekt steht und was als Nächstes kommt: [STAND.md](STAND.md)

Schriften: Bowlby One und Nunito (SIL Open Font License).

# Stand von Bruchbude

Zuletzt: 24.12.2026. **Neuer Chat? Zuerst diese Datei lesen.**

Spielbar: https://ercan1987.github.io/bruchbude/ · Repo: `ercan1987/bruchbude`, GitHub Pages aus `docs/` auf `main`

## Worum es geht
Entstanden aus dem Projekt Rohbau, seit 24.12.2026 komplett eigenständig. Urteil von Ercan zur Testszene: „ein komplett eigenständiges, aber sehr witziges Game“. Die Richtung steht also.

Wünsche von Ercan, die weiter gelten:
- Darf sich nicht wie Arbeit anfühlen: keine Sammellisten, keine Wartezeiten, sofort Action
- Klare Führung: Man weiß immer, was zu tun ist
- Lebendige Stadt mit Menschen und Fahrzeugen
- Muss am Handy flüssig laufen
- Kein Nachbau eines anderen Spiels, weder im Gefühl noch im Aussehen
- Antworten auf Deutsch, knapp und einfach. Einrichtung, Veröffentlichen und Hochladen erledigt Claude selbst

## Was fertig ist
Fünf Orte, auf dem Titel als Karten frei wählbar. Alle sind Testlevel: Ercan spielt sie an und sagt, was gut ist und was nicht.

| Ort | Eigener Trick | Werkzeuge |
|---|---|---|
| Bank am Kai | Hintertür, Büro mit Kamera, Tresor | Dynamit, Wand, Ente |
| Museum | Halle ist erlaubt, Säle nicht. Laser im Takt und wandernd, Strom im Büro 25 s abstellen. Goldene Nase wiegt 4 | Dynamit, Wand, Ente |
| Villa Protz (Nacht) | Zwei Hunde riechen im Umkreis, bellen Wachen herbei und klauen Beute in die Hütte. Loch links in der Hecke. Goldenes Klo wiegt 3 | Wurst, Ente, Wand |
| Keksfabrik | Fließbänder schieben alle, Stempel drücken platt (auch Wachen), Goldkekse fahren im Kreis, Band nach draußen, Not-Aus 18 s | Dynamit, Wand, Ente |
| Goldzug | Zug hält 100 s, Waggons sprengen oder knacken, Polizei kommt später als sonst | Dynamit, Wand, Ente |

Überall gleich: Wachen mit Sichtkegeln, Sack von hinten überziehen, Beute auf dem Rücken (Gewicht höchstens 6, macht langsamer), ins Auto werfen, abhauen. Bei Alarm Polizei in Wellen. Drei Sterne, bestes Ergebnis wird im Browser gemerkt.

## Aufbau
`Game` ist der Ablauf, `City` die Grundlage. Jeder Ort ist eine Datei in `scripts/orte/` und legt Beute, Wachen, Türen (`tuer`, `tor`), Benutzbares (`dinge`), Kameras, Licht und eigene Regeln (`tick`, `schub`) fest. Neuer Ort: Datei anlegen, in `Game.ORTE` und `Game.ort()` eintragen.

## Regeln für den Stil
- Keine Würfelwelt, keine Pixelmuster, keine Noppen auf Bauteilen, kein Rohstoffabbau, keine Werkbank
- Runde Kanten, Plastikglanz, unscharfer Bildrand wie bei einem Modell, Schneidematte als Tisch
- Figuren: Bohnenkörper, große Nase, Fäustlinge. Schusswaffen gibt es nicht, der Ton bleibt komisch
- Ganze Bauteile setzen statt Block für Block, wenig Text

## Technische Stolpersteine
- Farben in `kit.gd` nicht nach linear umrechnen, der Renderer zeigt sie so, wie sie sind
- Mit und ohne Schatten braucht die Sonne verschiedene Stärken (`g_day`, gesetzt in `Game._level`)
- Wachen nutzen ein eigenes Wegenetz (`City.hunt`), in dem gesetzte Wände teuer, aber passierbar sind
- **Ohne Godot bauen:** Godot 4.8 war im Arbeitsbereich zuletzt nicht zu bekommen. `python3 web/packen.py` tauscht Skripte und Shader in `docs/index.pck` aus, der Rest (Klänge, Schriften, Einstellungen, `main.tscn`) bleibt aus dem alten Paket. Neue Klänge deshalb aus Code (`Sfx.bau`). Mit Godot geht weiter `web/bauen.sh`
- **Testen ohne Godot:** `node tests/web.js <Test> 640x360`. Bei Schreibfehlern zuerst `lesen`, das zeigt den ersten echten Fehler
- Die Webversion meldet Laufzeitfehler in Skripten kaum, nur Schreibfehler
- Glanz 1.0 in `Kit.col` heißt: leuchtet selbst (Lampen, Laser)
- Tests laufen in Spielzeit, ohne Grafikkarte also langsam: kleine Fenstergröße wählen

## Noch nicht geprüft
- Echtes Handy, iPhone/Safari, Tempo der neuen Orte dort
- Musik und Klänge wurden nie angehört, auch Bellen, Zugpfiff und Stempel nicht
- Schwierigkeit: Ein ehrlicher Testspieler (`echte`, je 3 Läufe) schafft Museum leise, Villa und Keksfabrik oft mit Alarm, den Goldzug in 2 von 3 Läufen. Ganz leer räumen hat noch niemand probiert

## Nächste Schritte
1. Ercans Urteil zu den vier neuen Orten einholen, Gutes ausbauen, Schwaches streichen
2. Die Bruchbude selbst: Versteck, das man mit der Beute ausbaut
3. Neue Bauteile: Rampe, Sprungschanze, Tunnel
4. Verfolgungsfahrt zum Mitlenken

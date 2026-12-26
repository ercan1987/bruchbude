# Stand von Bruchbude

Zuletzt: 26.12.2026, großer Umbau. **Neuer Chat? Zuerst diese Datei lesen.**

Spielbar: https://ercan1987.github.io/bruchbude/ · Repo: `ercan1987/bruchbude`, GitHub Pages aus `docs/` auf `main`

## Worum es geht
Eigenständiges, witziges Einbruchsspiel in einer Spielzeugstadt. Urteil von Ercan zur ersten Szene: „ein komplett eigenständiges, aber sehr witziges Game“. Am 26.12.2026 wollte er es „maximal umbauen, auf maximalen Spielspaß setzen und Abwechslung reinbauen“. Dieser Umbau ist online, sein Urteil dazu fehlt noch.

Wünsche von Ercan, die weiter gelten:
- Darf sich nicht wie Arbeit anfühlen: keine Sammellisten, keine Wartezeiten, sofort Action
- Klare Führung: Man weiß immer, was zu tun ist
- Lebendige Stadt mit Menschen und Fahrzeugen
- Muss am Handy flüssig laufen
- Kein Nachbau eines anderen Spiels, weder im Gefühl noch im Aussehen
- Antworten auf Deutsch, knapp und einfach. Einrichtung, Veröffentlichen und Hochladen erledigt Claude selbst

## Der Kreislauf
**Bude → Bruch → Flucht → Bude.** In der Bude Ort antippen, Beute holen, ins Auto, Verfolgungsfahrt selbst lenken, daheim Geld zählen und die Bude ausbauen. Wer erwischt wird, behält Trickgeld und ein Zehntel der Beute.

**Bude:** 9 Ausbauten, jeder steht sichtbar da und kann etwas. Schuhe 8k, Sack 12k, Seife 16k, Raketenauto 24k, Feder 32k, Waschbär Rudi 45k, Gärtnerei (Tarnung) 60k, Magnet 80k, Palast 250k (nur Quatsch, Name wird „Bruchpalast“). Gestohlene Hauptstücke stehen als Trophäen im Garten.

**Drehs:** Nach jedem Versuch bekommt der Ort einen neuen Zufallsdreh mit Geldfaktor: Glatteis, Stromausfall, Entenplage, Riesenbeute, Mondtag, Doppelschicht, Schrumpftag, Großalarm, Knalltag, Nachtschicht, Geldregen. Sie wirken auch in der Fahrt. Der erste Besuch ist immer normal.

**Im Bruch neu:** Hechtrolle (Leertaste, Knopf rechts) reißt Wachen um und befreit aus dem Griff. Seife, Sprungfeder, Topfpflanze, Magnet. Schlösser: bei Grün tippen geht viel schneller. Freche Aktionen geben Trickgeld, in Folge bis x5. Flüchtendes Sparschwein, zwei zufällige Beutestücke, wechselnde Wachrunden.

**Fahrt:** 6 Strecken über riesige Alltagssachen, Abschnitte zufällig gemischt. Schanzen, Verkehr, Kegel, Pfützen, Turbo, Zuckertürme. Polizei rammt, lässt sich abdrängen, einseifen oder auf Hindernisse locken. Treffer kostet einen Sack, den man wieder einsammeln kann. Ohne Alarm kommt nur eine Streife und die Strecke ist kürzer.

| Ort | Eigener Trick |
|---|---|
| Bank am Kai | Hintertür, Büro mit Kamera, Tresor |
| Museum | Halle erlaubt, Säle nicht. Laser, Strom im Büro 25 s abstellen. Goldene Nase wiegt 4 |
| Villa Protz (Nacht) | Zwei Hunde riechen und klauen Beute. Loch links in der Hecke. Goldenes Klo wiegt 3 |
| Keksfabrik | Fließbänder, Stempel, Goldkekse, Not-Aus 18 s |
| Goldzug | Hält 100 s, Waggons sprengen oder knacken |
| Zoo Schnatter (neu) | Pinguine anfassen, dann laufen sie nach. Straußendame Gisela bewacht das Goldei und rammt alles. Affen petzen |

## Aufbau
- `Buehne` ist die Grundlage jeder Szene (Kamera, Sonne, Grafik-Automatik, Staub, Szenenwechsel mit `tausche`). Darauf bauen `Game` (Bruch), `Fahrt` und `Bude` auf
- `Malen` ist die Grundlage jeder Anzeige (Kästen, Schrift, Symbole, Sprüche): `Hud`, `FahrtHud`, `BudeHud`
- `Kasse`: Geld, Sterne, Ausbauten, Drehs, Speichern. Preise und Texte stehen dort oben
- `City` ist die Grundlage der Orte in `scripts/orte/`. Neuer Ort: Datei anlegen, in `Game.ORTE`, `Game.ort()` und `Fahrt.WELT` eintragen
- `Beute`: Beutestücke. `Kram`: riesige Sachen auf der Strecke. `Pinguin`, `Strauss`, `Schwein`, `Rudi`, `Hund`: Tiere
- Neuer Streckenabschnitt: Funktion `_m_name` in `fahrt.gd`, gibt die Länge zurück, Name in `pool` eintragen

## Regeln für den Stil
- Keine Würfelwelt, keine Pixelmuster, keine Noppen auf Bauteilen, kein Rohstoffabbau, keine Werkbank
- Runde Kanten, Plastikglanz, unscharfer Bildrand wie bei einem Modell, Schneidematte als Tisch
- Figuren: Bohnenkörper, große Nase, Fäustlinge. Schusswaffen gibt es nicht, der Ton bleibt komisch
- Ganze Bauteile setzen statt Block für Block, wenig Text

## Technische Stolpersteine
- **Einzeiler mit `if`:** Endet eine Zeile mit `...; if a: b` und die nächste beginnt mit `else` oder `elif`, gehört das zum inneren `if`. Dann lieber mehrzeilig schreiben
- `match` in einer Funktion, die direkt als Argument steht, versteht Godot nicht. Eigene Funktion nehmen
- Farben in `kit.gd` nicht nach linear umrechnen, der Renderer zeigt sie so, wie sie sind
- Mit und ohne Schatten braucht die Sonne verschiedene Stärken (`g_day`, gesetzt in `Buehne._level`)
- Die Fahrt biegt die Welt im Schattierer (`g_biege`). Kopien von `Kit.material()` brauchen den Wert auch (`Fahrt._kopien`)
- Netze, die öfter vorkommen, über `Kit.lager(name, bau)` holen. `Kit.box` ohne `taper` ist schnell, mit `taper` langsam
- Die Grafikstufe (`Buehne.level`) gilt über Szenen hinweg, sinkt bei Rucklern und steigt wieder, wenn es flüssig läuft. Im Hintergrund-Tab wird nicht gemessen
- Wachen nutzen ein eigenes Wegenetz (`City.hunt`), in dem gesetzte Wände teuer, aber passierbar sind
- **Ohne Godot bauen:** Godot 4.8 ist im Arbeitsbereich nicht zu bekommen. `python3 web/packen.py` tauscht Skripte und Shader in `docs/index.pck` aus und legt neue Musik (`.ogg`) roh dazu. Der Rest bleibt aus dem alten Paket. Neue Klänge aus Code (`Sfx.CODE`). Mit Godot geht weiter `web/bauen.sh`
- **Testen ohne Godot:** `node tests/web.js <Test> 640x360`. Bei Schreibfehlern zuerst `lesen`. Testnamen brauchen genau fünf Zeichen
- Die Webversion meldet Laufzeitfehler in Skripten kaum, nur Schreibfehler
- Glanz 1.0 in `Kit.col` heißt: leuchtet selbst (Lampen, Laser)
- Tests laufen in Spielzeit, ohne Grafikkarte also langsam: kleine Fenstergröße wählen, `bruch` braucht `ZEIT=540`

## Noch nicht geprüft
- Echtes Handy, iPhone/Safari, Tempo dort
- Musik und Klänge wurden nie angehört, auch die neue Musik für Fahrt und Bude nicht
- Schwierigkeit und Geldtempo mit echten Menschen. Testspieler ohne Schummeln: Bank 3 von 4, die anderen fünf Orte schafft er (Goldzug nur, wenn er sich freihechtet). Fahrt: verliert meist 1 bis 2 von 5 Säcken

## Nächste Schritte
1. Ercans Urteil: Was macht Spaß, was nervt? Pro Ort weiter „behalten, ändern oder weg“
2. Geldtempo und Schwierigkeit nach seinem Eindruck einstellen
3. Ideen: mehr Orte (Kaufhaus, Kreuzfahrtschiff), eigene Hindernisse je Strecke, Endgegner auf der Flucht, zwei Spieler

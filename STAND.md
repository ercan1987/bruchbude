# Stand von Bruchbude

Zuletzt: 26.12.2026, endlose Level mit Levelkarte. **Neuer Chat? Zuerst diese Datei lesen.**

Spielbar: https://ercan1987.github.io/bruchbude/ · Repo: `ercan1987/bruchbude`, GitHub Pages aus `docs/` auf `main`

## Worum es geht
Eigenständiges, witziges Einbruchsspiel in einer Spielzeugstadt. Urteil von Ercan zur ersten Szene: „ein komplett eigenständiges, aber sehr witziges Game“. Am 26.12.2026 wollte er es „maximal umbauen, auf maximalen Spielspaß setzen und Abwechslung reinbauen“. Danach wünschte er sich: mehr Level mit mehr Tiefe, immer schwieriger, ein Handyspiel à la Candy Crush mit praktisch endlosen Leveln, Auswertung nach Highscore, höchstens 5 Sterne. Das ist jetzt drin, sein Urteil dazu fehlt noch. (Mit „à la Candy Crush“ ist der Aufbau gemeint, nicht das Aussehen.)

Wünsche von Ercan, die weiter gelten:
- Darf sich nicht wie Arbeit anfühlen: keine Sammellisten, keine Wartezeiten, sofort Action
- Klare Führung: Man weiß immer, was zu tun ist
- Lebendige Stadt mit Menschen und Fahrzeugen
- Muss am Handy flüssig laufen
- Kein Nachbau eines anderen Spiels, weder im Gefühl noch im Aussehen
- Antworten auf Deutsch, knapp und einfach. Einrichtung, Veröffentlichen und Hochladen erledigt Claude selbst

## Der Kreislauf
**Karte → Level → (Flucht) → Abrechnung mit Sternen → nächstes Level.** Beim allerersten Start geht es sofort mit Level 1 los. Kein Warten, keine Leben. Wer erwischt wird, behält Trickgeld und ein Zehntel der Beute. Ohne Alarm fällt die Verfolgungsfahrt weg und es gibt den Leise-Bonus.

**Level (`scripts/levels.gd`):** Aus der Nummer entsteht immer derselbe Plan, deshalb sind Rekorde vergleichbar. Ein Ende gibt es nicht.
- Zehn Level sind eine Welt. Level 5 ist jeweils eine reine Flucht, Level 10 ein **Meisterstück** (die sechs handgebauten Orte, reihum), der Rest entsteht aus dem Baukasten `scripts/orte/level.gd`: 13 Gebäudearten (Bäckerei, Hotel, Schloss, Amt, Labor ...), 2 bis 12 Räume
- Neues kommt nach und nach dazu (Tabelle `MECH`): Wachen 2, Kameras 4, Flucht 5, Schlüssel am Gürtel 6, Laser 7, Lüftungsschacht 8, Hund 9, Dreh 11, Fließband 12, Flitzer 13, Pinguine 14, Stempel 16, Zeitdruck 17, Brocken 18, Kühlraum 22, Saugroboter 24, Doppeldreh 26, Gisela 28
- Schwierigkeit: `haerte(n)` steigt erst schnell, dann langsam gegen 1 (Level 45: 0,63). Davon hängen Wachen, Lichtkegel, Schloss, Polizei, Zahl der Räume und die Fahrt ab. Dazu gibt es ein Budget, aus dem die Hindernisse gekauft werden
- Ziele: Beute für x €, ein Hauptstück klauen oder Pinguine retten, manchmal mit Zeitlimit
- Punkte = Beute + Trickgeld + Leise-Bonus (25 %) + Tempo-Bonus. Ziel erreicht = 1 Stern, 5 Sterne nur mit fast aller Beute, leise und flott (`_stufen`). Derselbe Trick bringt jedes Mal weniger, Trickgeld ist auf ein Drittel der Beute gedeckelt
- Wer ein Level zweimal nicht schafft, trifft danach auf müdere Wachen (`Game.neu`)
- **Zum Ausprobieren:** `?level=40` an die Adresse hängen, dann ist alles bis Level 40 frei (bleibt gespeichert)

**Karte (`scripts/karte.gd`):** endloser Weg über den Basteltisch, jedes Level hat sein Häuschen, Startfenster mit Ziel und Neuem, Ergebnisfenster mit Sternen und Rekord.

**Bude:** reiner Ausbau, 9 Dinge mit bis zu 5 Stufen (Preis x1, x2, x4, x7, x12). Schuhe 8k, Sack 12k, Seife 16k, Raketenauto 24k, Feder 32k, Waschbär Rudi 45k, Gärtnerei (Tarnung) 60k, Magnet 80k, Palast 250k (nur Quatsch, eine Stufe). Hauptstücke der Meisterstücke stehen als Trophäen im Garten.

**Drehs:** Glatteis, Stromausfall, Entenplage, Riesenbeute, Mondtag, Doppelschicht, Schrumpftag, Großalarm, Knalltag, Nachtschicht, Geldregen. Gehören fest zum Level und wirken auch in der Fahrt.

**Im Bruch:** Hechtrolle (Leertaste, Knopf rechts) reißt Wachen um und befreit aus dem Griff. Seife, Sprungfeder, Topfpflanze, Magnet. Schlösser: bei Grün tippen geht viel schneller. Freche Aktionen geben Trickgeld, in Folge bis x5. Flüchtendes Sparschwein.

**Fahrt:** 6 Strecken über riesige Alltagssachen, Abschnitte zufällig gemischt. Schanzen, Verkehr, Kegel, Pfützen, Turbo, Zuckertürme. Polizei rammt, lässt sich abdrängen, einseifen oder auf Hindernisse locken. Treffer kostet einen Sack, den man wieder einsammeln kann.

| Meisterstück | Eigener Trick |
|---|---|
| Bank am Kai | Hintertür, Büro mit Kamera, Tresor |
| Museum | Halle erlaubt, Säle nicht. Laser, Strom im Büro 25 s abstellen. Goldene Nase wiegt 4 |
| Villa Protz (Nacht) | Zwei Hunde riechen und klauen Beute. Loch links in der Hecke. Goldenes Klo wiegt 3 |
| Keksfabrik | Fließbänder, Stempel, Goldkekse, Not-Aus 18 s |
| Goldzug | Hält 100 s, Waggons sprengen oder knacken |
| Zoo Schnatter | Pinguine anfassen, dann laufen sie nach. Straußendame Gisela bewacht das Goldei und rammt alles. Affen petzen |

## Aufbau
- `Buehne` ist die Grundlage jeder Szene (Kamera, Sonne, Grafik-Automatik, Staub, Szenenwechsel mit `tausche`). Darauf bauen `Karte`, `Game` (Bruch), `Fahrt` und `Bude` auf
- `Malen` ist die Grundlage jeder Anzeige (Kästen, Schrift, Symbole, Sprüche): `KarteHud`, `Hud`, `FahrtHud`, `BudeHud`
- `Levels`: Plan je Nummer. `OrtLevel`: baut daraus Räume, Türen, Möbel, Wachen. Neue Gebäudeart: Eintrag in `OrtLevel.THEMEN`. Neues Hindernis: Eintrag in `Levels.MECH`, Bau in `OrtLevel`. **Achtung:** Wer an `Levels._bau` die Reihenfolge der Zufallszahlen ändert, ändert alle Level und damit den Sinn alter Rekorde. Neues Hindernis deshalb erst ab hoher Nummer
- `Kasse`: Geld, Sterne und Rekord je Level, Ausbauten, Abrechnung, Speichern. Preise und Texte stehen dort oben
- `City` ist die Grundlage der Orte in `scripts/orte/`. Neues Meisterstück: Datei anlegen, in `Game.ORTE`, `Game.ort()` und `Levels.MEISTER` eintragen
- `Beute`: Beutestücke. `Kram`: riesige Sachen auf der Strecke. `Pinguin`, `Strauss`, `Schwein`, `Rudi`, `Hund`: Tiere. `Saug`: Saugroboter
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
- Die Grafikstufe (`Buehne.guete`) gilt über Szenen hinweg, sinkt bei Rucklern und steigt wieder, wenn es flüssig läuft. Im Hintergrund-Tab wird nicht gemessen
- Autos als Deko oder ferngelenkt: `Car.gelenkt = true` setzen, sonst drehen sie sich selbst quer. `set_process(false)` vor dem Einfügen wirkt nicht
- Wachen nutzen ein eigenes Wegenetz (`City.hunt`), in dem gesetzte Wände teuer, aber passierbar sind
- **Ohne Godot bauen:** Godot 4.8 ist im Arbeitsbereich nicht zu bekommen. `python3 web/packen.py` tauscht Skripte und Shader in `docs/index.pck` aus und legt neue Musik (`.ogg`) roh dazu. Der Rest bleibt aus dem alten Paket. Neue Klänge aus Code (`Sfx.CODE`). Mit Godot geht weiter `web/bauen.sh`
- **Testen ohne Godot:** `node tests/web.js <Test> 640x360`. Bei Schreibfehlern zuerst `lesen`. Testnamen brauchen genau fünf Zeichen
- Die Webversion meldet Laufzeitfehler in Skripten kaum, nur Schreibfehler
- Glanz 1.0 in `Kit.col` heißt: leuchtet selbst (Lampen, Laser)
- Tests laufen in Spielzeit, ohne Grafikkarte also langsam: kleine Fenstergröße wählen, `bruch` braucht `ZEIT=540`

- Nach Änderungen am Baukasten immer `node tests/web.js bauen 320x180 1 400`: baut 400 Level und prüft, ob alles erreichbar ist (zuletzt 0 Fehler)
- `node tests/web.js spiel 320x180 12 13 14`: ein Testdieb spielt Level allein durch und zeigt Sterne und Zeit, `s=3` gibt ihm Ausbauten. Zwei Läufe gleichzeitig: `NR=1` und `NR=2` davor

## Noch nicht geprüft
- Echtes Handy, iPhone/Safari, Tempo dort. Späte Level haben bis 460 Zeichenaufrufe und 450.000 Dreiecke
- Musik und Klänge wurden nie angehört
- Schwierigkeit und Geldtempo mit echten Menschen. Der Testdieb (laut, nicht schlau) schafft fast alles bis Level 35, danach etwa drei von vier, ab Level 80 mit Ausbauten etwa vier von zehn, meist mit 1 bis 3 Sternen. In der Keksfabrik (Level 40) bleibt er hängen, weil er die Fließbänder nicht kennt; der andere Testspieler (`echte`) schafft sie

## Nächste Schritte
1. Ercans Urteil: Schwierigkeit, Tempo der Neuerungen, was nervt?
2. Danach `haerte`, Budget und Sterngrenzen einstellen
3. Ideen: Online-Highscores (Supabase-Projekt „games“ gibt es schon), Tageslevel für alle gleich, Endgegner auf der Flucht, mehr Meisterstücke (Kaufhaus, Kreuzfahrtschiff)

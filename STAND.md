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
Ein Bruch in der „Bank am Kai“: Hintertür knacken, Mauer sprengen oder vorne rein. Wachen und Kamera mit Sichtkegeln, Sack von hinten überziehen, Kamera im Büro ausschalten, Tresor öffnen. Beute stapelt sich auf dem Rücken (höchstens 6 Teile, macht langsamer), ins Auto werfen, abhauen. Bei Alarm kommt Polizei in Wellen. Abrechnung mit drei Sternen.

Werkzeuge: Dynamit (sprengt jede Mauer), Wand (passt sich in Lücken ein, Verfolger müssen sie einrennen), Quakente (lockt Wachen an).

## Regeln für den Stil
- Keine Würfelwelt, keine Pixelmuster, keine Noppen auf Bauteilen, kein Rohstoffabbau, keine Werkbank
- Runde Kanten, Plastikglanz, unscharfer Bildrand wie bei einem Modell, Schneidematte als Tisch
- Figuren: Bohnenkörper, große Nase, Fäustlinge. Schusswaffen gibt es nicht, der Ton bleibt komisch
- Ganze Bauteile setzen statt Block für Block, wenig Text

## Technische Stolpersteine
- Farben in `kit.gd` nicht nach linear umrechnen, der Renderer zeigt sie so, wie sie sind
- Mit und ohne Schatten braucht die Sonne verschiedene Stärken (`g_day`, gesetzt in `Game._level`)
- Wachen nutzen ein eigenes Wegenetz (`City.hunt`), in dem gesetzte Wände teuer, aber passierbar sind
- Tests laufen in Spielzeit, ohne Grafikkarte also langsam: kleine Fenstergröße wählen

## Noch nicht geprüft
- Echtes Handy, iPhone/Safari
- Musik und Klänge wurden nie angehört
- Lauter Bruch: Der ehrliche Testspieler wurde zweimal erwischt, danach wurden die Verfolger langsamer gemacht. Seitdem nicht wiederholt

## Nächste Schritte
1. Zweites Ziel mit eigenen Tricks, zum Beispiel ein Museum
2. Die Bruchbude selbst: Versteck, das man mit der Beute ausbaut
3. Neue Bauteile: Rampe, Sprungschanze, Tunnel
4. Verfolgungsfahrt zum Mitlenken

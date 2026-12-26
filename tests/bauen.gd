extends Node
## Baut viele Level und prüft, ob alles zu Fuß erreichbar und das Ziel zu schaffen ist: `bauen 320x180 1 300`, andere Linien mit `l=1` und `l=2`
func _ready() -> void:
	var z := []; for a in OS.get_cmdline_user_args(): if a.is_valid_int(): z.append(int(a))
	for a in OS.get_cmdline_user_args(): if a.begins_with("l="): Kasse.waehle(int(a.substr(2)))
	var von: int = z[0] if z.size() > 0 else 1; var bis: int = z[1] if z.size() > 1 else 60; var bad := 0; var ms := 0; var anz := 0; var arten := {}
	for n in range(von, bis + 1):
		var p := Levels.plan(n); arten[p.ziel.art] = arten.get(p.ziel.art, 0) + 1; var st: Array = p.sterne
		for i in 4: if st[i] >= st[i + 1]: bad += 1; print("FEHLER Level ", n, " Sterne ", st)
		if Kasse.linie > 0:
			var t := ""; for m: String in p.trupps: t += m.left(3) + " "
			if n <= 40 or n % 20 == 0: print(n, " ", p.art, " ", p.name, " | ", p.ziel.text, " | gleich ", p.gleich, " | ", t, "| ", p.neu, " ", p.drehs, " Sterne ", st, " Länge " + str(p.laenge) if p.has("laenge") else " Zeit " + str(p.par))
			if p.art in ["jagd", "boss"]: continue
			var c2 := OrtLevel.neu(p); add_child(c2); var f2 := c2.pruefe(); var su2 := 0; for e: Array in c2.beute: su2 += e[3]
			if su2 != p.wert: f2.append("Summe %d statt %d" % [su2, p.wert])
			for id: String in c2.tore: c2.fill(c2.tore[id].a, c2.tore[id].b, 1, 1)
			for d in c2.dinge: if c2.tore.has(d.id): var aus: Vector3 = d.stand2 if c2.verboten(d.stand) else d.stand; var w := c2.path(Vector3(1.9, 0, 19.6), aus); if w.is_empty() or w[-1].distance_to(aus) > .9: f2.append("Tür %s von draußen nicht erreichbar" % d.id)
			for e in f2: bad += 1; print("   FEHLER ", n, " ", e)
			c2.free(); if n % 5 == 0: await get_tree().process_frame
			continue
		if p.art != "bruch": print(n, " ", p.art, " ", p.name, " ", p.ziel.text, " ", st, " ", p.drehs); continue
		var t0 := Time.get_ticks_msec(); var c := OrtLevel.neu(p); add_child(c); var t := Time.get_ticks_msec() - t0; ms += t; anz += 1; var f := c.pruefe(); var su := 0; for e: Array in c.beute: su += e[3]
		su += p.tiere * 4000; if su != p.total: f.append("Summe %d statt %d" % [su, p.total])
		if p.ziel.art == "beute" and p.ziel.wert > su * .8: f.append("Ziel zu hoch")
		var zahl := []; for m: String in p.zahl: if p.zahl[m]: zahl.append("%s%d" % [m, p.zahl[m]])
		if n <= 30 or n % 20 == 0 or f.size(): print(n, " ", p.name, " ", p.raeume, " ", p.ziel.text, " | ", ",".join(zahl), " | ", p.drehs, " Sterne ", st, " Teile ", c.panels.size(), " ", t, " ms")
		for e in f: bad += 1; print("   FEHLER ", e)
		c.free(); if n % 5 == 0: await get_tree().process_frame
	print("Ziele ", arten, "  im Schnitt ", ms / maxi(1, anz), " ms"); print("Fehler: ", bad); print("ENDE")

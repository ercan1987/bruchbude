extends Node
## Baut viele Level und prüft, ob alles zu Fuß erreichbar und das Ziel zu schaffen ist: `bauen 320x180 1 300`
func _ready() -> void:
	var z := []; for a in OS.get_cmdline_user_args(): if a.is_valid_int(): z.append(int(a))
	var von: int = z[0] if z.size() > 0 else 1; var bis: int = z[1] if z.size() > 1 else 60; var bad := 0; var ms := 0; var anz := 0; var arten := {}
	for n in range(von, bis + 1):
		var p := Levels.plan(n); arten[p.ziel.art] = arten.get(p.ziel.art, 0) + 1; var st: Array = p.sterne
		for i in 4: if st[i] >= st[i + 1]: bad += 1; print("FEHLER Level ", n, " Sterne ", st)
		if p.art != "bruch": print(n, " ", p.art, " ", p.name, " ", p.ziel.text, " ", st, " ", p.drehs); continue
		var t0 := Time.get_ticks_msec(); var c := OrtLevel.neu(p); add_child(c); var t := Time.get_ticks_msec() - t0; ms += t; anz += 1; var f := c.pruefe(); var su := 0; for e: Array in c.beute: su += e[3]
		su += p.tiere * 4000; if su != p.total: f.append("Summe %d statt %d" % [su, p.total])
		if p.ziel.art == "beute" and p.ziel.wert > su * .8: f.append("Ziel zu hoch")
		var zahl := []; for m: String in p.zahl: if p.zahl[m]: zahl.append("%s%d" % [m, p.zahl[m]])
		if n <= 30 or n % 20 == 0 or f.size(): print(n, " ", p.name, " ", p.raeume, " ", p.ziel.text, " | ", ",".join(zahl), " | ", p.drehs, " Sterne ", st, " Teile ", c.panels.size(), " ", t, " ms")
		for e in f: bad += 1; print("   FEHLER ", e)
		c.free(); if n % 5 == 0: await get_tree().process_frame
	print("Ziele ", arten, "  im Schnitt ", ms / maxi(1, anz), " ms"); print("Fehler: ", bad); print("ENDE")

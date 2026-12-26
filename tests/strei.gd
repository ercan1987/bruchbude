extends "res://tests/hilfe.gd"
## Ein einfacher Polizist fährt die Jagden der Linie 2: `strei 320x180 1 2 3`, `s=2` gibt Ausbauten, `bild` macht Bilder
func _ready() -> void:
	groesse(); await wait(.1); Kasse.waehle(2); var l := []; var stufe := 0; var bild := false; var ab := 0.0
	for a in OS.get_cmdline_user_args():
		if a.is_valid_int(): l.append(int(a))
		elif a.begins_with("s="): stufe = int(a.substr(2))
		elif a == "bild": bild = true
		elif a.begins_with("ab="): ab = float(a.substr(3))
	if stufe: for n: String in Kasse.ausbau(): if n != "marke": Kasse.teile[n] = stufe
	for n: int in l:
		var q := Game.neu(n); if not q is Streife: print(n, " ist keine Fahrt"); q.free(); continue
		var f: Streife = q; add_child(f); await wait(.2); get_viewport().disable_3d = not bild; Engine.time_scale = 1.0 if bild else 4.0; var unf := 0; var hp := f.saecke; var fotos := [4.0, 9.0, 13.0, 18.0].map(func(q: float) -> float: return q + ab)
		while is_instance_valid(f) and f.state == "los" and f.clock < 200:
			var z := f.x; var bd := 1e9; for c in f.aktive(): if c.lead < bd: bd = c.lead; z = c.x
			if bd > 16: z = 0
			# Hindernisse in den nächsten Metern umfahren
			var weich := func(p: float) -> bool: return f.dinge.any(func(o: Dictionary) -> bool: return o.art in ["klotz", "auto", "rolle", "kiste", "sperre", "pfuetze"] and o.s > f.s - 1 and o.s < f.s + 13 + (9 if o.v < 0 else 0) and absf(o.x - p) < o.w + 1.05 and not (o.art == "sperre" and f.y > .5))
			if weich.call(z): var b := 99.0; var z0 := z; for i in 11: var p := -5.0 + i; if not weich.call(p) and absf(p - f.x) < b: b = absf(p - f.x); z = p
			for o in f.dinge: if o.art == "schanze" and o.s > f.s and o.s < f.s + 24: z = o.x
			f.finger = 0; f.px = f.cam.unproject_position(Vector3(z, 0, -f.s)).x
			if bd < 14 and f.netze and randf() < .01: f.wirf_seife()
			if bd < 60 and f.raketen and randf() < .006: f.zuende()
			if f.saecke < hp: unf += 1
			hp = f.saecke; await get_tree().process_frame
			if bild and fotos.size() and is_instance_valid(f) and f.clock > fotos[0]: await snap("s%d_%d" % [n, 4 - fotos.size()]); fotos.pop_front()
		if not is_instance_valid(f): continue
		var heil := f.geschafft(); var pl: Dictionary = f.d.plan; var info := "gestoppt %d weg %d von %d  Unfälle %d Auto %d/%d Trick %d  bei %d von %d m  %d s %s" % [f.gestoppt, f.entwischt, pl.koepfe, unf, f.saecke, f.voll, f.trick, f.s, f.laenge, f.clock, f._grund]; await wait(2.2); var k: Karte = finde("Karte"); if k == null: await wait(1.0); k = finde("Karte")
		print("%3d %-26s %-9s %d Sterne %6d von %s  %s  %s" % [n, str(pl.name).left(26), "geschafft" if heil else "verloren", k.bilanz.sterne if k else -1, k.bilanz.summe if k else 0, pl.sterne, pl.ziel.text, info]); if k: k.queue_free()
		await get_tree().process_frame
	print("ENDE")

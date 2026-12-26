extends "res://tests/hilfe.gd"
## Ein einfacher Wachmann spielt die Linien 1 (Wachdienst) und 2 (Razzien) allein durch: `wache 320x180 l=1 1 2 3`, `s=2` gibt Ausbauten, `bild` macht Bilder
var d: Dienst
var _denk := 0.0
func opfer() -> Gauner:
	var o: Gauner; var bd := 1e9
	for x in d.gauner:
		if not x.dieb() or x.state == "seil" or (x.art == "langfinger" and x.beute.is_empty()) or (x.art == "kollege" and x.beute.is_empty() and randf() < .5) or (x.art == "topf" and x.verdeckt() and randf() < .9): continue
		var w := d.city.path(d.me.position, x.position); var l := 0.0; var a := d.me.position; for q in w: l += a.distance_to(q); a = q
		if w.is_empty() or a.distance_to(x.position) > 1.2: l += 40
		if x.beute.size(): l -= 9
		if l < bd: bd = l; o = x
	return o
func schritt(dt: float) -> void:
	_denk -= dt; var x := opfer(); if x == null: return
	var v := x.position - d.me.position; v.y = 0; var l := v.length()
	if l < 2.7 and d.hecht_cd <= 0 and d.city.sees(d.me.position, x.position): d.hechte((v + Vector3(sin(x.look), 0, cos(x.look)) * x.speed * .22).normalized()); return
	if d.tools.get("pfeife", 0) > 0 and l < 6 and l > 2 and x.starr <= 0 and x.speed > 3.4 and randf() < dt * .8: d.arm("pfeife")
	if d.tools.get("donut", 0) > 0 and d.sprint <= 0 and x.beute.size() and l > 6: d.arm("donut")
	if _denk <= 0: _denk = .25; d._walk_to(x.position + Vector3(sin(x.look), 0, cos(x.look)) * minf(2, l * .25) * minf(1, x.speed)); if d.way.size() and d.way[-1].distance_to(x.position) > 3: for j in d.jobs(): if j.zu: d.take(j); _denk = .8
func _ready() -> void:
	groesse(); await wait(.1); var l := []; var stufe := 0; var bild := false; var ab := 0.0
	for a in OS.get_cmdline_user_args():
		if a.is_valid_int(): l.append(int(a))
		elif a.begins_with("l="): Kasse.waehle(int(a.substr(2)))
		elif a.begins_with("s="): stufe = int(a.substr(2))
		elif a == "bild": bild = true
		elif a.begins_with("ab="): ab = float(a.substr(3))
	if stufe: for n: String in Kasse.ausbau(): if n not in ["pokal", "marke"]: Kasse.teile[n] = stufe
	for n: int in l:
		seed(n); var q := Game.neu(n); if not q is Dienst: print(n, " ist keine Schicht zu Fuß"); q.free(); continue
		d = q; g = d; add_child(d); await wait(.2); blind(not bild); if not bild: Engine.time_scale = 4.0
		var fotos := [2.5, 9.0, 18.0, 30.0].map(func(q: float) -> float: return q + ab); var u := Time.get_ticks_msec()
		while d.state == "spiel" and d.clock < 260:
			schritt(minf(get_process_delta_time(), .05)); await get_tree().process_frame
			if bild and fotos.size() and d.clock > fotos[0]: await snap("w%d_%d" % [n, 4 - fotos.size()]); fotos.pop_front()
		var z := d.bilanz(); var su := 0; for e: Array in z: su += int(e[1])
		var heil := d.state == "flucht"; print("%3d %-34s %-9s %d Sterne %6d von %s  %s  gefangen %d weg %d Trick %d  Schätze %d/%d  %d s (Soll %d) %s %s" % [n, str(d.plan.name).left(34), "geschafft" if heil else "verloren" if d.state == "ende" else "hängt", Levels.sterne(d.plan, su, heil), su, d.plan.sterne, d.plan.ziel.text, d.gefangen, d.entwischt, d.trick, d.wert_da(), d.plan.wert, d.clock, d.plan.par, d.flags.get("grund", ""), "" if d.state != "spiel" else str(d.gauner.map(func(x: Gauner) -> String: return "%s/%s %s hat %d weg %d" % [x.art, x.state, x.position, x.beute.size(), x.way.size()]))])
		d.queue_free(); d = null; g = null; await get_tree().process_frame
	print("ENDE")

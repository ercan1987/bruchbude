extends "res://tests/hilfe.gd"
## Die Flucht. `jagen 640x360 [Strecke] [erstes Level]`: Bilder jeder Strecke, danach fährt ein einfacher Testfahrer einmal durch
var f: Fahrt
func bot() -> void:
	# Nächstem Hindernis ausweichen, sonst Münzen und Schanzen ansteuern
	var ziel := 0.0; var bd := 26.0
	for o in f.dinge:
		var r: float = o.s - f.s; if r < 0 or r > 26: continue
		if o.art == "schanze" and r < bd: bd = r; ziel = o.x
	if bd == 26.0:
		var best := -1e9
		for i in 9:
			var q := -5.0 + i * 1.25; var w := -absf(q - f.x) * .15
			for o in f.dinge:
				var r: float = o.s - f.s; if r < 0 or r > 24: continue
				if o.art in ["klotz", "auto", "rolle", "sperre"] and absf(q - o.x) < o.w + 1.3: w -= 30 / (r + 3)
				if o.art in ["muenze", "sack", "turbo"] and absf(q - o.x) < 1.2: w += .6
			if w > best: best = w; ziel = q
	f.finger = 1; f.px = f.cam.unproject_position(Vector3(ziel, 0, -f.s)).x
	if f.cops.any(func(c: Dictionary) -> bool: return c.st != "raus" and c.s - f.s < -3 and c.s - f.s > -7): f.wirf_seife()
func _ready() -> void:
	groesse(); await wait(.1); var z := []; for a in OS.get_cmdline_user_args(): if a.is_valid_int(): z.append(int(a))
	var nur: int = z[0] if z.size() else -1; var n0: int = z[1] if z.size() > 1 else 5
	for i in 6:
		if nur >= 0 and i != nur: continue
		f = Fahrt.new(); var p := Levels.plan(n0 + i * 10); f.d = {"plan": p, "ort": i, "drehs": p.drehs, "beute": p.total, "trick": 0, "alarm": true, "wellen": 0, "seife": 3, "zeit": 0.0, "ziel": true, "pinguine": 0}
		var t0 := Time.get_ticks_msec(); add_child(f); print("Strecke ", i, " aufgebaut in ", Time.get_ticks_msec() - t0, " ms"); await wait(1.6); await snap("j%d_a" % i); var n := 0; var ende := f.clock + 70; var min_s := 9
		while is_instance_valid(f) and not f._weg and f.clock < ende:
			bot(); await get_tree().process_frame
			if is_instance_valid(f): min_s = mini(min_s, f.saecke); if f.clock > 5 + n * 6 and n < 6: n += 1; await snap("j%d_%d" % [i, n])
			if is_instance_valid(f) and f.state == "sprung" and n < 90: n = 90; await wait(.5); await snap("j%d_sprung" % i); await wait(.9); await snap("j%d_heim" % i)
		var b: Karte = finde("Karte"); if b == null: await wait(.5); b = finde("Karte")
		ok(b != null, "Strecke %d zu Ende" % i); if b: print("   Level ", b.bilanz.n, " heil ", b.bilanz.heil, " Sterne ", b.bilanz.sterne, " Punkte ", b.bilanz.summe, " von ", b.bilanz.plan.sterne, " wenigste Säcke ", min_s); b.queue_free(); await get_tree().process_frame
	print("Aufrufe ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)); print("Fehler: ", bad); print("ENDE")

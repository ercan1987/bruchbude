extends "res://tests/hilfe.gd"
## Alles Neue: Hechten, Seife, Feder, Tarnung, Magnet, Rudi, Sparschwein, Schloss, Drehs, Zoo, ganzer Kreislauf
func _ready() -> void:
	groesse(); await wait(.1); var nur := ""
	for a in OS.get_cmdline_user_args(): if a in ["pfiff", "drehs", "zoo", "kreis"]: nur = a
	if nur in ["", "pfiff"]: await pfiff()
	if nur in ["", "zoo"]: await zoo()
	if nur in ["", "drehs"]: await drehs()
	if nur in ["", "kreis"]: await kreis()
	print("Fehler: ", bad); print("ENDE")
func wache(i: int, p: Vector3, look := 0.0) -> Guard: var x := g.guards[i]; x.dizzy = 0; x.fig.dizzy = false; x.position = p; x.look = look; x.state = "runde"; x.way.clear(); x.wait = 60; x.route = [p] as Array[Vector3]; x.sus = 0; return x
func weit() -> void: for i in g.guards.size(): wache(i, Vector3(42, 0, 28 - i))

func pfiff() -> void:
	for n: String in ["feder", "garten", "magnet", "seife", "rudi"]: Kasse.teile[n] = true
	await los(0); ok(g.tools.has("feder") and g.tools.has("pflanze") and g.tools.has("magnet"), "Ausbau bringt Werkzeug: %s" % str(g.tools)); await bild("n_start")
	# Hechten wirft die Wache um, die nächste gleich mit
	weit(); g.me.position = Vector3(30, 0, 19.2); wache(0, Vector3(32, 0, 19.2), PI); wache(1, Vector3(33.6, 0, 19.2), PI); var t0 := g.trick; g.hechte(Vector3(1, 0, 0)); await wait(.12); await bild("n_hecht"); await wait(.6); ok(g.guards[0].dizzy > 2, "Umgerempelt"); ok(g.guards[1].dizzy > 2, "Strike"); ok(g.trick > t0 + 900, "Trickgeld %d" % g.trick); ok(g.me.position.x > 32, "Weit gehechtet %.1f" % g.me.position.x)
	# Seife
	weit(); await wait(1.3); g._place({"tool": "seife", "stand": Vector3(34, 0, 20)}); var w := wache(0, Vector3(38, 0, 20)); w._go(Vector3(30, 0, 20)); w.state = "hin"; ok(await warte(func() -> bool: return w.dizzy > 0, 6), "Auf Seife ausgerutscht"); await bild("n_seife")
	# Feder: über die Mauer in die Bank
	weit(); g.me.position = Vector3(18, 0, 19.6); g.springe(Vector3(18, 0, 14), 4.6); ok(g.unsichtbar(), "Im Flug unsichtbar"); await wait(.35); await bild("n_feder"); await wait(1.2); ok(g.flug < 0 and g.me.position.z < 15, "In der Bank gelandet %s" % g.me.position)
	# Tarnung
	g.arm("pflanze"); ok(g.tarn > 11, "Tarnung an"); wache(0, g.me.position + Vector3(0, 0, -2.5), 0.0); await wait(1.6); ok(g.unsichtbar() and not g.alarm, "Als Pflanze unsichtbar"); await bild("n_pflanze"); weit(); g.tarn = .1; await wait(.3); ok(not is_instance_valid(g._topf) or g._topf.is_queued_for_deletion(), "Topf wieder weg")
	# Magnet holt Beute durch die Wand
	g.me.position = Vector3(22.8, 0, 9); g.arm("magnet"); await wait(.5); ok(g.bag.size() >= 4, "Magnet: %d Teile" % g.bag.size()); await bild("n_magnet")
	# Schloss mit Gefühl
	await los(0); weit(); g.me.position = Vector3(21.2, 0, 5); await tu_start("tuer"); var uhr0 := g.clock; var e := g.clock + 6
	while g.clock < e and not g.flags.has("tuer"):
		if g.knackt() and absf(angle_difference(g.zeiger(), g.zone)) < .3: g.treff()
		await get_tree().process_frame
	ok(g.flags.has("tuer") and g.clock - uhr0 < 2.0, "Schloss mit Treffern in %.1f s" % (g.clock - uhr0))
	# Rudi schleppt allein
	g.city.oeffne("tresor"); g.me.position = Vector3(22.6, 0, 9); g.clock = 5; ok(await warte(func() -> bool: return g.rudi.hat >= 0 or g.trunk > 0, 12), "Rudi hat Beute"); await bild("n_rudi"); ok(await warte(func() -> bool: return g.trunk > 0, 25), "Rudi bringt sie zum Auto")
	# Sparschwein
	if is_instance_valid(g.schwein): g.me.position = g.schwein.position + Vector3(.5, 0, 0); await wait(.2); await bild("n_schwein"); ok(g.coins.size() > 0, "Schwein geplatzt, %d Münzen" % g.coins.size())
	# Losreißen
	weit(); g.me.position = Vector3(30, 0, 20); g.alarm = true; g.alarm_t = 0; w = wache(0, Vector3(30.6, 0, 20), -PI / 2); w.state = "jagd"; ok(await warte(func() -> bool: return g.caught > .1, 3), "Wache packt zu"); g.hecht_cd = 0; g.hechte(Vector3(-1, 0, 0)); ok(g.caught == 0 and w.dizzy > 0, "Losgerissen")
func tu_start(id: String) -> void: for j in g.jobs(): if j.id == id: g.take(j)

func zoo() -> void:
	await los(5); await bild("z_start"); weit(); ok(await hin(Vector3(22.2, 0, 19), 15), "Zum Tor"); ok(await tu("tor"), "Tor auf"); ok(await hin(Vector3(15.2, 0, 12), 15), "Vor dem Pinguinhaus"); ok(await tu("tuer"), "Tür auf")
	for x in g.pingu.duplicate(): await hin(x.position, 6)
	var mit := g.pingu.filter(func(x: Pinguin) -> bool: return x.state == "mit").size(); ok(mit >= 4, "%d Pinguine laufen mit" % mit); await bild("z_schlange"); await hin(Vector3(15.2, 0, 12.4), 9); await hin(Vector3(22.2, 0, 16), 9); await bild("z_schlange2"); await hin(Vector3(22.2, 0, 19.4), 9); await hin(Vector3(16.4, 0, 20), 9); await wait(3)
	ok(g.pingu.filter(func(x: Pinguin) -> bool: return x.state == "auto").size() >= 4, "Pinguine im Auto, Beute %d" % g.trunk)
	await hin(Vector3(22.2, 0, 16), 9); await hin(Vector3(31, 0, 12.2), 12); ok(await tu("gatter"), "Gatter"); await hin(Vector3(31, 0, 7), 6); ok(g.flags.has("ei"), "Ei geklaut"); ok(g.birds[0].state != "schlaf", "Gisela wach"); await wait(1.2); await bild("z_gisela"); ok(await warte(func() -> bool: return g.birds[0].state == "renn", 9), "Gisela rennt"); await bild("z_renn")
	g.me.position = Vector3(27.2, 0, 14.4); await wait(.3); ok(g.loot.any(func(l: Dictionary) -> bool: return l.kind == "banane" and l.has("mine")), "Goldene Banane"); ok(g.left() >= 0, "Rest %d" % g.left())

func drehs() -> void:
	var i := 0
	for d: String in Kasse.DREHS:
		await los([0, 1, 2, 3, 4, 5][i % 6], d); await wait(1.0); await bild("d_" + d); var e := g.clock + 7; g._walk_to(Vector3(30, 0, 19.6))
		while g.clock < e and g.state == "spiel":
			if g.way.is_empty(): g._walk_to(Vector3(randf_range(3, 40), 0, 19.6))
			await get_tree().process_frame
		ok(g.state == "spiel", "%s in %s: %d Wachen, %d Enten, %d Münzen, Alarm %s" % [d, g.plan.name, g.guards.size(), g.ducks.size(), g.coins.size(), g.alarm]); i += 1

## Karte -> Level 2 -> Flucht -> Karte, danach einmal erwischt
func kreis() -> void:
	Game.nur_bruch = false
	if g: g.queue_free(); g = null
	blind(false); Kasse.level = {1: [3, 9000]}; Kasse.hoch = 2; Kasse.geld = 0; var b := Karte.new(); add_child(b); await wait(1.0); b.oeffne(2); await wait(.8); await snap("n_start"); await tipp((b.hud._btn["los"] as Rect2).get_center()); await wait(.8); g = finde("Game"); ok(g != null and Game.level == 2, "Karte öffnet Level 2"); if not g: return
	g.trunk = int(g.plan.ziel.wert) + 9000; g.me.position = g.city.auto + Vector3(0, 0, -1.7); await wait(.3); g.raise(false, g.me.position); ok(await tu("auto"), "Abhauen"); await wait(2.6); g = null; var f: Fahrt = finde("Fahrt"); ok(f != null, "Flucht beginnt"); if not f: return
	f.s = f.laenge - 30; f.plan = f.plan.slice(f.plan.size() - 2); for o in f.dinge: o.node.queue_free()
	f.dinge.clear(); await wait(6); b = finde("Karte"); ok(b != null and Kasse.geld >= 19000, "Daheim mit %d" % Kasse.geld); ok(Kasse.hoch == 3 and Kasse.sterne(2) >= 1, "Level 2: %d Sterne, weiter mit %d" % [Kasse.sterne(2), Kasse.hoch])
	if b: await wait(3); await snap("n_bilanz"); b.queue_free()
	# Leise raus: keine Flucht, gleich die Abrechnung
	b = Karte.new(); add_child(b); await wait(.5); b.los(3); await wait(.8); g = finde("Game"); g.trunk = int(g.plan.ziel.wert); g.me.position = g.city.auto + Vector3(0, 0, -1.7); await wait(.3); ok(await tu("auto"), "Leise abhauen"); await wait(3.2); g = null; b = finde("Karte"); ok(b != null and Kasse.hoch == 4, "Leise fertig, weiter mit %d" % Kasse.hoch); if b: b.queue_free()
	# Erwischt
	Game.level = 3; Game.plan = Levels.plan(3); await neu(); g.trick = 900; g.finish(false); await wait(1.6); await snap("n_erwischt"); await tipp((g.hud._btn["nochmal"] as Rect2).get_center()); await wait(.8); g = finde("Game"); ok(g != null and g.state == "spiel" and Kasse.versuche.get(3, 0) == 1, "Noch mal, Versuche %s" % Kasse.versuche)

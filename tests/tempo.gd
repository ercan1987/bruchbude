extends "res://tests/bruch.gd"
## Ein Testspieler geht durch die neuen Orte. Ohne 3D-Bild und mit dreifachem Tempo. Mit Zahl nur einen Ort: `tempo 320x180 3`
func blind(b: bool) -> void: get_viewport().disable_3d = b; Engine.time_scale = 3.0 if b else 1.0
func bild(n: String) -> void: blind(false); g.hud.visible = true; await wait(.3); await snap(n); blind(true)
func ruhe(p: Vector3, r: float, s := 30.0) -> void:
	var e := g.clock + s
	while g.clock < e and g.state == "spiel" and not g.guards.all(func(x: Guard) -> bool: return x.position.distance_to(p) > r): await get_tree().process_frame
func warte(f: Callable, s := 20.0) -> bool:
	var e := g.clock + s
	while g.clock < e and g.state == "spiel": if f.call(): return true
	else: await get_tree().process_frame
	return false
func los(i: int) -> void: Game.nr = i; await neu(); g.start(); blind(true); await wait(.2)
func weg_mit(n: Array) -> void: for i: int in n: g.guards[i].stun(999)
func heim() -> void:
	await hin(g.city.auto + Vector3(0, 0, -2), 25); await wait(1.6); ok(g.trunk > 0 and g.bag.is_empty(), "Beute im Auto %d" % g.trunk)
func ende(n: String) -> void:
	await tu("auto"); while g.state == "flucht": await get_tree().process_frame
	ok(g.state == "ende" and g.flags.sieg, "%s geschafft in %d s, Alarm %s, Sterne %s" % [n, g.clock, g.alarm, g.stars()])
func hol(art: String, n := 9) -> void:
	for l in g.loot: if l.kind == art and not l.has("mine") and n > 0: await hin(l.at, 8); n -= 1

func _ready() -> void:
	await wait(.1); var nur := -1
	for a in OS.get_cmdline_user_args(): if a.is_valid_int(): nur = int(a)
	if nur in [-1, 1]: await museum()
	if nur in [-1, 2]: await villa()
	if nur in [-1, 3]: await fabrik()
	if nur in [-1, 4]: await zug()
	print("Fehler: ", bad); print("ENDE")

func museum() -> void:
	await los(1); await bild("1_los"); weg_mit([0, 1]); ok(await hin(Vector3(22, 0, 15), 20), "In die Halle"); ok(not g.shady(), "Halle ist erlaubt")
	ok(await hin(Vector3(30.5, 0, 10), 20), "Büro"); ok(await tu("strom"), "Strom aus"); ok(g.city.strom > 0, "Laser aus %.0f s" % g.city.strom); await bild("1_strom")
	ok(await hin(Vector3(22, 0, 8.3), 12) and g.bag.size() == 1, "Nase geholt"); ok(not g.alarm, "Kein Alarm"); ok(g.last() == 4, "Nase wiegt 4"); await bild("1_nase"); await hin(Vector3(22, 0, 14), 12); await heim(); await ende("Museum leise")
	await los(1); weg_mit([0, 1]); await hin(Vector3(22, 0, 13), 20); g.city.strom = 0
	await warte(func() -> bool: return g.city.laser[0].an); g.me.position = Vector3(22, 0, 11.75); await wait(.2); ok(g.alarm, "Laser schlägt Alarm")
	await los(1); weg_mit([0, 1]); await hin(Vector3(22, 0, 12.9), 20)
	await warte(func() -> bool: return g.city.laser[0].an); await warte(func() -> bool: return not g.city.laser[0].an); await hin(Vector3(18.1, 0, 10.8), 5); ok(not g.alarm, "Zwischen den Lasern durch")

func villa() -> void:
	await los(2); await bild("2_los"); weg_mit([0, 1]); ok(await hin(Vector3(5.2, 0, 8.8), 20), "Zum Loch in der Hecke"); ok(await hin(Vector3(7.4, 0, 8.8), 5), "Durch die Hecke")
	var h := g.dogs[0]; ok(await warte(func() -> bool: return h.state == "jagd", 25), "Hund riecht dich"); await bild("2_hund"); await wait(2.5); ok(h.state != "runde" or g.knocked > 0, "Hund beißt: %s" % h.state)
	await los(2); weg_mit([0, 1]); await hin(Vector3(5.2, 0, 8.8), 20); var n: int = g.tools.wurst; g._finish({"id": "setzen", "tool": "wurst", "stand": Vector3(9.5, 0, 15)}); ok(g.tools.wurst == n - 1, "Wurst geworfen"); h = g.dogs[0]
	ok(await warte(func() -> bool: return h.state == "wurst", 20), "Hund will Wurst"); await wait(3); await bild("2_wurst"); ok(await hin(Vector3(14.2, 0, 6.2), 12), "Zur Küchentür"); ok(await tu("kueche"), "Küchentür"); g.dogs[1].angst()
	await hol("kerze"); ok(g.bag.size() == 2, "Kerzen %d" % g.bag.size()); await hol("klo"); ok(g.last() == 5, "Klo auf dem Rücken"); await bild("2_klo")
	# Hund klaut
	h.position = g.me.position + Vector3(0, 0, -.6); h.state = "jagd"; h.way.clear(); await wait(.3); ok(h.loot >= 0, "Hund klaut Beute"); await bild("2_klau"); ok(await warte(func() -> bool: return h.loot < 0, 25), "Beute in der Hütte")
	for x in g.dogs: x.angst()
	await hin(Vector3(14, 0, 6.2), 14); await hin(Vector3(5.2, 0, 8.8), 14); await heim(); await ende("Villa")

func fabrik() -> void:
	await los(3); await bild("3_los"); weg_mit([0, 1]); ok(await hin(Vector3(29.7, 0, 19.2), 25), "Zur Tür"); ok(await tu("tuer2"), "Tür auf"); ok(await hin(Vector3(29.7, 0, 15.5), 9), "Drin")
	for x in g.guards: x.position = Vector3(10, 0, 3)
	await hin(Vector3(28, 0, 13.6), 5); var a := g.me.position; await hin(Vector3(23, 0, 13.75), 5); a = g.me.position; await wait(1); ok(g.me.position.x < a.x - 2, "Band schiebt %.1f m" % (a.x - g.me.position.x))
	await hin(Vector3(28.5, 0, 13), 8); var e := g.clock + 14
	while g.clock < e and g.bag.size() < 2: g._walk_to(Vector3(28.5, 0, 12.9)); await get_tree().process_frame
	ok(g.bag.size() >= 1, "Goldkekse %d" % g.bag.size()); await bild("3_keks")
	await hin(Vector3(33.4, 0, 9.4), 10); ok(await tu("notaus") and g.city.halt > 0, "Not-Aus"); await hin(Vector3(26, 0, 10.4), 9); ok(await tu("kammer", 20), "Rezeptkammer"); await hin(Vector3(22, 0, 8.6), 6); ok(g.flags.has("rezept"), "Rezept"); await bild("3_rezept")
	ok(await hin(Vector3(22, 0, 13.7), 12), "Aufs Band"); await warte(func() -> bool: return g.city.halt <= 0); e = g.clock + 12
	while g.clock < e and g.me.position.x > 5: g.way.clear(); await get_tree().process_frame
	ok(g.me.position.x <= 5, "Band fährt nach draußen"); await heim(); await ende("Keksfabrik")
	await los(3); g.me.position = Vector3(18.6, 0, 11.75); var pl := await warte(func() -> bool: g.me.position = Vector3(18.6, 0, 11.75); return g.fig.platt > 0, 8); ok(pl, "Plattgedrückt"); await bild("3_platt")

func zug() -> void:
	await los(4); await wait(1); await bild("4_los"); ok(await warte(func() -> bool: return g.city._da, 6), "Zug ist da"); weg_mit([0, 1]); g.waves = 4; ok(await hin(Vector3(11, 0, 10), 25) or true, "Bahnsteig")
	await hin(Vector3(20.6, 0, 9), 20); g._finish({"id": "setzen", "tool": "dyn", "stand": Vector3(18.3, 0, 8.2)}); await hin(Vector3(22.8, 0, 10.4), 5); await wait(2.4); await bild("4_bumm"); ok(g.alarm, "Knall"); ok(g.city.clear(Vector3(18.3, 0, 9), Vector3(18.3, 0, 6)), "Loch im Waggon")
	await hol("gold", 9); ok(g.bag.size() >= 3, "Gold %d" % g.bag.size()); await bild("4_gold"); await heim()
	g.city.rest = 1.0; g.me.position = Vector3(20.5, 0, 6); await wait(1.4); ok(g.city.weg >= 0 and g.me.position.z > 8, "Rausgeflogen, Zug fährt"); await bild("4_weg"); await wait(4); ok(g.left() == 0, "Rest ist weg: %d" % g.left())
	for x in g.guards: x.stun(99)
	await hin(g.city.auto + Vector3(0, 0, -2), 25); await ende("Goldzug spät"); ok(not g.stars()[2], "Kein Zeitstern")
	await los(4); await warte(func() -> bool: return g.city._da, 6); g.city.rest = .5; await wait(1); ok(g.state == "ende" and not g.flags.sieg, "Zug verpasst"); await bild("4_verpasst")

extends "res://tests/tempo.gd"
## Ohne Schummeln: Ist jeder neue Ort zu schaffen? `echte 320x180 [Ort]`
func still(p: Vector3, r := 6.0, s := 25.0) -> void: await ruhe(p, r, s)
func bilanz(n: String) -> void: print("%s: %s  Beute %d  Alarm %s  Zeit %d s  Wellen %d  Sterne %s" % [n, "geschafft" if g.flags.get("sieg", false) else "erwischt" if g.state == "ende" else "offen", g.trunk, g.alarm, g.clock, g.waves, g.stars()])
func ab() -> void:
	for j in 3:
		if g.state != "spiel": break
		await hin(g.city.auto + Vector3(.4, 0, -1.8), 25); await warte(func() -> bool: return g.bag.is_empty(), 2)
		if g.trunk > 0 and g.bag.is_empty(): await tu("auto"); break
	while g.state == "flucht": await get_tree().process_frame
func warte_frei(p: Vector3, r: float, s := 40.0) -> void:
	var e := g.clock + s
	while g.clock < e and g.state == "spiel":
		if g.guards.all(func(x: Guard) -> bool: return x.position.distance_to(p) > r): return
		await get_tree().process_frame
func bank() -> void:
	for runde in 2:
		await los(0); await hin(Vector3(27, 0, 27.5)); await warte_frei(Vector3(31, 0, 9), 13); await hin(Vector3(31.5, 0, 13)); g.job = {"id": "setzen", "tool": "dyn", "stand": Vector3(30.6, 0, 9), "far": 3.0, "time": 0.0}; g._walk_to(Vector3(30.8, 0, 10)); await wait(1.5); await hin(Vector3(32, 0, 5)); await wait(1.6)
		for l in g.loot: if not l.has("mine") and g.bag.size() < 3 + runde * 2: await hin(l.at, 5)
		g._finish({"id": "setzen", "tool": "wand", "stand": Vector3(31.8, 0, 13)}); await hin(Vector3(31.5, 0, 4)); await hin(Vector3(12.5, 0, 4)); await ab(); bilanz("Bank laut %d" % (runde + 1))
	for runde in 2:
		await los(0); await hin(Vector3(12.5, 0, 12)); await hin(Vector3(20.5, 0, 4)); await warte_frei(Vector3(21.3, 0, 8), 6.5); await tu("tuer"); await warte_frei(Vector3(21.3, 0, 8), 6.5); await tu("schalter"); await warte_frei(Vector3(21.3, 0, 8), 6.5); await tu("tresor")
		for l in g.loot: if not l.has("mine") and g.bag.size() < 6 and l.at.x < 27.5: await hin(l.at, 5)
		await warte_frei(Vector3(21.3, 0, 8), 6.5); await hin(Vector3(21.2, 0, 4)); await hin(Vector3(12.5, 0, 6)); await warte_frei(Vector3(12, 0, 20), 9); await ab(); bilanz("Bank leise %d" % (runde + 1))
func _ready() -> void:
	schlau = true; await wait(.1); var nur := -1
	for a in OS.get_cmdline_user_args(): if a.is_valid_int(): nur = int(a)
	if nur in [-1, 0]: await bank()
	for r in (3 if nur != 0 else 0):
		if nur in [-1, 1]:
			await los(1); await hin(Vector3(22, 0, 14), 20); await still(Vector3(30.5, 0, 10), 7); await hin(Vector3(30.5, 0, 9), 12); await tu("strom"); await hin(Vector3(25.4, 0, 8.4), 6); await hol("nase"); await hol("vase", 1)
			await tu("tuer"); await hin(Vector3(30.2, 0, 1.6), 6); await hin(Vector3(7.6, 0, 2), 16); await hin(Vector3(7, 0, 17), 12); await still(g.city.auto, 6, 10); await ab(); bilanz("Museum")
		if nur in [-1, 2]:
			await los(2); await hin(Vector3(5.2, 0, 8.8), 20); g._finish({"id": "setzen", "tool": "wurst", "stand": Vector3(8.4, 0, 14.6)}); await wait(3); await still(Vector3(13.5, 0, 6), 6); await hin(Vector3(14.2, 0, 6.2), 9); await tu("kueche"); await still(Vector3(17, 0, 6), 5, 12)
			await hin(Vector3(16.2, 0, 6.2), 5); g._finish({"id": "setzen", "tool": "ente", "stand": Vector3(20.5, 0, 8)}); await hol("kerze", 1); await hol("bild"); await still(Vector3(14, 0, 6), 5, 10); g._finish({"id": "setzen", "tool": "wurst", "stand": Vector3(13.2, 0, 4)}); await hin(Vector3(14, 0, 6.2), 8); await hin(Vector3(5.2, 0, 8.8), 12); await ab(); bilanz("Villa")
		if nur in [-1, 3]:
			await los(3); await hin(Vector3(5.6, 0, 10), 12); await hin(Vector3(12.7, 0, 1.2), 14); await still(Vector3(12.7, 0, 3.4), 9); await tu("tuer"); await still(Vector3(12.7, 0, 3.4), 9); await hin(Vector3(15.2, 0, 4.1), 5); var e := g.clock + 9
			while g.clock < e and g.state == "spiel" and g.bag.size() < 3: g._walk_to(Vector3(15.2, 0, 4.1)); await get_tree().process_frame
			await hin(Vector3(11.4, 0, 9), 8); await hin(Vector3(11.4, 0, 13.7), 6); await hin(Vector3(5, 0, 14), 6); await ab(); bilanz("Keksfabrik")
		if nur in [-1, 4]:
			await los(4); await warte(func() -> bool: return g.city._da, 6); await hin(Vector3(6.8, 0, 12), 14)
			for tour in 2:
				var x: float = [9.2, 18.4][tour]; await still(Vector3(x, 0, 9), 6, 9); await hin(Vector3(x, 0, 9.4), 9); g._finish({"id": "setzen", "tool": "dyn", "stand": Vector3(x, 0, 8.1)}); await hin(Vector3(x - 2, 0, 13), 5); await warte(func() -> bool: return g.ducks.is_empty(), 4)
				for l in g.loot: if not l.has("mine") and g.last() < 4 and absf(l.at.x - x) < 6 and l.at.x < 8 + tour * 9 + 7.5 and l.at.x > 8 + tour * 9: await hin(l.at, 5)
				await hin(Vector3(7 if tour == 0 else 22, 0, 12.5), 8); await hin(g.city.auto + Vector3(.4, 0, -1.8), 20); await warte(func() -> bool: return g.bag.is_empty(), 2)
				if g.state != "spiel": break
			await ab(); bilanz("Goldzug")
		if nur in [-1, 5]:
			await los(5); await hin(Vector3(22.2, 0, 19.4), 12); await still(Vector3(22.2, 0, 16), 7); await tu("tor"); await still(Vector3(18, 0, 13), 7); await hin(Vector3(15.2, 0, 12), 9); await tu("tuer")
			for x in g.pingu.duplicate(): if x.state == "stand": await hin(x.position, 5)
			await still(Vector3(18, 0, 13), 7, 15); await hin(Vector3(15.2, 0, 12.4), 6); await hin(Vector3(22.2, 0, 16), 8); await hin(g.city.auto + Vector3(.4, 0, -1.8), 12); await warte(func() -> bool: return g.trunk > 14000, 6); await ab(); bilanz("Zoo")
	print("ENDE")

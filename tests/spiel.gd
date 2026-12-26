extends "res://tests/hilfe.gd"
## Ein einfacher Dieb spielt Level von allein durch, damit man die Schwierigkeit sieht: `spiel 320x180 1 2 3 4`
## Er holt das nächste Stück, meidet Lichtkegel, hechtet sich frei und fährt nach Hause, wenn es brenzlig wird
var _warte := 0.0
var _denk := 0.0
var _ziel := {}
var _pech := {}
var _tuer := 0.0
func sieht(v: Vector3, luft := .7) -> bool:
	for x in g.guards + g.lenses:
		if not x.awake() or (x in g.lenses and g.city.linse_aus > 0) or (x in g.guards and x.state == "jagd"): continue
		var d: Vector3 = v - x.position; d.y = 0; if d.length() < x.reach + luft and (d.length() < 1.2 or absf(angle_difference(x.look, atan2(d.x, d.z))) < x.fov * .5 + .18) and g.city.sees(x.position, v): return true
	return false
func erreichbar(z: Vector3) -> float:
	var w := g.city.path(g.me.position, z); if w.is_empty() or w[-1].distance_to(z) > .95: return -1.0
	var l := 0.0; var a := g.me.position; for q in w: l += a.distance_to(q); a = q
	return l
func waehle() -> void:
	_ziel = {}; var best := 1e9; var jagd := g.guards.any(func(x: Guard) -> bool: return x.awake() and x.state == "jagd"); var heim: bool = g.last() >= g.cap - 1 or (g.bag.size() and (jagd or g.alarm)) or (g.ziel_da() and (g.alarm or g.clock > g.plan.par * 1.5 or (g.plan.zeit > 0 and g.plan.zeit - g.clock < 14))) or (g.plan.zeit > 0 and g.bag.size() and g.plan.zeit - g.clock < 14)
	var mit := g.pingu.any(func(x: Pinguin) -> bool: return x.state == "mit"); heim = heim or (mit and (g.alarm or not g.pingu.any(func(x: Pinguin) -> bool: return x.state == "stand"))); var zu := heim and erreichbar(g.city.auto + Vector3(0, 0, -1.6)) < 0
	if not heim:
		for i in g.loot.size():
			var l: Dictionary = g.loot[i]; if l.has("mine") or _pech.get(i, 0) > 2 or g.last() + int(l.kg) > g.cap: continue
			var e := erreichbar(l.at); if e < 0: continue
			var w := e - float(l.worth) / 2500.0 - (14.0 if l.kind == g.plan.ziel.get("kind", "-") else 0.0); if w < best: best = w; _ziel = {"art": "beute", "nr": i, "p": l.at}
		for x in g.pingu: if x.state == "stand": var e := erreichbar(x.position); if e >= 0 and e < best: best = e - 6; _ziel = {"art": "pinguin", "p": x.position}
	if _ziel.is_empty() and (not heim or zu):
		# Nichts mehr zu Fuß erreichbar: Tür, Tresor, Schacht oder die Wache mit dem Schlüssel
		for d: Dictionary in g.city.dinge:
			if g.flags.has(d.id) or d.id in ["strom"] or (d.has("wenn") and not (d.wenn as Callable).call()) or (d.has("braucht") and not g.flags.has(d.braucht)) or _pech.get(d.id, 0) > 2: continue
			var e := erreichbar(d.stand); var st: Vector3 = d.stand
			if d.has("stand2"): var e2 := erreichbar(d.stand2); if e2 >= 0 and (e < 0 or e2 < e): e = e2; st = d.stand2
			if e >= 0 and e + (8 if d.id == "schacht" else 0) < best: best = e + (8 if d.id == "schacht" else 0); _ziel = {"art": "ding", "id": d.id, "p": st}
		for x in g.guards: if x.schluessel and x.awake() and not g.flags.has("schluessel"): var e := erreichbar(x.position); if e >= 0 and (e < best or _ziel.is_empty()): best = e; _ziel = {"art": "wache", "wer": x, "p": x.position}
	if _ziel.is_empty(): _ziel = {"art": "auto", "p": g.city.auto + Vector3(0, 0, -1.6)}
func schritt(dt: float) -> void:
	var m := g.me.position; _denk -= dt
	if g.knackt():
		if absf(angle_difference(g.zeiger(), g.zone)) < g.plan.zone * .6 and randf() < dt * 9: g.treff()
		if sieht(m, 0) and g.job.id != "auto": g.job = {}
		else: return
	if g.job.size() and g.near(g.job.stand, g.job.far) and g.job.id != "sack" and not (sieht(m, 0) and g.job.id != "auto"): return
	if g.caught > .1 and g.hecht_cd <= 0: g.hechte(); _denk = 0
	for x in g.guards:
		if x.awake() and x.position.distance_to(m) < 2.6 and g.hecht_cd <= 0 and x.art != "brocken" and (x.state == "jagd" or (_ziel.get("art", "") == "wache" and x == _ziel.wer)): g.hechte(x.position - m); return
	if _warte > 0 and not sieht(m, 0): _warte -= dt; return
	if _denk > 0 and g.way.size():
		# Nächste zwei Meter im Licht? Kurz warten
		if not g.alarm:
			var v := m; var rest := 1.9
			for q in g.way: var l := v.distance_to(q); v = v.move_toward(q, rest); rest -= l; if rest <= 0: break
			if sieht(v) and not sieht(m, 0): g.way.clear(); g.job = {}; _warte = .35; _tuer += .35; if _tuer > 9: _tuer = 0; _warte = 0; _denk = 1.2; g._walk_to(_ziel.p)
		return
	_denk = .8; waehle()
	if _ziel.art == "ding":
		for j in g.jobs(): if j.id == _ziel.id and m.distance_to(j.stand) < 4.0: g.take(j); _denk = 3.5; _pech[_ziel.id] = _pech.get(_ziel.id, 0) + .2; return
	if _ziel.art == "auto" and g.ziel_da():
		for j in g.jobs(): if j.id == "auto": g.take(j); _denk = 3; return
	if _ziel.art == "auto" and g.bag.is_empty() and g.near(_ziel.p, .6): _denk = .3; if not g.ziel_da(): _pech.clear()
	g._walk_to(_ziel.p)
func _ready() -> void:
	groesse(); await wait(.1); var l := []; for a in OS.get_cmdline_user_args(): if a.is_valid_int(): l.append(int(a))
	var stufe := 0; for a in OS.get_cmdline_user_args(): if a.begins_with("s="): stufe = int(a.substr(2))
	if stufe: for n: String in ["schuhe", "sack", "seife"]: Kasse.teile[n] = stufe
	for n: int in l:
		seed(n); Game.nur_bruch = true; Game.level = n; Game.plan = Levels.plan(n); _pech = {}; _ziel = {}; await neu(); blind(true)
		if n == l[0]: Engine.time_scale = 4.0
		Engine.time_scale = 4.0; while g.state == "spiel" and g.clock < 200: schritt(minf(get_process_delta_time(), .05)); await get_tree().process_frame
		var heil: bool = g.flags.get("sieg", false); var q := Kasse.abrechnung({"plan": g.plan, "beute": g.trunk, "alarm": g.alarm, "zeit": g.clock}, .9 if g.alarm else 1.0, g.trick, heil)
		print("%3d %-22s %-9s %d Sterne  %6d von %s  Beute %d/%d  Alarm %s  %d s  letztes %s" % [n, str(g.plan.name).left(22), "geschafft" if heil else "erwischt" if g.state == "ende" else "hängt", q.sterne, q.summe, g.plan.sterne, g.trunk, g.total, g.alarm, g.clock, "" if heil else "%s bei %s Weg %d Rucksack %d %s" % [_ziel, g.me.position, g.way.size(), g.bag.size(), g.flags.get("grund", "")]])
	print("ENDE")

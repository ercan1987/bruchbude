class_name Gauner
extends Node3D
## Ein Dieb aus Sicht der Wache: einsteigen, zugreifen, abhauen. Dazu alle Verkleideten und die harmlosen Leute (fremd)
var g: Dienst
var art := "dieb"                 # dieb, seil, schacht, flitzer, topf, brocken, seife, knall, waschbaer, kollege, geist, langfinger, boss, gast, echt
var state := "kommt"              # kommt, seil, knackt, zuendet, sucht, greift, weglauf, flieht, bummelt, anlauf, stuermt, gefangen
var fremd := false                # harmlos: Gast oder echter Kollege
var leib: Node3D
var fig: Figure                   # leer bei Waschbär und Gespenst
var topf: Node3D
var brett: Node3D
var augen: Node3D
var look := 0.0
var way := PackedVector3Array()
var goal := Vector3.ZERO
var tempo := 1.0
var speed := 0.0
var beute: Array[int] = []
var stueck := -1
var gier := 1
var leben := 1
var starr := 0.0
var schutz := 0.0
var schreck := 0.0
var schrecken := 0                # so oft schon verjagt
var angst := 4.2
var tor := ""                     # Tür, an der gearbeitet wird
var hinein := Vector3.ZERO
var work := 0.0
var alt := 0.0
var warten := 0.0
var stoss := Vector3.ZERO
var steig := 0.0
var tropf := 1.0                  # Seifenwerfer: bis zum nächsten Stück
var seifen := 3
var _re := 0.0
var _t := randf() * 9
var _dir := Vector3.ZERO

func _ready() -> void:
	var bunt: Array = ["3a3f4c", "8a3f4a", "35607a", "6b5a3a", "4a6b4a", "5b3a63"]; var l := {"coat": bunt.pick_random(), "mask": "2a2f3f", "hat": "muetze", "hatc": ["2a2f3f", "c23f30", "3f77c4", "2f7d58"].pick_random(), "scarf": ["dc4a3a", "f0aa28", "9fd8bd"].pick_random(), "glove": "2a2f3f", "nose": randf_range(.9, 1.4), "fat": randf_range(.84, 1.1)}
	match art:
		"flitzer": l.merge({"coat": "f0923a", "hat": "helm", "hatc": "63d6c0", "fat": .78}, true)
		"brocken": l.merge({"coat": "4a4f5c", "fat": 1.42, "nose": 1.6, "brow": -.5}, true); leben = 2 + int(g.plan.h > .6)
		"seife": l.merge({"coat": "ff9fb8", "hatc": "8fd8ee", "scarf": "8fd8ee", "glove": "fff6e4"}, true)
		"knall": l.merge({"coat": "c23f30", "hat": "helm", "hatc": "f0aa28", "bart": "2a2a2a"}, true)
		"kollege": l = Dienst.KOLLEGE.duplicate(); l.mask = "2a2f3f"
		"echt": l = Dienst.KOLLEGE.duplicate()
		"gast", "langfinger": l = (Game.LOOKS.pick_random() as Dictionary).duplicate(); l.coat = ["dc4a3a", "9fd8bd", "8cc7e0", "f2a59b", "f0aa28", "b9a2d0", "e9e2d4"].pick_random(); l.fat = randf_range(.85, 1.2)
		"boss": l.merge({"coat": "2a2a35", "hat": "hut", "hatc": "2a2a35", "scarf": "f0aa28", "tie": "dc4a3a", "fat": 1.32, "nose": 1.8, "brow": -.6}, true); leben = 3 + int(float(g.plan.h) * 3.5)
	fremd = art in ["gast", "echt"]; tempo = g.plan.tempo
	if art == "waschbaer": leib = Node3D.new(); leib.add_child(Kit.stueck(Kit.lager("rudi", Rudi.form))); leib.scale = Vector3.ONE * 1.15
	elif art == "geist": leib = Node3D.new(); leib.add_child(Kit.stueck(Kit.lager("geist", _laken)))
	elif art == "flitzer": leib = Node3D.new(); fig = Figure.make(l); fig.position.y = .19; leib.add_child(fig); brett = Kit.stueck(Kit.lager("rollbrett", _brett)); brett.position.y = .17; leib.add_child(brett)
	else: fig = Figure.make(l); leib = fig
	if fig: fig.hops = g.fig.hops
	if art == "brocken": leib.scale = Vector3.ONE * 1.26
	elif art == "boss": leib.scale = Vector3.ONE * 1.5
	add_child(leib); angst = 4.0 + 1.6 * float(g.plan.h)
	if art == "topf": topf = Kit.stueck(Kit.lager("wandertopf", _topf)); add_child(topf)
	if g.dr("dunkel"): augen = Kit.stueck(Kit.lager("augen", func(k: Kit) -> void: for s: float in [-1, 1]: k.ball(Vector3(s * .17, 1.34, .3), Vector3(.13, .16, .08), Kit.col("fff6c8", 1.0), 8)), false); add_child(augen)
	if fremd or art == "langfinger" or art == "kollege": state = "bummelt"; warten = randf() * 2; alt = -randf_range(2, 6)
static func _brett(k: Kit) -> void:
	k.box(Vector3(0, -.02, 0), Vector3(.46, .07, 1.15), Kit.col("63d6c0", .6), .03, 2); for x: float in [-.17, .17]: for z: float in [-.36, .36]: k.cyl(Vector3(x - .04, -.11, z), .07, .08, Kit.col(City.RED, .6), 9, Basis(Vector3.BACK, -PI / 2))
static func _topf(k: Kit) -> void:
	k.lathe(Vector3.ZERO, [[.3, .06], [.48, .66], [.54, .68], [.54, .82], [.42, .82]], Kit.col("c8694a", .3), 16); for i in 9: var w := i * 2.4; var r := .26 + .15 * (i % 3); k.ball(Vector3(cos(w) * r, .95 + (i % 4) * .2, sin(w) * r), Vector3(.24, .3, .2), Kit.col(["4fa566", "3d8f57", "63b877"][i % 3], .2), 9)
	for i in 3: k.ball(Vector3(cos(i * 2.1) * .3, 1.68, sin(i * 2.1) * .3), Vector3.ONE * .11, Kit.col([City.PINK, City.MUST, City.CREAM][i], .4), 8)
static func _laken(k: Kit) -> void:
	var w := Kit.col("f7f4ea", .25); k.lathe(Vector3.ZERO, [[.5, .12], [.46, .3], [.4, .8], [.36, 1.2], [.28, 1.5], [.14, 1.68], [0, 1.72]], w, 18); for i in 7: var a := i * TAU / 7; k.ball(Vector3(cos(a) * .42, .16, sin(a) * .42), Vector3(.16, .16, .16), w, 8)
	for s: float in [-1, 1]: k.ball(Vector3(s * .13, 1.24, .32), Vector3(.075, .12, .05), Kit.col("22262f", .6), 9); k.ball(Vector3(s * .46, .95, .1), Vector3(.12, .11, .12), w, 8)
	k.ball(Vector3(0, 1.02, .37), Vector3(.07, .09, .04), Kit.col("22262f", .6), 8)

func lebt() -> bool: return state != "gefangen"
func dieb() -> bool: return lebt() and not fremd
## Sieht gerade harmlos aus, die Anzeige verrät ihn nicht
func verdeckt() -> bool: return fremd or (art in ["langfinger", "kollege"] and beute.is_empty()) or (art == "topf" and is_instance_valid(topf) and topf.visible) or (is_instance_valid(augen) and augen.visible)
func _nah() -> float: return position.distance_to(g.me.position)
func _sieht(weit: float) -> bool: return _nah() < weit and g.city.sees(position, g.me.position)

# ---------- Laufen ----------
func _go(p: Vector3) -> bool:
	goal = p; _re = .5
	if art == "geist": way = PackedVector3Array([p]); return true
	way = g.city.path(position, p); return way.size() > 0 and way[-1].distance_to(p) < .95
func _geh(sp: float, dt: float) -> void:
	speed = sp; if way.is_empty(): speed = 0; return
	var d := way[0] - position; d.y = 0; var l := d.length()
	if l < .1: way.remove_at(0); return
	var n := position + d / l * minf(l, sp * dt)
	if art != "geist" and g.city.blocked(n) and not g.city.blocked(position): way.clear(); _re = 0; speed = 0; return
	position = n; look = lerp_angle(look, atan2(d.x, d.z), 1 - exp(-11 * dt))
func _stossen(dt: float) -> void:
	if leib.position.y > 0 or steig > 0:
		steig -= 18 * dt; leib.position.y = maxf(0, leib.position.y + steig * dt); if fig: fig.drall = 9.0 if leib.position.y > 0 else 0.0
		if leib.position.y == 0: steig = 0; g.puff(position, 2)
	if stoss.length() < .3: return
	var n := position + stoss * dt
	if g.city.blocked(n + stoss.normalized() * .25): stoss *= -.35
	else: position = n
	stoss = stoss.move_toward(Vector3.ZERO, dt * (3.0 if g.city.glatt(position) else 8.0))
func _lauftempo() -> float:
	var v := 3.5 * tempo; if art == "flitzer": v = minf(5.7, 4.5 * tempo)
	elif art in ["brocken", "boss"]: v = 2.75 * tempo
	elif art == "waschbaer": v = minf(4.5, 3.7 * tempo)
	elif art == "geist": v = 3.0 * tempo
	else: v = minf(4.0, v)
	for i in beute: v *= 1.0 - .035 * int(g.loot[i].kg)
	return v * (1.1 if schreck > 0 else 1.0)

# ---------- Ablauf ----------
func _process(dt: float) -> void:
	dt = minf(dt, .05); _t += dt
	if g.state != "spiel" or not lebt(): speed = 0; _zeig(dt); return
	_stossen(dt); schutz = maxf(0, schutz - dt); alt += dt; speed = 0; var sb := g.city.schub(position) * dt; if sb != Vector3.ZERO and art != "geist" and not g.city.blocked(position + sb + sb.normalized() * .24): position += sb
	if starr > 0:
		starr -= dt; if fig: fig.dizzy = true
		if starr <= 0:
			if fig: fig.dizzy = false
			schreck = 1.2; if not fremd and art != "langfinger": state = "flieht" if beute.size() else "sucht" if drin() else "kommt"; _re = 0
		_zeig(dt); return
	schreck = maxf(0, schreck - dt); _re -= dt; _denk(dt); _zeig(dt)
func drin() -> bool: return g.city.verboten(position)

func _denk(dt: float) -> void:
	var scheu := not fremd and not art in ["langfinger", "topf", "boss"] and not (art == "kollege" and beute.is_empty())
	if scheu and state in ["kommt", "knackt", "sucht", "greift"] and _sieht(angst) and drin(): _erschrick()
	if scheu and state in ["kommt", "knackt"] and not drin() and art != "knall" and schreck <= 0 and _sieht(angst): schrecken += 1; schreck = 2.4; work = 0; Sfx.play("quiek", -5, 1.3); g.andere_tuer(self); state = "kommt"; _re = 0
	match state:
		"kommt":
			if _re <= 0: if not _go(hinein) and way.is_empty(): state = "sucht"
			_geh(_lauftempo() if schreck > 0 else 2.9 * tempo, dt); if position.distance_to(hinein) < .5: _angekommen()
		"seil":
			leib.position.y = maxf(0, leib.position.y - 7.5 * dt); steig = 0
			if leib.position.y <= 0: state = "sucht"; g.puff(position, 4); Sfx.play("plopp", -2, .8); if has_node("Seil"): var s := get_node("Seil") as Node3D; s.reparent(g); var tw := s.create_tween(); tw.tween_interval(.4); tw.tween_property(s, "position:y", 14.0, .7); tw.tween_callback(s.queue_free)
		"knackt": _knacken(dt)
		"zuendet": work += dt; look += sin(_t * 20) * dt; if work > 1.7: state = "sucht"; work = 0; g.sprenge(_dir)
		"sucht": _suchen(dt)
		"greift":
			work += dt; if stueck < 0 or not g.frei(stueck): work = 0; state = "sucht"; stueck = -1; return
			if art == "langfinger" and _sieht(4.0): work = 0; state = "bummelt"; alt = -randf_range(1, 3); return
			if work > (.55 if art != "brocken" else .9): work = 0; g.klaut(self, stueck); stueck = -1; state = "sucht" if beute.size() < gier else "flieht"; _re = 0
		"weglauf":
			if _re <= 0: _versteck()
			_geh(_lauftempo(), dt); if schreck <= 0 and (way.is_empty() or not _sieht(angst)): state = "flieht" if beute.size() else "sucht"; _re = 0
		"flieht": _fliehen(dt)
		"bummelt":
			if way.is_empty(): warten -= dt; if warten <= 0: warten = randf_range(.6, 2.6); _go(g.bummelziel())
			_geh(1.45, dt); if not fremd and alt > 0 and beute.is_empty(): state = "sucht"; _re = 0
		"anlauf":
			work += dt; var d := g.me.position - position; look = lerp_angle(look, atan2(d.x, d.z), 1 - exp(-9 * dt)); if work > .65: work = 0; state = "stuermt"; _dir = Vector3(sin(look), 0, cos(look)); Sfx.play("hepp", 0, .5)
		"stuermt":
			work += dt; speed = 7; var n := position + _dir * 7.4 * dt
			if g.city.blocked(n + _dir * .4): starr = 1.7; work = 0; g.shake = .5; Sfx.play("rums", 2, .7); g.hud.pop(position + Vector3(0, 2.4, 0), "Bumm!"); return
			position = n; if _nah() < 1.15 and g.hecht <= 0 and g.flug < 0 and g.knocked <= 0: g.umgerannt(_dir)
			if work > 1.0: work = 0; state = "flieht" if beute.size() else "sucht"; schutz = 0; tropf = randf_range(3, 5)

func _erschrick() -> void:
	schrecken += 1; schreck = 1.7; work = 0; stueck = -1; state = "weglauf"; _re = 0; if schrecken == 1: Sfx.play("quiek", -5, 1.3)
	if schrecken > 4: state = "flieht"
func _angekommen() -> void:
	way.clear()
	if art == "knall": state = "zuendet"; work = 0; g.lunte(_dir); return
	if tor != "" and not g.flags.has(tor):
		# Waschbären schlüpfen unter der Tür durch
		if art == "waschbaer": position = g.innen(tor); g.puff(position, 2); state = "sucht"; return
		state = "knackt"; work = 0; return
	state = "sucht"; _re = 0
func _knacken(dt: float) -> void:
	if g.flags.has(tor): state = "flieht" if beute.size() else "sucht"; work = 0; _re = 0; return
	work += dt; var c := g.tuermitte(tor); look = lerp_angle(look, atan2(c.x - position.x, c.z - position.z), 1 - exp(-9 * dt)); if int(work * 3) != int((work - dt) * 3): Sfx.play("klick", -9, 1.5)
	if work > g.knackzeit(self): work = 0; g.city.oeffne(tor); state = "flieht" if beute.size() else "sucht"; _re = 0
	elif drin() and beute.size() and _sieht(2.6) and _re <= 0: schreck = 1.2; state = "flieht"
func _suchen(dt: float) -> void:
	if art == "topf":
		# Steht still, solange jemand hinschaut
		var starrt := _sieht(7.0); if starrt: speed = 0; return
	if art == "boss" and _sieht(5.5) and tropf <= 0 and g.knocked <= 0: state = "anlauf"; work = 0; way.clear(); Sfx.play("tuut", -6, 1.4); return
	if art == "boss": tropf -= dt
	if stueck >= 0 and not g.frei(stueck): stueck = -1; _re = 0
	if _re <= 0:
		if stueck < 0: stueck = g.auswahl(self)
		if stueck < 0: state = "flieht"; return
		if not _go(g.loot[stueck].at): if _tuer(): return
	_geh((2.5 if art != "flitzer" else 3.4) * tempo if art not in ["langfinger", "kollege"] else 1.6, dt)
	if stueck >= 0 and position.distance_to(g.loot[stueck].at) < .8: state = "greift"; work = 0; way.clear()
## Kein Weg? Dann die nächste geschlossene Tür aufbrechen
func _tuer() -> bool:
	var best := ""; var bd := 1e9; var bp := Vector3.ZERO
	for d in g.city.dinge:
		if not g.city.tore.has(d.id) or g.flags.has(d.id): continue
		for st: Vector3 in [d.stand, d.stand2]: var w := g.city.path(position, st); if w.size() and w[-1].distance_to(st) < .9: var l := position.distance_to(st); if l < bd: bd = l; best = d.id; bp = st
	if best == "": return false
	tor = best; _go(bp); if position.distance_to(bp) < .8: way.clear(); state = "knackt"; work = 0
	return true
## Weit weg vom Verfolger, aber nicht an ihm vorbei
func _versteck() -> void:
	var best := position; var bd := -1e9; var m := g.me.position
	for e in (g.city as OrtLevel).raeume:
		var v: Vector3 = e.mitte + Vector3(randf_range(-1.5, 1.5), 0, randf_range(-1, 1)); if g.city.blocked(v): continue
		var w := g.city.path(position, v); if w.is_empty() or w[-1].distance_to(v) > .9: continue
		var q := v.distance_to(m) * 1.3 - position.distance_to(v) * .4 - (14.0 if _kreuzt(w) else 0.0); if q > bd: bd = q; best = v
	_go(best); _re = .8
func _kreuzt(w: PackedVector3Array) -> bool:
	var a := position; var m := g.me.position; var l := 0.0
	for q in w:
		var z := Geometry3D.get_closest_point_to_segment(Vector3(m.x, 0, m.z), a, q); if z.distance_to(m) < 1.9 and z.distance_to(position) > .7 or z.distance_to(m) < 1.0: return true
		l += a.distance_to(q); a = q; if l > 11: break
	return false
func _fliehen(dt: float) -> void:
	if position.x < 1.7 or position.x > 42.3: g.entkommen(self); return
	if schreck <= 0 and _sieht(angst): schreck = 1.0
	if _re <= 0:
		var best := Vector3.ZERO; var bd := 1e9
		for v: Vector3 in [Vector3(1.0, 0, 19.6), Vector3(43.0, 0, 19.6)]:
			var w := g.city.path(position, v) if art != "geist" else PackedVector3Array([v]); if w.is_empty() or w[-1].distance_to(v) > 1.2: continue
			var l := 0.0; var a := position; for q in w: l += a.distance_to(q); a = q
			if art not in ["langfinger", "geist"] and _nah() < 8 and _kreuzt(w): l += 30
			if l < bd: bd = l; best = v
		if bd > 1e8:
			if not _tuer(): _versteck()
		elif bd > 30 + position.distance_to(best) and _nah() < 5.5: _versteck()
		else: _go(best)
		_re = .45
	if state != "flieht": return
	var sp := _lauftempo(); if art == "langfinger": sp = 1.75 if not _sieht(3.2) else 2.5 * tempo
	_geh(sp, dt)
	if art == "seife" and schreck > 0 and seifen > 0: tropf -= dt; if tropf <= 0: tropf = 1.1; seifen -= 1; g.seife_hin(position)
	if art == "boss" and _sieht(5.0): tropf -= dt; if tropf <= 0: state = "anlauf"; work = 0; way.clear(); Sfx.play("tuut", -6, 1.4)

# ---------- Erwischt ----------
## Berührung oder Hechtrolle. true = gefasst
func fassbar(hecht: bool) -> bool:
	if not lebt() or schutz > 0 or state == "seil": return false
	if hecht: return true
	if fremd or art in ["brocken", "boss"]: return false
	return beute.size() > 0 or art not in ["langfinger", "kollege"]
func getroffen(v: Vector3) -> bool:
	if fremd or (art == "langfinger" and beute.is_empty()):
		umwerfen(v * 5, 2.4); schutz = 3; g.irrtum(self); return false
	leben -= 1
	if leben > 0:
		g.fallenlassen(self); umwerfen(v * 6, .7); schutz = 1.3; g.hud.pop(position + Vector3(0, 1.8, 0), "Noch %d Mal!" % leben if leben > 1 else "Noch einmal!"); Sfx.play("rums", 3, .8); g.shake = maxf(g.shake, .5); state = "sucht"; return false
	return true
func umwerfen(v: Vector3, s: float) -> void: starr = maxf(starr, s); stoss = Vector3(v.x, 0, v.z); steig = 4.0; leib.position.y = maxf(leib.position.y, .01); way.clear(); work = 0; if state in ["anlauf", "stuermt", "greift", "knackt"]: state = "sucht"

# ---------- Aussehen ----------
func _zeig(dt: float) -> void:
	if fig:
		fig.speed = speed; fig.face = look; fig.hurry = state in ["flieht", "weglauf"] and art != "langfinger"; fig.work = 1.0 if state in ["knackt", "greift", "zuendet"] else 0.0; if starr > 0 and leib.position.y <= 0: fig.speed = 0
		if brett: fig.speed = .35 if speed > .1 else 0.0; brett.rotation.y = look; brett.rotation.z = sin(_t * 7) * .1 * minf(1, speed); brett.visible = starr <= 0 or leib.position.y <= 0
	else:
		leib.rotation.y = lerp_angle(leib.rotation.y, look, 1 - exp(-12 * dt)); if steig == 0 and state != "seil": leib.position.y = absf(sin(_t * 11)) * .16 * minf(1, speed / 2) if art == "waschbaer" else .22 + sin(_t * 3) * .1
		if art == "geist": leib.visible = _nah() < 3.6 or starr > 0 or beute.size() > 0 or fmod(_t, 2.2) < 1.35
	if is_instance_valid(topf):
		var verkleidet := beute.is_empty() and state in ["sucht", "greift", "kommt", "knackt"]; if topf.visible and not verkleidet: g.puff(position, 6); Sfx.play("plopp", 0, .8)
		topf.visible = verkleidet; leib.visible = not verkleidet or speed > .1; topf.position.y = .42 + absf(sin(_t * 9)) * .08 if speed > .1 else 0.0; topf.rotation = Vector3(0, look, sin(_t * 26) * .07 if fmod(_t, 2.6) < .35 and speed < .1 else sin(_t * 9) * .08 * minf(1, speed))
	if is_instance_valid(augen): var hell := _sieht(6.8) or starr > 0; leib.visible = hell and (not is_instance_valid(topf) or not topf.visible or speed > .1); augen.visible = not hell and fmod(_t, 3.1) > .16; augen.rotation.y = look; if is_instance_valid(topf) and not hell: topf.visible = false

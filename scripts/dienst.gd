class_name Dienst
extends Game
## Die andere Seite: Als Wache oder Polizist im Haus Diebe fangen. Laufen, Hechten, Türen und Kamera kommen vom Bruch
const WACHE := {"coat": "7b4fa0", "belt": "f0aa28", "hat": "kappe", "hatc": "4a2f6b", "bart": "c98a3c", "nose": 1.35, "fat": 1.18, "glove": "f4e6cb"}
const POLIZEI := {"coat": "3f77c4", "belt": "f4e6cb", "hat": "helm", "hatc": "f4e6cb", "bart": "2a2a2a", "nose": 1.3, "fat": 1.08, "glove": "f4e6cb"}
const KOLLEGE := {"coat": "3f6f5a", "belt": "2a2a35", "hat": "kappe", "hatc": "2a4a3a", "nose": 1.15, "fat": 1.12}
var gauner: Array[Gauner] = []
var schlange: Array = []          # wer noch kommt
var naechster := 1.4
var gefangen := 0
var entwischt := 0
var kopfgeld := 0
var fallen: Array[Dictionary] = []   # Kaugummi und Seife am Boden
var sprint := 0.0
var waldi: Waldi
var razzia := false
var _aus := 0.0
var _ziel_weg := false
var _im_hecht := 0

## Startet das Level der gewählten Linie: zu Fuß oder im Streifenwagen
static func start() -> Node:
	var hilfe := clampi(int(Kasse.versuche.get(Game.level, 0)) - 1, 0, 4); Game.plan.tempo *= 1.0 - .06 * hilfe; Game.plan.h *= 1.0 - .1 * hilfe
	return Streife.new() if Game.plan.art in ["jagd", "boss"] else Dienst.new()
func _init() -> void: hud.free(); hud = DienstHud.new()
func _ready() -> void:
	Kasse.lade(); drehs = plan.drehs; seed(int(plan.saat)); razzia = plan.art == "razzia"; city = OrtLevel.neu(plan); city.g = self; city.extra = false; schlange = (plan.trupps as Array).duplicate()
	tools = _werkzeug(); city.auftakt = Levels.neues(plan)[4] if plan.neu != "" else plan.ziel.text; city.tipps = ["Wer hechtet, bekommt mehr Trickgeld.", "Ein Pfiff stoppt auch die Schnellen.", "Zugesperrte Türen halten sie auf.", "Fang zuerst, wer schon was trägt."]
	_licht(); aufbau(hud, city.himmel, city.sonne, city.amb); hud.g = self; add_child(city)
	fig = Figure.make(POLIZEI if Kasse.linie == 2 else WACHE); me.add_child(fig); me.position = _anfang(); fig.face = .4; fig.rotation.y = .4; add_child(me)
	if dr("mond"): fig.hops = .45
	if dr("dunkel"): _lampe()
	_things_in(); for l in loot: l.heim = l.at
	_passanten(); _cars(); _haustiere(); view = me.position; city.want_open = true; Sfx.song("jagd" if razzia else "schleichen"); _camera(10); hud.say(city.auftakt if drehs.is_empty() else Kasse.DREHS[drehs[0]][2], 5)
	if dr("enten"): for i in 11: var p := city.platz(Rect2(3, 1, 38, 27)); if p.x >= 0: _ente(p, 9999.0, randf_range(1, 9))
	if razzia: Sfx.play("wand", 3); shake = .6; for e: Dictionary in _aussen(): if e.seite == "s": city.oeffne("t%d" % (city as OrtLevel).kanten.find(e), true); _debris({"a": Vector2(e.at.x - .7, e.at.z - .2), "b": Vector2(e.at.x + .7, e.at.z + .2), "h": 2.2, "wall": plan.farbe}, me.position)
	if razzia: for i in schlange.size(): _herein(schlange[i], "drin")
	if razzia: schlange.clear()
	for i in int(plan.get("gaeste", 0)): _dazu("gast", bummelziel(), "bummelt")
	for i in int(plan.kollegen): _dazu("echt", bummelziel(), "bummelt")
	if "topf" in plan.trupps: for i in 2 + int(plan.h * 3): var p := _platz_innen(); if p.x >= 0: var n := Kit.stueck(Kit.lager("wandertopf", Gauner._topf)); n.position = p; n.rotation.y = randf() * TAU; add_child(n)
func _werkzeug() -> Dictionary:
	var o := {}; var n: int = plan.n; var h: float = plan.h
	if n >= 2 or razzia: o["pfeife"] = 2 + int(h * 2.2) + Kasse.stufe("pfeife")
	if n >= 7 or Kasse.hat("kleber"): o["kleber"] = 2 + int(h * 1.6) + Kasse.stufe("kleber")
	if n >= 19 or Kasse.hat("donut"): o["donut"] = 1 + Kasse.stufe("donut")
	return o
func _aussen() -> Array: return (city as OrtLevel).kanten.filter(func(e: Dictionary) -> bool: return e.a == -1)
func _anfang() -> Vector3:
	if razzia: for e: Dictionary in _aussen(): if e.seite == "s": return e.at + Vector3(0, 0, 1.3)
	var l: Array = (city as OrtLevel).raeume; var v: Vector3 = l[l.size() / 2].mitte; var q := city.free_near(city.cell(v)); return city.at(q) if city.blocked(v) and q.x >= 0 else v
func _cars() -> void:
	flee = Car.make(City.CREAM, "polizei"); flee.position = city.auto; add_child(flee); city.solid(city.auto.x - 1.8, 21.1, city.auto.x + 1.8, 22.9, false)
	for i in 2: var c := Car.make(["f0aa28", "9fd8bd"][i]); c.dir = 1.0 if i else -1.0; c.position = Vector3(30 - i * 24, 0, 25.6 if i else 23.9); c.want = 4.2; add_child(c); cars.append(c)
func _haustiere() -> void: if Kasse.hat("waldi"): waldi = Waldi.new(); waldi.g = self; waldi.position = me.position + Vector3(-.9, 0, .3); add_child(waldi)

# ---------- Regeln ----------
func shady() -> bool: return false
func drinnen() -> bool: return city.verboten(me.position)
func lauftempo() -> float: return 4.25 * (1.0 + .05 * Kasse.stufe("sohlen")) * (1.45 if sprint > 0 else 1.0)
func hecht_zeit() -> float: return 1.1 - .09 * Kasse.stufe("sohlen")
func ziel_da() -> bool: return gefangen >= int(plan.ziel.wert) if plan.ziel.art == "fang" else not _ziel_weg
func offen() -> int: return schlange.size() * 1 + gauner.filter(func(x: Gauner) -> bool: return x.dieb()).size()
func fortschritt() -> String: return "%d / %d gefangen" % [gefangen, plan.ziel.wert] if plan.ziel.art == "fang" else ("Noch da!  %d / %d" % [gefangen, plan.koepfe] if not _ziel_weg else "Weg!")
func punkte() -> int: return kopfgeld + trick
func wert_da() -> int:
	var s := 0; for l in loot: if not l.has("weg"): s += int(l.worth)
	return s
func knackzeit(x: Gauner) -> float: return (2.9 - 1.1 * float(plan.h)) * (1.0 + .4 * Kasse.stufe("alarm")) * (.6 if x.art in ["brocken", "boss"] else 1.0)

# ---------- Wer kommt woher ----------
func _platz_innen() -> Vector3:
	for i in 40: var v := bummelziel(); if v.distance_to(me.position) > 4.0 and loot.all(func(l: Dictionary) -> bool: return l.at.distance_to(v) > 1.0) and (city as OrtLevel).kanten.all(func(e: Dictionary) -> bool: return e.at.distance_to(v) > 1.5): return v
	return Vector3(-1, 0, 0)
func bummelziel() -> Vector3:
	for i in 30:
		var e: Rect2 = (city as OrtLevel).raeume.pick_random().rect; var v := Vector3(randf_range(e.position.x + .5, e.end.x - .5), 0, randf_range(e.position.y + .5, e.end.y - .5)); if not city.blocked(v) and not city.blocked(v + Vector3(.4, 0, 0)) and not city.blocked(v - Vector3(.4, 0, 0)): return v
	return me.position
func tuermitte(id: String) -> Vector3: var q: Dictionary = city.tore[id]; return Vector3((q.a.x + q.b.x) / 2, 0, (q.a.y + q.b.y) / 2)
func _ding(id: String) -> Dictionary:
	for d in city.dinge: if d.id == id: return d
	return {}
func innen(id: String) -> Vector3: var d := _ding(id); return d.stand if city.verboten(d.stand) else d.stand2
func draussen(id: String) -> Vector3: var d := _ding(id); return d.stand2 if city.verboten(d.stand) else d.stand
func _dazu(art: String, p: Vector3, st: String) -> Gauner:
	var x := Gauner.new(); x.g = self; x.art = art; x.state = st; x.position = p; x.gier = 2 if art in ["brocken", "boss"] or (plan.h > .5 and randf() < .3) else 1; add_child(x); gauner.append(x); return x
func _herein(art: String, weg := "") -> void:
	if art == "waschbaer" and not weg.ends_with("einer"):
		for i in 3: _herein(art, "einer" if weg != "drin" else "drin_einer")
		return
	if weg.begins_with("drin"):
		var x := _dazu(art, _platz_innen(), "sucht"); if x.position.x < 0: x.position = bummelziel()
		return
	if art == "langfinger": _dazu(art, _vor_tuer(randi()), "bummelt"); return
	if art == "kollege": _dazu(art, _platz_innen() if gauner.is_empty() else _vor_tuer(randi()), "bummelt"); return
	if art == "seil":
		var v := _platz_innen(); if v.x < 0: v = bummelziel()
		var x := _dazu(art, v, "seil"); x.leib.position.y = 11; var s := Kit.stueck(Kit.lager("abseil", func(k: Kit) -> void: k.cyl(Vector3.ZERO, .035, 14, Kit.col("e9d2ae", .2), 6)), false); s.name = "Seil"; x.add_child(s); hud.ring(v); Sfx.play("rutsch", -4, 1.5); return
	var sc := _ding("schacht")
	if (art == "schacht" or art == "waschbaer") and sc.size(): var x := _dazu(art, sc.stand2, "sucht"); puff(x.position, 4); Sfx.play("klack", 0, .6); hud.ring(x.position); return
	var s0 := Vector3(1.9 if randf() < .5 else 42.1, 0, 19.6)
	if art == "knall":
		var w := _wandstelle(s0); if w.size(): var x := _dazu(art, s0, "kommt"); x.hinein = w[0]; x._dir = w[1]; return
	# Zur Tür: am liebsten weit weg von der Wache
	var l := _aussen(); l.shuffle(); l.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.at.distance_to(me.position) > b.at.distance_to(me.position)); if randf() < .35: l.reverse()
	for e: Dictionary in l:
		var id := "t%d" % (city as OrtLevel).kanten.find(e); var zu := city.tore.has(id); var st: Vector3 = draussen(id) if zu else e.at + _hinaus(e) * .9; var w := city.path(s0, st); if w.is_empty() or w[-1].distance_to(st) > .9: continue
		var x := _dazu(art, s0, "kommt"); x.hinein = st; x.tor = id if zu else ""; return
	_dazu(art, _platz_innen(), "sucht")
## Vor der Tür steht schon jemand? Dann die, die am weitesten weg ist
func andere_tuer(x: Gauner) -> void:
	var bd := 0.0
	for e: Dictionary in _aussen():
		var id := "t%d" % (city as OrtLevel).kanten.find(e); var zu := city.tore.has(id); var st: Vector3 = draussen(id) if zu else e.at + _hinaus(e) * .9; var w := city.path(x.position, st); if w.is_empty() or w[-1].distance_to(st) > .9: continue
		var l := st.distance_to(me.position) + randf() * 2; if l > bd: bd = l; x.hinein = st; x.tor = id if zu else ""
func _hinaus(e: Dictionary) -> Vector3: return {"n": Vector3(0, 0, -1), "s": Vector3(0, 0, 1), "w": Vector3(-1, 0, 0), "o": Vector3(1, 0, 0)}[e.seite]
func _vor_tuer(i: int) -> Vector3: var l := _aussen(); var e: Dictionary = l[i % l.size()]; return e.at + _hinaus(e) * 1.0
## Stück Außenwand für den Sprengmeister: [Standplatz draußen, Mitte der Wand]
func _wandstelle(von: Vector3) -> Array:
	var o := city as OrtLevel; var l := city.panels.duplicate(); l.shuffle()
	for e: Dictionary in l:
		var m := Vector3((e.a.x + e.b.x) / 2, 0, (e.a.y + e.b.y) / 2); var v := Vector3.ZERO
		if absf(e.a.x - o.xs[0]) < .1 and e.b.x - e.a.x < .7: v = Vector3(-1, 0, 0)
		elif absf(e.a.x - o.xs[-1]) < .1 and e.b.x - e.a.x < .7: v = Vector3(1, 0, 0)
		elif absf(e.a.y - o.zs[0]) < .1 and e.b.y - e.a.y < .7: v = Vector3(0, 0, -1)
		elif absf(e.a.y - o.zs[-1]) < .1 and e.b.y - e.a.y < .7: v = Vector3(0, 0, 1)
		if v == Vector3.ZERO or m.distance_to(me.position) < 5: continue
		var st := m + v * 1.5; if city.blocked(st) or city.blocked(m - v * 1.0): continue
		var w := city.path(von, st); if w.size() and w[-1].distance_to(st) < .8: return [st, m]
	return []
func _wellen(dt: float) -> void:
	naechster -= dt; var da := gauner.filter(func(x: Gauner) -> bool: return x.dieb()).size()
	if schlange.size() and (naechster <= 0 and da < int(plan.gleich) or da == 0 and naechster < float(plan.pause) - 1.2):
		naechster = plan.pause; _herein(schlange.pop_front()); if schlange.size() < (plan.trupps as Array).size() / 2: Sfx.song("jagd")
	elif schlange.is_empty() and da == 0 and hecht <= 0:
		_aus += dt; if _aus > .7: _ende()

# ---------- Beute ----------
func frei(i: int) -> bool: var l := loot[i]; return not l.has("mine") and not l.has("weg")
func auswahl(x: Gauner) -> int:
	var o := -1; var bd := 1e9
	for i in loot.size():
		if not frei(i) or gauner.any(func(y: Gauner) -> bool: return y != x and y.stueck == i): continue
		var l := loot[i]; var w: float = x.position.distance_to(l.at) + (9.0 if l.at.distance_to(me.position) < 4.5 else 0.0) + randf() * 5
		if l.kind == plan.haupt: w -= 40.0 if x.art == "boss" else 7.0
		if w < bd: bd = w; o = i
	return o
func klaut(x: Gauner, i: int) -> void:
	var l := loot[i]; l.mine = true; x.beute.append(i); var n: Node3D = l.node; n.reparent(x.fig.pack if x.fig else x.leib); var y := (x.beute.size() - 1) * .42; var s := .5 if x.art == "langfinger" else .8
	var tw := create_tween().set_parallel(); tw.tween_property(n, "position", Vector3(0, y, 0) if x.fig else Vector3(0, 1.0 if x.art == "waschbaer" else 1.7, 0), .25); tw.tween_property(n, "scale", Vector3.ONE * s, .25); tw.tween_property(n, "rotation", Vector3(0, PI, 0), .25); Sfx.play("beute", -3, .8)
	if l.kind == plan.ziel.get("kind", "-"): hud.say("Sie haben %s! Hinterher!" % Beute.NAME.get(l.kind, "das Prachtstück"), 2.4); Sfx.play("tuut", -4)
## Gestohlenes fliegt an seinen Platz zurück
func fallenlassen(x: Gauner) -> void:
	for i in x.beute: _heim(i)
	x.beute.clear()
func _heim(i: int) -> void:
	var l := loot[i]; var n: Node3D = l.node; n.reparent(self); var a := n.position; var z: Vector3 = l.heim; var tw := n.create_tween(); n.rotation = Vector3.ZERO
	tw.tween_method(func(k: float) -> void: n.position = a.lerp(z, k) + Vector3(0, sin(k * PI) * 2.4, 0); n.scale = Vector3.ONE * lerpf(.8, float(l.gr), k), 0.0, 1.0, .5); tw.tween_callback(func() -> void: l.erase("mine"); l.at = z; puff(z, 2); Sfx.play("plopp", -4, 1.3))
func entkommen(x: Gauner) -> void:
	entwischt += 1; for i in x.beute: loot[i]["weg"] = true; if loot[i].kind == plan.ziel.get("kind", "-"): _ziel_weg = true
	hud.pop(Vector3(clampf(x.position.x, 4, 40), 1, x.position.z), "Entwischt!"); Sfx.play("noot", 0, .7); shake = maxf(shake, .25); gauner.erase(x); x.queue_free()
	if _ziel_weg: flags["grund"] = "Geklaut!"; finish(false)
	elif plan.ziel.art == "fang" and int(plan.koepfe) - entwischt < int(plan.ziel.wert): flags["grund"] = "Zu viele weg!"; finish(false)

# ---------- Fangen ----------
func fange(x: Gauner, wie: String, extra := 0) -> void:
	if not x.lebt(): return
	fallenlassen(x); x.state = "gefangen"; gefangen += 1; var w := int(int(plan.kopf) * float(Dienstplan.KOPF[x.art])); kopfgeld += w; hud.pop(x.position + Vector3(0, 1.4, 0), wie, w); Sfx.play("rums", 1, 1.2); Sfx.play("kasse", -3, 1 + minf(gefangen, 9) * .05); shake = maxf(shake, .35); zittern(35); puff(x.position, 6); geld(x.position, 4)
	if extra: frech("Hechtsprung!" if extra <= 200 else "Kombo!", extra, x.position + Vector3(0, 2.4, 0))
	if gefangen == int(plan.ziel.wert) and plan.ziel.art == "fang": Sfx.play("sieg", -6); hud.ziel_t = 2.2
	# Im hohen Bogen in den Streifenwagen
	gauner.erase(x); if x.fig: x.fig.dizzy = false; x.fig.drall = 7.0
	x.leib.visible = true; if is_instance_valid(x.topf): x.topf.visible = false
	if is_instance_valid(x.augen): x.augen.visible = false
	var a := x.position; var z := city.auto + Vector3(0, .8, 0); var tw := create_tween(); tw.tween_method(func(k: float) -> void: x.position = a.lerp(z, k) + Vector3(0, sin(k * PI) * 6.5, 0); x.scale = Vector3.ONE * (1 - .55 * k * k), 0.0, 1.0, .85)
	tw.tween_callback(func() -> void: puff(z, 4); Sfx.play("deckel", -2, 1.2); flee.hull.scale = Vector3(1.1, .84, 1.1); create_tween().tween_property(flee.hull, "scale", Vector3.ONE, .4).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT); x.queue_free())
func _faenge() -> void:
	if flug >= 0 or knocked > 0: return
	for x in gauner.duplicate(): if x.position.distance_to(me.position) < .85 and hecht <= 0 and x.fassbar(false): fange(x, "Du Gummibaum!" if x.art == "topf" and x.beute.is_empty() else "Festgeklebt!" if x.has_meta("klebt") else "Geschnappt!")
func hechte(d := Vector3.ZERO) -> void:
	# Ohne Richtung: auf den nächsten Dieb zielen, der vor der Nase ist
	if d.length() < .1 and Input.get_vector("links", "rechts", "hoch", "runter").length() < .1:
		var bd := 4.6; for x in gauner: var v := x.position - me.position; v.y = 0; if not x.verdeckt() and x.lebt() and v.length() < bd and city.sees(me.position, x.position): bd = v.length(); d = v.normalized()
	_im_hecht = 0; super(d)
func _rempeln() -> void:
	for x in gauner.duplicate():
		if x.position.distance_to(me.position) > 1.15 or not x.fassbar(true): continue
		if x.getroffen(hecht_d): _im_hecht += 1; fange(x, "Doppelpack!" if _im_hecht == 2 else "Dreierpack!" if _im_hecht > 2 else "Umgehechtet!", 200 * _im_hecht); lupe(.09, .3)
func _landen() -> void: super(); for x in gauner.duplicate(): if x.position.distance_to(me.position) < 1.3 and x.fassbar(true) and x.getroffen(Vector3.ZERO): fange(x, "Plattgehüpft!", 300)
func irrtum(x: Gauner) -> void: trick = maxi(0, trick - 500); hud.pop(x.position + Vector3(0, 1.6, 0), "Falscher Mann!" if x.art == "echt" else "Der war brav!"); Sfx.play("noot", 1); kette = 0; hud.say("Nur wer Beute auf dem Rücken hat, ist ein Dieb." if plan.art == "besuch" else "Echte Kollegen tragen keine Maske.", 2.6)
func umgerannt(v: Vector3) -> void: knocked = 1.3; vv = v * 6; way.clear(); job = {}; fig.platt = .5; Sfx.play("crash", 0, .9); shake = .8; zittern(80); hud.pop(me.position + Vector3(0, 1.8, 0), "Uff!")

# ---------- Werkzeug und Fallen ----------
func arm(n: String) -> void:
	if state != "spiel" or tools.get(n, 0) <= 0: return
	match n:
		"pfeife": _pfeife()
		"donut": tools.donut -= 1; sprint = 6.0; Sfx.play("turbo", -2, 1.3); puff(me.position, 5); hud.pop(me.position + Vector3(0, 1.6, 0), "Mampf!")
		_: super(n)
func _pfeife() -> void:
	tools.pfeife -= 1; Sfx.play("pfiff", 4); hud.ring(me.position); hud.ring(me.position); shake = maxf(shake, .2); fig.platt = .12; var n := 0; var r := 7.0 + .4 * Kasse.stufe("pfeife")
	for x in gauner:
		if not x.dieb() or x.state == "seil" or x.position.distance_to(me.position) > r or (x.art == "langfinger" and x.beute.is_empty()): continue
		x.starr = maxf(x.starr, (2.3 + .35 * Kasse.stufe("pfeife")) * (.6 if x.art == "boss" else 1.0)); x.way.clear(); x.work = 0; n += 1; if x.state in ["anlauf", "stuermt", "knackt", "greift"]: x.state = "sucht"
	hud.say("Hände hoch!" if n else "Hier ist keiner.", 1.6); if n > 1: frech("%d auf einen Pfiff!" % n, 150 * n, me.position)
func _netz(k: Kit, n: String) -> void:
	if n != "kleber": super(k, n); return
	var c := Kit.col("ff7fb0", .8); k.lathe(Vector3.ZERO, [[0, .02], [.72, .02], [.78, .05], [.6, .1], [0, .12]], c, 16); for i in 6: k.ball(Vector3(cos(i * 1.05) * .66, .05, sin(i * 1.05) * .66), Vector3(.2, .07, .2), c, 8)
	k.ball(Vector3(.1, .14, 0), Vector3(.2, .12, .18), Kit.col("ffa9cc", .9), 9)
func _place(j: Dictionary) -> void:
	if j.tool != "kleber": super(j); return
	if tools.kleber <= 0: return
	tools.kleber -= 1; var nd := Kit.stueck(Kit.lager("wz_kleber", _netz.bind("kleber")), false); nd.position = j.stand; nd.rotation.y = randf() * TAU; add_child(nd); _flieg(nd, j.stand); fallen.append({"art": "kleber", "node": nd, "at": j.stand, "n": 2, "t": 90.0}); Sfx.play("plopp", 0, .7)
func seife_hin(p: Vector3) -> void: var nd := Kit.stueck(Kram.netz("seife")); nd.position = p; nd.rotation.y = randf() * TAU; add_child(nd); fallen.append({"art": "seife", "node": nd, "at": p, "n": 2, "t": 12.0, "neu": .5}); Sfx.play("plopp", -3, 1.5)
func _fallen(dt: float) -> void:
	for f in fallen.duplicate():
		f.t -= dt; f.neu = float(f.get("neu", 0.0)) - dt
		for x in gauner:
			if not x.lebt() or x.starr > 0 or x.art == "geist" or x.state == "seil" or x.speed < .3 or f.neu > 0 or x.position.distance_to(f.at) > .85: continue
			f.n -= 1; f.neu = .4
			if f.art == "kleber":
				x.starr = 4.5 + .4 * Kasse.stufe("kleber"); x.way.clear(); x.set_meta("klebt", true); Sfx.play("rutsch", 0, .5); if not x.fremd: frech("Klebt fest!", 300, x.position)
			else:
				x.umwerfen(Vector3(sin(x.look), 0, cos(x.look)) * 7, 2.6); Sfx.play("rutsch"); if not x.fremd: frech("Selbst ausgerutscht!", 400, x.position)
			break
		if f.art == "seife" and f.neu <= 0 and flug < 0 and hecht <= 0 and knocked <= 0 and vv.length() > 1.2 and near(f.at, .75): f.n -= 1; f.neu = .8; knocked = .95; vv = vv.normalized() * 6.5; way.clear(); job = {}; Sfx.play("rutsch", 1, .9); hud.pop(me.position + Vector3(0, 1.6, 0), "Hoppla!")
		if f.n <= 0 or f.t <= 0: fallen.erase(f); puff(f.at, 3, .7); (f.node as Node3D).queue_free()
func lunte(p: Vector3) -> void: var nd := Kit.stueck(Kit.lager("wz_dyn", _netz.bind("dyn"))); nd.position = p + (p - Vector3(city.mitte.x, 0, city.mitte.z)).normalized() * .5; add_child(nd); var tw := nd.create_tween(); tw.tween_property(nd, "scale", Vector3.ONE * 1.35, 1.7); tw.tween_callback(nd.queue_free); hud.say("Da legt einer Dynamit!", 1.8); hud.ring(p); Sfx.play("klick", 0, 1.8)
func sprenge(p: Vector3) -> void:
	Sfx.play("bumm", 4); shake = 1.1; puff(p, 13, 1.5); zittern(70); lupe(.15, .35); for e in city.blast(p, .9): _debris(e, p)
	if near(p, 2.6) and flug < 0: knocked = 1.2; fig.platt = .5; vv = (me.position - p).normalized() * 6; way.clear(); job = {}

# ---------- Türen ----------
func jobs() -> Array[Dictionary]:
	var o: Array[Dictionary] = []; if state != "spiel" or flug >= 0 or (plan.n < 3 and not razzia): return o
	for d in city.dinge:
		if not city.tore.has(d.id) or not near(d.at, 3.4): continue
		var zu := not flags.has(d.id); var m := tuermitte(d.id); var t2: Dictionary = city.tore[d.id]; if not t2.node.visible: continue
		if not zu and (near(m, .75) or gauner.any(func(x: Gauner) -> bool: return x.position.distance_to(m) < .95)): continue
		var st: Vector3 = d.stand if me.position.distance_to(d.stand) < me.position.distance_to(d.stand2) else d.stand2
		o.append({"id": "r_" + str(d.id), "at": d.at, "stand": st, "far": .9, "time": .12 if zu else .35, "label": "Aufschließen" if zu else "Abschließen", "icon": "dietrich" if zu else "riegel", "tor": d.id, "zu": zu})
	return o
func _finish(j: Dictionary) -> void:
	if not j.has("tor"): super(j); return
	if j.zu: city.oeffne(j.tor)
	else: city.schliesse(j.tor); Sfx.play("klack", 0, .7); puff(tuermitte(j.tor), 2); if gauner.any(func(x: Gauner) -> bool: return x.dieb() and x.drin() and not x.verdeckt()): hud.say("Zu! Jetzt kommen sie nicht raus.", 2)
	for x in gauner: x._re = 0

# ---------- Ablauf ----------
func _play(dt: float) -> void:
	_lauf(dt); if state != "spiel": return
	sprint = maxf(0, sprint - dt); if sprint > 0 and int(t * 9) != int((t - dt) * 9): puff(me.position, 1, .5)
	city.want_open = true; city.tick(dt); _muenzen(dt); _faenge(); _fallen(dt); _wellen(dt)
func _ende() -> void:
	if not ziel_da(): flags["grund"] = "Zu viele weg!"; finish(false); return
	state = "flucht"; flags.fahrt = 0.0; Sfx.song(""); Sfx.play("sieg"); for i in 5: geld(me.position + Vector3(randf_range(-2, 2), .5, randf_range(-2, 2)), 5, 7)
	fig.hops = .6; hud.say("Alle weggesperrt!" if entwischt == 0 else "Feierabend!", 3)
func bilanz() -> Array:
	var z := [["Kopfgeld", kopfgeld]]; if trick > 0: z.append(["Trickgeld", trick])
	z.append(["Schätze gerettet", int(snappedf(wert_da() * .25, 100))]); if loot.all(func(l: Dictionary) -> bool: return not l.has("weg")): z.append(["Nichts geklaut!", int(snappedf(int(plan.total) * .15, 100))])
	var q := int(maxf(0, float(plan.par) - clock)) * 80; if q > 0: z.append(["Tempo-Bonus", q])
	return z
func finish(won: bool) -> void:
	if won or state == "ende": return
	state = "ende"; flags.sieg = false; flags.socke = maxi(300, trick + kopfgeld / 5); Kasse.plus(flags.socke); Kasse.versuch(level); Sfx.song(""); Sfx.play("pech"); hud.end_t = 0
func _traffic(dt: float) -> void:
	var st := state; if st == "flucht": state = "jubel"
	super(dt); state = st
	if st != "flucht" or _weg: return
	flags.fahrt += dt; fig.speed = 2.0; fig.face += dt * 5; if flags.fahrt > 2.0: heim(Kasse._buche(plan, bilanz(), true))

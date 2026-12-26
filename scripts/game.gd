class_name Game
extends Buehne
## Ein Bruch: rein, Beute holen, ab ins Auto. Was wo steht, legt der Ort fest (scripts/orte)
const HERO := {"coat": "e9a21f", "mask": "2a2f3f", "hat": "muetze", "hatc": "1c8c86", "scarf": "1c8c86", "glove": "2a2f3f", "nose": 1.25}
## Name, Trick in einem Satz, Symbol, Kartenfarbe
const LOOKS := [{"coat": "dc4a3a", "hat": "hut", "hatc": "f4e6cb", "skin": "a8694a", "nosec": "9a5038"}, {"coat": "9fd8bd", "hat": "dutt", "hair": "b8503c"}, {"coat": "8cc7e0", "hat": "haar", "hair": "e8c26a", "tie": "dc4a3a", "fat": 1.15}, {"coat": "f2a59b", "hat": "hut", "hatc": "5b3a63", "skin": "d99a72", "nose": 1.5}, {"coat": "5b3a63", "hat": "haar", "hair": "2a2a2a", "skin": "8a563c", "nosec": "7a4630", "scarf": "f0aa28"}]
const ORTE := [["Bank am Kai", "Leise rein, Tresor leer", "tresor", "1c8c86"], ["Museum", "Weich den Lasern aus", "nase", "b0506e"], ["Villa Protz", "Hunde lieben Wurst", "hund", "3b4a86"], ["Keksfabrik", "Alles läuft vom Band", "keks", "b06a2c"], ["Goldzug", "Er hält nur kurz!", "zug", "c23f30"], ["Zoo Schnatter", "Pinguine kommen mit", "pinguin", "2f7d58"]]
static func ort(i: int) -> City:
	match i:
		1: return OrtMuseum.new()
		2: return OrtVilla.new()
		3: return OrtFabrik.new()
		4: return OrtZug.new()
		5: return OrtZoo.new()
	return OrtBank.new()
static var level := 0              # 0 = Ort ohne Level (Tests)
static var plan := {}
static var nur_bruch := false     # Tests: nach dem Bruch nicht weiterfahren
static var direkt := false        # Beim allerersten Laden geht es erst in die Bude
## Level starten: Bruch oder reine Flucht
static func neu(n: int) -> Node:
	level = n; plan = Levels.plan(n); direkt = true
	if Kasse.linie > 0: return Dienst.start()
	# Wer hier schon ein paarmal gescheitert ist, trifft auf müdere Wachen
	var hilfe := clampi(int(Kasse.versuche.get(n, 0)) - 1, 0, 4); plan.tempo *= 1.0 - .06 * hilfe; plan.sicht *= 1.0 - .05 * hilfe; plan.zone += .05 * hilfe; if plan.zeit > 0: plan.zeit += 12 * hilfe
	if plan.art == "flucht": var f := Fahrt.new(); f.d = {"plan": plan, "ort": plan.strecke, "drehs": plan.drehs, "beute": plan.total, "trick": 0, "alarm": true, "wellen": 0, "seife": 2 + Kasse.stufe("seife"), "leise": 0, "zeit": 0.0, "ziel": true}; return f
	return (load("res://scenes/main.tscn") as PackedScene).instantiate()
var cap := 6
var drehs: Array = []
var punkte_t := 0.0               # angezeigte Punkte laufen hinterher
var city: City
var me := Node3D.new()
var fig: Figure
var hud := Hud.new()
var state := "spiel"              # spiel, flucht, ende
var clock := 0.0
var guards: Array[Guard] = []
var walkers: Array[Dictionary] = []
var cars: Array[Car] = []
var police: Array[Car] = []
var flee: Car
var way := PackedVector3Array()
var job := {}
var work := 0.0
var last_seen := Vector3.ZERO
var seen := 0.0
var alarm := false
var alarm_t := 0.0
var waves := 0
var caught := 0.0
var _grab := false
var loot: Array[Dictionary] = []
var bag: Array[int] = []
var trunk := 0
var total := 0
var tools := {}
var armed := ""
var ghost: MeshInstance3D
var spot := Vector3.ZERO
var spot_ok := false
var flags := {}
var lenses: Array[Guard] = []
var dogs: Array[Hund] = []
var pingu: Array[Pinguin] = []
var birds: Array[Strauss] = []
var sauger: Array[Saug] = []
var schwein: Schwein
var rudi: Rudi
var ducks: Array[Dictionary] = []
var coins: Array[Dictionary] = []
var knocked := 0.0
var finger := -1
var hold := 0.0
var aim := Vector2.ZERO
var zoom := 1.0
var _two := {}
var _pinch := 0.0
var view := Vector3(22, 0, 14)
var dist := 74.0
# Bewegung mit Pfiff
var vv := Vector3.ZERO            # Schwung, wichtig auf Eis
var hecht := 0.0                  # Rest der Hechtrolle
var hecht_d := Vector3.ZERO
var hecht_cd := 0.0
var flug := -1.0                  # 0 bis 1 im Sprung
var _fa := Vector3.ZERO
var _fb := Vector3.ZERO
var _fh := 3.0
var _fd := .7
var tarn := 0.0                   # so lange Topfpflanze
var _topf: Node3D
var _still := 0.0
var _stau := 0.0
# Schloss knacken mit Gefühl
var uhr := 0.0
var zone := 1.2
var treffer := 0
var patzer := 0
# Trickgeld
var trick := 0
var kette := 0
var kette_t := 0.0
var _regen := 0.0
var _pl := 0

func _ready() -> void:
	if not direkt: _weg = true; set_process(false); set_process_input(false); _jetzt.call_deferred(_erste); return
	Kasse.lade(); drehs = plan.drehs; if level > 0: seed(int(plan.saat))   # gleiche Nummer, gleicher Anfang
	city = OrtLevel.neu(plan) if plan.ort < 0 else ort(plan.ort); city.g = self; tools = city.werkzeug.duplicate(); cap = 6 + Kasse.stufe("sack") + int(Kasse.hat("sack"))
	if plan.ort < 0 and plan.polizei.size(): city.polizei = plan.polizei
	if level > 0: city.extra = false
	if Kasse.hat("seife"): tools["seife"] = tools.get("seife", 0) + 1 + Kasse.stufe("seife")
	if Kasse.hat("feder"): tools["feder"] = 1 + Kasse.stufe("feder")
	if Kasse.hat("garten"): tools["pflanze"] = 1 + Kasse.stufe("garten")
	if Kasse.hat("magnet"): tools["magnet"] = Kasse.stufe("magnet")
	if dr("knall"): tools["dyn"] = 9
	_licht()
	aufbau(hud, city.himmel, city.sonne, city.amb); hud.g = self; add_child(city)
	fig = Figure.make(HERO); me.add_child(fig); me.position = city.start; fig.face = 2.4; fig.rotation.y = 2.4; add_child(me)
	if dr("zwerg"): me.scale = Vector3.ONE * .62
	if dr("mond"): fig.hops = .45
	if dr("dunkel"): _lampe()
	_things_in(); _people(); _cars(); view = city.mitte; Sfx.song("schleichen"); _camera(10)
	hud.say(city.auftakt if drehs.is_empty() else Kasse.DREHS[drehs[0]][2], 5)
	if dr("eile"): raise(false, me.position); alarm_t = 4.0; hud.say("Alarm von Anfang an. Schnell rein, schnell raus!", 5)
	if dr("enten"): for i in 11: var p := city.platz(Rect2(3, 1, 38, 27)); if p.x >= 0: _ente(p, 9999.0, randf_range(1, 9))

func _lampe() -> void: var l := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(9, 9); l.mesh = pm; l.position.y = .08; var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/schein.gdshader"); sm.set_shader_parameter("col", Color(1, .85, .55, .5)); l.material_override = sm; l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; me.add_child(l)
## Licht passend zum Dreh
func _licht() -> void:
	for q: String in drehs:
		match q:
			"dunkel": city.amb = Color(city.amb.r * .36, city.amb.g * .40, city.amb.b * .66); city.sonne = city.sonne.darkened(.6); city.himmel = Color("0a1119"); city.linse_aus = 1e9
			"eis": city.amb = Color(city.amb.r * .84, city.amb.g * .96, city.amb.b * 1.16); city.sonne = Color("dbeaff"); city.himmel = Color("3f6f86")
			"mond": city.amb = Color(city.amb.r * .74, city.amb.g * .72, city.amb.b * 1.08); city.himmel = Color("141432")

## Beim allerersten Mal geht es sofort mit Level 1 los, danach mit der Karte
func _erste() -> Node:
	Kasse.lade(); if "--fahrt" in OS.get_cmdline_user_args(): return Game.neu(5)
	# Zum Ausprobieren: Adresse mit ?level=40 schaltet alles bis Level 40 frei
	# ?linie=1 öffnet den Wachdienst, ?linie=2 die Polizei
	var w: Variant = JavaScriptBridge.eval("(location.search.match(/linie=([0-2])/)||[0,''])[1]", true) if OS.has_feature("web") else ""
	if str(w) in ["0", "1", "2"]: Kasse.waehle(int(str(w)))
	w = JavaScriptBridge.eval("(location.search.match(/level=([0-9]+)/)||[0,'0'])[1]", true) if OS.has_feature("web") else "0"
	if int(str(w)) > 0: Kasse.hoch = maxi(Kasse.hoch, mini(9999, int(str(w)))); return Karte.new()
	return Game.neu(1) if Kasse.linie == 0 and Kasse.level.is_empty() and Kasse.versuche.is_empty() else Karte.new()
func dr(n: String) -> bool: return n in drehs
## Anderer Ort oder derselbe noch mal
func wechsel(i: int) -> void: Sfx.play("klick"); tausche(func() -> Node: return Game.neu(i))
func heim(d := {}) -> void: Sfx.play("klick"); tausche(func() -> Node: var q := Karte.new(); q.bilanz = d; return q)

# ---------- Ziel und Punkte ----------
func ziel_da() -> bool:
	match str(plan.ziel.art):
		"beute": return trunk >= int(plan.ziel.wert)
		"haupt": return flags.has("haupt")
		"tiere": return tiere() >= int(plan.ziel.wert)
	return trunk > 0
func tiere() -> int: return pingu.filter(func(x: Pinguin) -> bool: return x.state == "auto").size()
func fortschritt() -> String:
	match str(plan.ziel.art):
		"beute": return "%s / %s" % [Malen.euro(trunk).trim_suffix(" €"), Malen.euro(int(plan.ziel.wert))]
		"tiere": return "%d / %d Pinguine" % [tiere(), plan.ziel.wert]
		"haupt": return "Geschafft!" if ziel_da() else str(plan.ziel.text).split(" in ")[0]
	return Malen.euro(trunk)
## Schon sichere Punkte, für den Sternebalken
func punkte() -> int: return trunk + trick

## Die drei Sterne: Beute, alles, Sonderziel
func stars() -> Array: var w: bool = flags.get("sieg", false); return [w, w and trunk >= total, w and stern3()]
func stern3() -> bool: return city.drittes()

# ---------- Aufbau ----------
func _things_in() -> void:
	# Kameras an der Wand
	for e in city.linsen:
		var n := Guard.new(); n.g = self; var ck := Kit.new(); ck.box(Vector3(0, 0, .1), Vector3(.32, .28, .62), Kit.col(City.CREAM, .6), .1, 2); ck.cyl(Vector3(0, 0, .36), .12, .14, Kit.col("35607a", .95), 12, Basis(Vector3.RIGHT, PI / 2)); ck.ball(Vector3(0, .17, -.1), Vector3.ONE * .06, Kit.col(City.RED, .9), 8)
		add_child(n); n.set_process(false); n.fig.queue_free(); n.fig = null; n.position = Vector3(e.at.x, 0, e.at.z); n.reach = e.reach; n.fov = .8; var cn := ck.node(); cn.position = Vector3(0, e.at.y, 0); cn.name = "Kopf"; n.add_child(cn); n.set_meta("e", e); lenses.append(n)
	for e: Array in city.beute: _beute(e[0], Vector3(e[1], 0, e[2]), int(e[3] * float(plan.get("faktor", 1.0))))
	# Jedes Mal liegt noch etwas anderes herum
	var l := [["vase", 3000], ["bild", 4000], ["krone", 5000], ["kette", 6000], ["kerze", 2000], ["helm", 3000]]; l.shuffle()
	if city.extra and not nur_bruch and plan.art == "frei": for i in 2: var p := city.platz(city.haus.grow(-1.2)); if p.x >= 0 and city.schub(p) == Vector3.ZERO: _beute(l[i][0], p, l[i][1])
	ghost = MeshInstance3D.new(); ghost.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; ghost.visible = false; add_child(ghost)
func _beute(kind: String, p: Vector3, wert: int) -> void:
	var gross := dr("riesig"); var n := Beute.stueck(kind); n.position = p; n.rotation.y = randf() * 6 if kind in ["sack", "gold", "stein"] else 0.0; var s := 1.55 if gross else 1.0; n.scale = Vector3.ONE * s; add_child(n)
	loot.append({"kind": kind, "node": n, "worth": wert, "at": n.position, "kg": int(Beute.KG.get(kind, 1)) * (2 if gross and not Beute.KG.has(kind) else 1), "gr": s}); total += wert

func _people() -> void:
	var arten := []; if plan.has("zahl"): for i in plan.zahl.flitzer: arten.append("flitzer")
	if plan.has("zahl"): for i in plan.zahl.brocken: arten.append("brocken")
	arten.reverse()
	for v: Vector3 in city.saug: var h := Saug.new(); h.g = self; h.position = v; add_child(h); sauger.append(h)
	for n in (2 if dr("doppelt") else 1):
		for w: Array in city.runden:
			# Runde mal so, mal andersherum, Beginn irgendwo weit weg vom Start
			var a := Guard.new(); a.g = self; for q: Vector3 in w: a.route.append(q)
			if not test() or n: if randf() < .5 or n: a.route.reverse()
			var i := 0 if test() and n == 0 else randi() % w.size(); for j in w.size(): if a.route[i].distance_to(city.start) < 8: i = (i + 1) % w.size()
			a.position = a.route[i]; a.ri = i; a.tempo = plan.tempo; a.reach *= float(plan.sicht); if guards.size() < arten.size(): a.art = arten[guards.size()]
			if guards.is_empty() and plan.has("zahl") and plan.zahl.schluessel: a.schluessel = true
			a.reach *= .62 if (dr("dunkel") or dr("zwerg")) else 1.0; add_child(a); guards.append(a)
	for w: Array in city.hunde: var h := Hund.new(); h.g = self; h.position = w[0]; h.hut = w[1]; h.route = w[2]; h.nr = dogs.size(); add_child(h); dogs.append(h)
	for w: Vector3 in city.pinguine: var h := Pinguin.new(); h.g = self; h.position = w; h.nr = pingu.size(); add_child(h); pingu.append(h); total += h.worth
	for w: Array in city.strauss: var h := Strauss.new(); h.g = self; h.position = w[0]; h.nest = w[0]; h.revier = w[1]; add_child(h); birds.append(h)
	var sp := city.platz(city.haus.grow(4).intersection(Rect2(2, 1, 40, 27))) if randf() < .6 else city.platz(Rect2(14, 18.6, 24, 1.8))
	if sp.x >= 0 and (level == 0 or level >= 3 and randf() < .6): schwein = Schwein.new(); schwein.g = self; schwein.position = sp; add_child(schwein)
	if Kasse.hat("rudi"): rudi = Rudi.new(); rudi.g = self; rudi.position = city.start + Vector3(-1.2, 0, .2); add_child(rudi)
	_passanten()
	for x in guards: x.fig.hops = fig.hops
func _passanten() -> void:
	var looks := LOOKS
	for i in 5:
		var f := Figure.make(looks[i]); var n := Vector3(4 + i * 8.5, 0, 27.9 if i % 2 else 19.6); f.position = n; f.hops = fig.hops; add_child(f); walkers.append({"fig": f, "way": PackedVector3Array(), "wait": randf() * 3, "z": n.z, "scared": false})

func _cars() -> void:
	flee = Car.make("e8574a", "flucht"); flee.position = city.auto; add_child(flee); city.solid(city.auto.x - 1.8, 21.1, city.auto.x + 1.8, 22.9, false)
	for i in 2: var c := Car.make(["f0aa28", "9fd8bd"][i]); c.dir = 1.0 if i else -1.0; c.position = Vector3(30 - i * 24, 0, 25.6 if i else 23.9); c.want = 4.2; add_child(c); cars.append(c)

# ---------- Eingabe ----------
func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		if state == "ende":
			if e.physical_keycode in [KEY_ENTER, KEY_SPACE] and hud.end_t > .7: hud.druck("nochmal")
			return
		if e.physical_keycode >= KEY_1 and e.physical_keycode <= KEY_9: var i: int = e.physical_keycode - KEY_1; if i < tools.size(): arm(tools.keys()[i]); return
		match e.physical_keycode:
			KEY_ESCAPE: armed = ""; ghost.visible = false
			KEY_M: Sfx.toggle()
			KEY_SHIFT: hechte()
			KEY_SPACE:
				if knackt(): treff()
				else: hechte()
			KEY_E:
				var h := nearest_job()
				if knackt(): treff()
				elif h.size(): take(h)
	elif e is InputEventMouseMotion and armed != "" and finger < 0 and e.device != InputEvent.DEVICE_ID_EMULATION: _aim(e.position)
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT and state == "spiel": var d := ground(e.position) - me.position; d.y = 0; hechte(d.normalized())
	elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: zoom = clampf(zoom * (.92 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.08), .7, 1.7)
	elif e is InputEventScreenTouch:
		# Knöpfe zählen nicht als zweiter Finger: laufen und hechten geht gleichzeitig
		if e.pressed and e.index != finger: var n := hud.hat(e.position); if n != "": hud.druck(n); return
		if e.pressed: _two[e.index] = e.position
		else: _two.erase(e.index)
		if _two.size() == 2: _pinch = 0; finger = -1; way.clear(); return
		if e.pressed: _press(e.index, e.position)
		elif e.index == finger: _release(e.position)
	elif e is InputEventScreenDrag:
		if not _two.has(e.index): return
		_two[e.index] = e.position
		if _two.size() == 2:
			var p := _two.values(); var d: float = (p[0] as Vector2).distance_to(p[1]); if _pinch > 0: zoom = clampf(zoom * _pinch / d, .7, 1.7)
			_pinch = d
		elif e.index == finger: aim = e.position; if armed != "": _aim(aim)

func _press(i: int, p: Vector2) -> void:
	if state != "spiel": return
	if knackt() and hud.on_screen(job.at).distance_to(p) < 95: treff(); return
	finger = i; aim = p; hold = 0
	if armed != "": _aim(p); return
	var h := hud.job_at(p)
	if h.size(): take(h); finger = -1; return
	job = {}; work = 0; _steer()

func _release(p: Vector2) -> void:
	finger = -1
	if armed != "" and state == "spiel":
		_aim(p)
		if spot_ok and armed == "feder": var z := spot; tools.feder -= 1; armed = ""; ghost.visible = false; springe(z, 4.6)
		elif spot_ok: job = {"id": "setzen", "tool": armed, "stand": spot, "far": 4.0, "time": 0.0}; _walk_to(spot); armed = ""; ghost.visible = false
		else: Sfx.play("klick", 0, .6)

func ground(p: Vector2) -> Vector3:
	var o := cam.project_ray_origin(p); var d := cam.project_ray_normal(p); return o - d * o.y / d.y
func _steer() -> void: var g := ground(aim); g.x = clampf(g.x, .5, 43.5); g.z = clampf(g.z, 1.2, 29.2); _walk_to(g)
func _walk_to(p: Vector3) -> void: way = city.path(me.position, p)

func arm(n: String) -> void:
	if state != "spiel" or tools.get(n, 0) <= 0: return
	if n == "pflanze": tarne(); return
	if n == "magnet": magnet(); return
	armed = "" if armed == n else n; ghost.visible = false; Sfx.play("klick")
	if armed == "" or n == "wand": return
	ghost.mesh = Kit.lager("wz_" + n, _netz.bind(n))
func _netz(k: Kit, n: String) -> void:
	match n:
		"dyn": _dyn_mesh(k)
		"wurst": _wurst_mesh(k)
		"ente": _duck_mesh(k)
		"seife": Kram.form(k, "seife")
		"feder": k.lathe(Vector3.ZERO, [[.75, 0], [.85, .02], [.85, .08], [.75, .1], [.75, 0]], Kit.col(City.MUST, 1.0), 20); k.lathe(Vector3.ZERO, [[0, .02], [.3, .02], [.3, .08], [0, .1]], Kit.col(City.MUST, 1.0), 14)

func _aim(p: Vector2) -> void:
	spot = ground(p); spot.y = 0; spot_ok = false; ghost.visible = true; var m := Kit.material().duplicate() as ShaderMaterial
	if armed == "wand":
		var f := city.fit(spot); spot_ok = f.size() > 0 and _empty(f)
		if f.size(): var k := Kit.new(); _wall_mesh(k, f); ghost.mesh = k.mesh(); var c: Vector2 = (f.a + f.b) * .5; ghost.position = Vector3(c.x, 0, c.y); spot = ghost.position
		else: ghost.position = spot
	else:
		if armed == "feder": var d := spot - me.position; d.y = 0; spot = me.position + d.limit_length(9.0); spot.x = clampf(spot.x, .8, 43.2); spot.z = clampf(spot.z, -2, 29)
		# Rutscht an die nächste freie Stelle neben der Mauer
		if city.blocked(spot): var q := city.free_near(city.cell(spot)); if q.x >= 0: spot = city.at(q)
		spot_ok = not city.blocked(spot) and (armed != "feder" or spot.distance_to(me.position) > 1.2); ghost.position = spot
	m.set_shader_parameter("tint", Color(.75, 1.25, .85) if spot_ok else Color(1.6, .45, .4)); m.set_shader_parameter("glow", .35); ghost.material_override = m

func _empty(f: Dictionary) -> bool:
	var r := Rect2(f.a, f.b - f.a).grow(.3); if r.has_point(Vector2(me.position.x, me.position.z)): return false
	for x in guards: if r.has_point(Vector2(x.position.x, x.position.z)): return false
	return true

# ---------- Bewegung mit Pfiff ----------
## Hechtrolle: reißt Wachen um und befreit aus dem Griff
func hechte(d := Vector3.ZERO) -> void:
	if state != "spiel" or hecht > 0 or hecht_cd > 0 or flug >= 0 or knocked > 0: return
	if d.length() < .1:
		var v := Input.get_vector("links", "rechts", "hoch", "runter").rotated(-YAW); d = Vector3(v.x, 0, v.y)
		if d.length() < .1: d = way[0] - me.position if way.size() else Vector3(sin(fig.face), 0, cos(fig.face)); d.y = 0
	d = d.normalized(); hecht_d = d; hecht_cd = hecht_zeit(); fig.face = atan2(d.x, d.z); job = {}; work = 0; armed = ""; ghost.visible = false; Sfx.play("hepp", -2)
	if caught > .04:
		caught = 0; frech("Losgerissen!", 400, me.position)
		for x in guards: if x.awake() and x.position.distance_to(me.position) < 1.7: x.umwerfen((x.position - me.position).normalized() * 6, 3.5)
	if dr("mond"): springe(me.position + d * 6.5, 2.6); return
	hecht = .34
func hecht_zeit() -> float: return 1.25 - .11 * Kasse.stufe("schuhe")
## Durch den Lüftungsschacht: kurz weg, dann auf der anderen Seite
func krieche(z: Vector3) -> void:
	flug = 0; _fa = me.position; _fb = z; _fh = 0; _fd = .9; hecht = 0; way.clear(); job = {}; work = 0; fig.visible = false; puff(_fa, 4); Sfx.play("hepp", 0, .7); Sfx.play("klick", 0, .6)
func schluessel_los(x: Guard) -> void:
	x.schluessel = false; flags["schluessel"] = true; if is_instance_valid(x.bund): x.bund.queue_free()
	frech("Schlüssel geklaut!", 500, x.position); hud.say("Schlüssel! Damit geht der Tresor auf."); Sfx.play("kasse", 2, 1.3)
## Sprung im Bogen, über alles hinweg
func springe(z: Vector3, h: float) -> void:
	var q := city.free_near(city.cell(z)); if q.x < 0: return
	if city.blocked(z): z = city.at(q)
	flug = 0; _fa = me.position; _fb = z; _fh = h; _fd = clampf(_fa.distance_to(z) / 9.5, .42, .95); hecht = 0; way.clear(); job = {}; work = 0; fig.face = atan2(z.x - _fa.x, z.z - _fa.z); Sfx.play("boing", 2); puff(_fa, 5)
	if h > 4: var k := Kit.stueck(Kit.lager("federding", func(q2: Kit) -> void: for i in 5: q2.lathe(Vector3(0, i * .13, 0), [[.3, 0], [.36, .03], [.3, .06]], Kit.col("a9b6c4", .9), 12); q2.cyl(Vector3(0, .64, 0), .46, .1, Kit.col(City.RED, .6), 18))); k.position = _fa; add_child(k); var tw := create_tween(); tw.tween_property(k, "scale:y", 2.2, .08); tw.tween_property(k, "scale:y", 1.0, .5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT); tw.tween_interval(3); tw.tween_property(k, "scale", Vector3.ONE * .01, .3); tw.tween_callback(k.queue_free)
func _landen() -> void:
	if not fig.visible: fig.visible = true; flug = -1; me.position = _fb; fig.position.y = 0; puff(_fb, 4); return
	flug = -1; fig.position.y = 0; me.position = _fb; puff(_fb, 6); shake = maxf(shake, .3); Sfx.play("plopp", 0, .7); fig.platt = .22
	for x in guards: if x.position.distance_to(_fb) < 1.15 and x.fig.platt <= 0: x.fig.platt = 4.0; x.stun(5.5); frech("Plattgehüpft!", 600, x.position)
	for h in dogs: if h.position.distance_to(_fb) < 1.1: h.umwerfen(Vector3.ZERO)

func tarne() -> void:
	if tarn > 0: return
	tools.pflanze -= 1; tarn = 12; Sfx.play("plopp", 0, .8); puff(me.position, 6)
	_topf = Kit.stueck(Kit.lager("topf", func(k: Kit) -> void:
		k.lathe(Vector3.ZERO, [[.36, .05], [.52, .72], [.58, .74], [.58, .9], [.46, .9]], Kit.col("c8694a", .3), 16)
		for i in 9: var w := i * 2.4; var r := .28 + .16 * (i % 3); k.ball(Vector3(cos(w) * r, 1.02 + (i % 4) * .2, sin(w) * r - .12), Vector3(.24, .3, .2), Kit.col(["4fa566", "3d8f57", "63b877"][i % 3], .2), 9)
		for i in 3: k.ball(Vector3(cos(i * 2.1) * .3, 1.75, sin(i * 2.1) * .3 - .1), Vector3.ONE * .12, Kit.col([City.PINK, City.MUST, City.CREAM][i], .4), 8))); fig.body.add_child(_topf); hud.say("Steh still, dann bist du ein Gummibaum.")
func unsichtbar() -> bool: return flug >= 0 or (tarn > 0 and _still > .12)

func magnet() -> void:
	tools.magnet -= 1; Sfx.play("magnet", 2); hud.ring(me.position); hud.ring(me.position); var n := 0
	var l := range(loot.size()); l.sort_custom(func(a: int, c: int) -> bool: return loot[a].at.distance_to(me.position) < loot[c].at.distance_to(me.position))
	for i: int in l:
		var e := loot[i]
		if e.has("mine") or not e.node.visible or e.at.distance_to(me.position) > 8.5 or last() + int(e.kg) > cap: continue
		_nimm(i); n += 1
	hud.say("%d Teile fliegen dir zu!" % n if n else "Hier ist nichts zu holen."); if n: frech("Magnetisch!", 200, me.position)

## Freche Aktion: gibt Trickgeld, in schneller Folge immer mehr
## Trickgeld für Frechheiten. Derselbe Trick bringt jedes Mal weniger, und mehr als ein Drittel der Beute gibt es nie
var _oft := {}
func frech(s: String, eur: int, p: Vector3) -> void:
	kette = kette + 1 if kette_t > 0 else 1; kette_t = 7.0; var m := mini(kette, 5); var o: int = _oft.get(s, 0); _oft[s] = o + 1; var w := int(eur * m * pow(.72, o) / 10.0) * 10; if plan.n > 0: w = clampi(w, 0, maxi(0, int(maxf(6000, plan.total * .33)) - trick))
	trick += w; hud.pop(p + Vector3(0, 1.6, 0), s, w, m if w > 0 else 0); Sfx.play("kasse", -5, 1 + m * .07); geld(p, 2 + m, 4.5); zittern(18)

# ---------- Aufgaben am Ort ----------
func jobs() -> Array[Dictionary]:
	var o: Array[Dictionary] = []; if state != "spiel" or flug >= 0: return o
	var p := me.position
	for d in city.dinge:
		if flags.has(d.id) or not near(d.at, d.r) or (d.has("wenn") and not (d.wenn as Callable).call()): continue
		if d.has("braucht") and not flags.has(d.braucht):
			o.append({"id": d.id + "zu", "at": d.at, "stand": d.stand, "far": d.far, "time": .2, "label": "Schlüssel fehlt", "icon": "dietrich", "ding": {"immer": true, "tat": func() -> void: hud.say("Der Schlüssel hängt am Gürtel einer Wache.")}}); continue
		var st: Vector3 = d.stand; if d.has("stand2") and p.distance_to(d.stand2) < p.distance_to(st): st = d.stand2
		o.append({"id": d.id, "at": d.at, "stand": st, "far": d.far, "time": d.time, "label": d.label, "icon": d.icon, "ding": d})
	if ziel_da() and bag.is_empty() and near(city.auto, 9): o.append({"id": "auto", "at": city.auto + Vector3(0, 2.2, 0), "stand": city.auto + Vector3(0, 0, -1.6), "far": 1.6, "time": .3, "label": "Abhauen!", "icon": "auto"})
	for g in guards:
		if g.awake() and g.state != "jagd" and near(g.position, 3.4) and absf(angle_difference(g.look, atan2(p.x - g.position.x, p.z - g.position.z))) > 1.5: o.append({"id": "sack", "who": g, "at": g.position + Vector3(0, 2.1, 0), "stand": g.position, "far": .8, "time": 0.0, "label": "Sack überziehen", "icon": "sack"})
	return o
func near(p: Vector3, r: float) -> bool: return Vector2(me.position.x - p.x, me.position.z - p.z).length() < r
func nearest_job() -> Dictionary:
	var b := {}; var bd := 4.5
	for j in jobs(): var d := me.position.distance_to(j.stand); if d < bd: bd = d; b = j
	return b
func take(j: Dictionary) -> void: job = j; work = 0; treffer = 0; patzer = 0; Sfx.play("klick"); _walk_to(j.stand)

## Schloss mit Gefühl: im grünen Feld tippen geht viel schneller
func knackt() -> bool: return state == "spiel" and job.size() > 0 and work > 0 and job.time > 1.4
func zeiger() -> float: return fmod(uhr * float(plan.zeiger), TAU)
func treff() -> void:
	if absf(angle_difference(zeiger(), zone)) < float(plan.zone): treffer += 1; work += job.time * .36; zone = fmod(zeiger() + randf_range(2.0, 3.6), TAU); Sfx.play("klack", 0, 1 + treffer * .15); hud.puls = 1.0; zittern(12)
	else: patzer += 1; work = maxf(.05, work - .4); Sfx.play("klick", 0, .55); hud.puls = -1.0

func _finish(j: Dictionary) -> void:
	if treffer >= 2 and patzer == 0 and j.time > 1.4: frech("Fingerspitzengefühl!", 200, me.position)
	if j.has("ding"):
		if not j.ding.get("immer", false): flags[j.id] = true
		(j.ding.tat as Callable).call(); return
	match str(j.id):
		"auto": _drive()
		"sack": (j.who as Guard).stun(14, true); Sfx.play("plopp", 0, .7); puff(j.who.position + Vector3(0, 1.2, 0), 4); frech("Eingesackt!", 300, j.who.position)
		"setzen": _place(j)

func _place(j: Dictionary) -> void:
	var n: String = j.tool; if tools.get(n, 0) <= 0: return
	if n == "wand":
		var f := city.fit(j.stand); if f.is_empty() or not _empty(f): hud.say("Hier passt die Wand nicht hin."); return
		var k := Kit.new(); _wall_mesh(k, f); var nd := k.node(); var c: Vector2 = (f.a + f.b) * .5; nd.position = Vector3(c.x, 3, c.y); add_child(nd); city.bar(f.a, f.b); city.panels.append({"node": nd, "a": f.a, "b": f.b, "sink": 0.0, "wall": City.RED, "h": 2.0, "mine": true, "hp": 6.4})
		var tw := create_tween(); tw.tween_property(nd, "position:y", 0.0, .22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); tw.tween_callback(func() -> void: Sfx.play("wand", 2); puff(nd.position, 6); shake = maxf(shake, .25)); tw.tween_property(nd, "scale", Vector3(1.04, .88, 1.04), .06); tw.tween_property(nd, "scale", Vector3.ONE, .25).set_trans(Tween.TRANS_BACK)
		for g in guards: if g.way.size(): g._go(g.goal)
	elif n == "ente": _ente(j.stand, 8.0, .3); _flieg(ducks[-1].node, j.stand)
	else:
		var nd := Kit.stueck(Kit.lager("wz_" + n, _netz.bind(n))); nd.position = j.stand; nd.rotation.y = randf() * TAU; add_child(nd); _flieg(nd, j.stand)
		match n:
			"dyn": nd.rotation.y = 0; nd.material_override = Kit.material().duplicate(); ducks.append({"art": "dyn", "node": nd, "t": 2.6}); Sfx.play("klick"); hud.say("Weg da!", 1.6)
			"wurst": ducks.append({"art": "wurst", "wurst": true, "node": nd, "t": 14.0}); Sfx.play("plopp", 0, 1.3); hud.ring(j.stand)
			"seife": ducks.append({"art": "seife", "node": nd, "t": 40.0, "n": 4, "at": j.stand, "neu": .5}); Sfx.play("plopp", 0, 1.5)
	tools[n] -= 1
func _ente(p: Vector3, dauer: float, q: float) -> void:
	var nd := Kit.stueck(Kit.lager("wz_ente", _netz.bind("ente"))); nd.position = p; nd.rotation.y = randf() * TAU; add_child(nd); ducks.append({"art": "ente", "node": nd, "t": dauer, "q": q, "plage": dauer > 99})
## Geworfenes fliegt im Bogen an seinen Platz
func _flieg(n: Node3D, z: Vector3) -> void:
	var a := me.position + Vector3(0, .9, 0); if a.distance_to(z) < 1.4: return
	n.set_meta("fliegt", true); n.position = a; var tw := n.create_tween(); tw.tween_method(func(k: float) -> void: n.position = a.lerp(z, k) + Vector3(0, sin(k * PI) * 1.3, 0), 0.0, 1.0, .28); tw.tween_callback(func() -> void: n.position = z; n.remove_meta("fliegt"))

func _wall_mesh(k: Kit, f: Dictionary) -> void:
	var s: Vector2 = f.b - f.a; var l: float = maxf(s.x, s.y); var b := Basis.IDENTITY if f.x else Basis(Vector3.UP, PI / 2)
	k.box(b * Vector3(0, 1.05, 0), Vector3(l - .06, 1.9, .26), Kit.col(City.RED, .6), .09, 2, b); k.box(b * Vector3(0, 1.05, 0), Vector3(l - .5, 1.35, .32), Kit.col("f5877a", .6), .06, 1, b)
	var m := maxi(1, roundi(l)); for i in m: k.box(b * Vector3((i + .5) * l / m - l / 2, 1.05, 0), Vector3(.22, 1.5, .36), Kit.col(City.CREAM, .6), .05, 1, b * Basis(Vector3.BACK, .6))
	for x: float in [-l / 2 + .25, l / 2 - .25]: k.box(b * Vector3(x, .1, 0), Vector3(.3, .2, .6), Kit.col(City.INK, .5), .07, 1, b)
func _dyn_mesh(k: Kit) -> void:
	for a: Vector2 in [Vector2(-.12, 0), Vector2(.12, 0), Vector2(0, .2)]: k.cyl(Vector3(a.x, .12 + a.y, -.35), .12, .7, Kit.col(City.RED, .6), 12, Basis(Vector3.RIGHT, PI / 2))
	k.box(Vector3(0, .2, 0), Vector3(.52, .5, .12), Kit.col(City.INK, .5), .08, 1); k.box(Vector3(0, .5, 0), Vector3(.3, .16, .26), Kit.col(City.MUST, .8), .05); k.lathe(Vector3(0, .55, 0), [[.02, 0], [.02, .22]], Kit.col(City.CREAM), 6); k.ball(Vector3(0, .8, 0), Vector3.ONE * .06, Kit.col("ffdf7a", .9), 8)
func _wurst_mesh(k: Kit) -> void:
	for i in 7: var a := (i - 3) * .3; k.ball(Vector3(sin(a) * .62, .16, cos(a) * .5 - .45), Vector3(.17, .14, .14), Kit.col("c8553d" if i % 3 else "d9694c", .8), 9)
	for s: float in [-1, 1]: k.ball(Vector3(s * .56, .17, -.17), Vector3(.05, .05, .05), Kit.col("f2c9a0", .5), 6)
func _duck_mesh(k: Kit) -> void:
	var y := Kit.col("ffcf3f", .7); k.ball(Vector3(0, .3, 0), Vector3(.25, .23, .34), y, 14); k.ball(Vector3(0, .62, .16), Vector3(.18, .18, .18), y, 14); k.box(Vector3(0, .58, .38), Vector3(.18, .06, .18), Kit.col("f07a28", .6), .03, 2); k.ball(Vector3(0, .42, -.34), Vector3(.1, .1, .14), y, 8, Basis(Vector3.RIGHT, .6))
	for s: float in [-1, 1]: k.ball(Vector3(s * .1, .68, .3), Vector3.ONE * .035, Kit.col(City.INK, .9), 7); k.ball(Vector3(s * .25, .32, -.03), Vector3(.05, .13, .2), Kit.col("f2b92a", .6), 8); k.ball(Vector3(s * .12, .05, .08), Vector3(.09, .05, .14), Kit.col("f07a28", .6), 8)
	k.lathe(Vector3(0, .5, -.1), [[.03, 0], [.03, .2]], Kit.col("a9b6c4", .9), 6); k.box(Vector3(0, .76, -.1), Vector3(.32, .16, .05), Kit.col("a9b6c4", .9), .06, 2)

# ---------- Ablauf ----------
func shady() -> bool: return alarm or bag.size() > 0 or (work > 0 and job.get("id", "") != "auto") or city.verboten(me.position) or (pingu.size() > 0 and pingu.any(func(x: Pinguin) -> bool: return x.state == "mit"))
func raise(_c: bool, _p: Vector3) -> void:
	last_seen = me.position; seen = .6
	if alarm: return
	alarm = true; alarm_t = 0; Sfx.song("jagd"); Sfx.loop("glocke", true, -20); hud.say("Alarm! Die Polizei ist unterwegs."); zittern(60)
	for w in walkers: w.scared = true

func grab(dt: float) -> void: _grab = true; caught += dt * .5; fig.dizzy = false

func boom(p: Vector3) -> void:
	Sfx.play("bumm", 5); shake = 1.2; puff(p, 14, 1.6); zittern(80); lupe(.22, .3)
	for e in city.blast(p, 2.0): _debris(e, p)
	for id: String in city.tore: var q: Dictionary = city.tore[id]; if not flags.has(id) and Vector2(clampf(p.x, q.a.x, q.b.x), clampf(p.z, q.a.y, q.b.y)).distance_to(Vector2(p.x, p.z)) < 1.9: city.oeffne(id, true); _debris({"a": q.a, "b": q.b, "h": 2.2, "wall": City.PLUM}, p)
	for n in lenses: if n.position.distance_to(p) < 3: n.visible = false
	for h in dogs: if h.position.distance_to(p) < 6: h.angst()
	for h in birds: if h.position.distance_to(p) < 9: h.wecke()
	for g in guards: if g.position.distance_to(p) < 3.4: g.umwerfen((g.position - p).normalized() * 6, 8, 8); frech("Abgehoben!", 500, g.position)
	if near(p, 2.6) and flug < 0: knocked = 1.3; way.clear(); job = {}; _drop(); fig.platt = .5
	raise(false, p); last_seen = p
	for g in guards: if g.awake(): g.hear(p); g.state = "jagd"; g._go(p)

func _drop() -> void:
	for i in bag: var l := loot[i]; l.node.reparent(self); l.node.position = Vector3(me.position.x + randf_range(-1, 1), 0, me.position.z + randf_range(-1, 1)); l.node.scale = Vector3.ONE * l.gr; l.at = l.node.position; l.erase("mine"); l.cool = 1.5; l["frei"] = true; l["lose"] = true
	bag.clear()

func shatter(e: Dictionary, from: Vector3) -> void: city.remove(e); _debris(e, from); Sfx.play("wand", 4, .8)
func _debris(e: Dictionary, p: Vector3) -> void:
	var c := Vector3((e.a.x + e.b.x) * .5, 0, (e.a.y + e.b.y) * .5); var s: Vector2 = e.b - e.a
	for i in 9:
		var k := Kit.new(); var z := randf_range(.22, .55); k.box(Vector3.ZERO, Vector3(z, z * randf_range(.6, 1), z * .8), Kit.col(e.wall if i % 3 else City.TEAL, .3), .08, 2); var n := k.node(); n.position = c + Vector3(randf_range(-.5, .5) * s.x, randf_range(.3, e.h), randf_range(-.5, .5) * s.y); add_child(n)
		var d := n.position - p; d.y = 0; bits.append({"node": n, "v": d.normalized() * randf_range(3, 8) + Vector3(0, randf_range(3, 8), 0), "s": Vector3(randf(), randf(), randf()) * 9, "t": 4.5})

## Gewicht auf dem Rücken. Schweres zählt mehrfach
func last() -> int:
	var s := 0
	for i in bag: s += int(loot[i].kg)
	return s
func carried() -> int:
	var s := 0
	for i in bag: s += int(loot[i].worth)
	return s

func _process(dt: float) -> void:
	dt = grund(dt)
	if state == "spiel": _play(dt)
	else: fig.speed = 0
	_walkers(dt); _traffic(dt); _things(dt); _camera(dt); seen = maxf(0, seen - dt)

## Ein Schritt mit Körperbreite, getrennt nach Achsen: rutscht an Wänden entlang
func _schritt(d: Vector3) -> bool:
	var p := me.position; var ok := true
	for ax: Vector3 in [Vector3(d.x, 0, 0), Vector3(0, 0, d.z)]:
		if ax.length() < 1e-5: continue
		var q := p + ax; var r := ax.normalized() * .24; var o := Vector3(r.z, 0, r.x)
		if not city.blocked(q + r + o) and not city.blocked(q + r - o): p = q; continue
		ok = false
		if ax.x != 0: vv.x = 0
		else: vv.z = 0
	me.position = p; return ok

func lauftempo() -> float: return 4.25 * maxf(.62, 1 - last() * .06 * 6 / cap) * (1.0 + .05 * Kasse.stufe("schuhe")) * (.62 if tarn > 0 else 1.0)
## Laufen, hechten, springen, Aufgaben erledigen. Gilt für alle, die man zu Fuß spielt
func _lauf(dt: float) -> void:
	clock += dt; var sp := 0.0; knocked = maxf(0, knocked - dt); fig.dizzy = knocked > 0; hecht_cd = maxf(0, hecht_cd - dt); kette_t = maxf(0, kette_t - dt)
	var v := Input.get_vector("links", "rechts", "hoch", "runter"); var top := lauftempo(); var glatt := city.glatt(me.position)
	if finger >= 0 and armed == "":
		hold += dt
		if hold > .12: hold = .02; _steer()
	var soll := Vector3.ZERO; var vor := me.position; fig.rolle = -1.0
	if flug >= 0:
		flug += dt / _fd; me.position = _fa.lerp(_fb, minf(1, flug)); fig.position.y = sin(minf(1, flug) * PI) * _fh / me.scale.y; fig.rolle = minf(1, flug)
		if flug >= 1: _landen()
	elif hecht > 0:
		hecht -= dt; var tempo := 11.0; for i in 2: _schritt(hecht_d * tempo * dt * .5)
		fig.rolle = clampf(1 - hecht / .34, 0, 1); _rempeln(); vv = hecht_d * (5.0 if glatt else 2.0)
		if hecht <= 0 and way.size(): _walk_to(way[-1])
	elif knocked > 0:
		vv = vv.move_toward(Vector3.ZERO, dt * 6)
		if vv.length() > .2: _schritt(vv * dt)
	elif v.length() > .1:
		way.clear(); job = {}; work = 0; v = v.rotated(-YAW); sp = top * minf(1, v.length()); soll = Vector3(v.x, 0, v.y).normalized() * sp; vv = vv.move_toward(soll, dt * 8) if glatt else soll; _schritt(vv * dt); fig.face = atan2(v.x, v.y)
	elif way.size():
		var d := way[0] - me.position; d.y = 0; var l := d.length()
		if l < (.45 if glatt else .08): way.remove_at(0)
		elif glatt: soll = d / l * top; sp = top; vv = vv.move_toward(soll, dt * 9); _schritt(vv * dt); fig.face = atan2(d.x, d.z)
		else:
			sp = top; var q := me.position + d / l * minf(l, sp * dt); vv = d / l * sp
			if city.blocked(q) and not city.blocked(me.position): _walk_to(way[-1])
			else: me.position = q; fig.face = atan2(d.x, d.z)
	elif glatt: vv = vv.move_toward(Vector3.ZERO, dt * 3); _schritt(vv * dt)
	else: vv = Vector3.ZERO
	# Hängen geblieben? Dann neu planen
	_stau = _stau + dt if way.size() and sp > 0 and me.position.distance_to(vor) < sp * dt * .2 else 0.0
	if _stau > .4: _stau = 0; _walk_to(way[-1])
	_still = _still + dt if me.position.distance_to(vor) < .3 * dt else 0.0
	if tarn > 0: tarn -= dt; if tarn <= 0: _topf.queue_free(); puff(me.position, 5); Sfx.play("plopp")
	# Fließbänder schieben mit
	var sb := city.schub(me.position) * dt if flug < 0 else Vector3.ZERO
	if sb != Vector3.ZERO: var q := me.position + sb; if not city.blocked(q + sb.normalized() * .24): me.position = q
	# Aufgabe erledigen, sobald wir nah genug sind
	if job.size() and knocked <= 0 and hecht <= 0 and flug < 0:
		if job.id == "sack":
			var w: Guard = job.who
			if not is_instance_valid(w) or not w.awake() or w.state == "jagd": job = {}; way.clear()
			else: job.stand = w.position; if way.is_empty() or way[-1].distance_to(w.position) > .5: _walk_to(w.position)
	if job.size() and knocked <= 0 and hecht <= 0 and flug < 0:
		if near(job.stand, job.far):
			way.clear(); sp = 0; if work == 0: uhr = 0; zone = randf_range(1.6, 3.4)
			work += dt; uhr += dt; vv = Vector3.ZERO; if job.has("at"): fig.face = atan2(job.at.x - me.position.x, job.at.z - me.position.z)
			if job.time > 1 and int(work * 3) != int((work - dt) * 3): Sfx.play("klick", -8, 1.4)
			if work >= job.time: var j := job; job = {}; work = 0; _finish(j)
		elif way.is_empty():
			if job.get("tries", 0) > 1: job = {}
			else: job.tries = job.get("tries", 0) + 1; _walk_to(job.stand)
	if state != "spiel": return
	var st := fig.t; fig.speed = sp; fig.work = work; fig.hurry = alarm and bag.is_empty()
	if sp > 0 and int(st / PI) != int((st - dt * 13) / PI): Sfx.play("schritt", -10)
func _play(dt: float) -> void:
	_lauf(dt); if state != "spiel": return
	# Beute einsammeln
	for i in loot.size():
		var l := loot[i]; l.cool = maxf(0, l.get("cool", 0.0) - dt)
		if flug >= 0 or l.has("mine") or l.cool > 0 or not near(l.at, 1.3 if l.kind == "keks" else .95): continue
		if last() + int(l.kg) > cap: hud.full = 1.0; continue
		if not greifbar(l.at): continue
		_nimm(i)
	# Ins Auto werfen
	if bag.size() and near(city.auto, 2.9):
		flags.wurf = float(flags.get("wurf", 0.0)) - dt
		if flags.wurf <= 0:
			flags.wurf = .13; var l := loot[bag.pop_back()]; ins_auto(l.node, int(l.worth), l.kind)
			if bag.is_empty(): hud.say("Leer geräumt! Nichts wie weg." if left() == 0 else "Ziel geschafft! Abhauen oder noch mehr holen?" if ziel_da() else "Noch nicht genug. Weiter geht's!")
	_muenzen(dt)
	city.want_open = city.haus.grow(2.6 if not city.want_open else 5.5).has_point(Vector2(me.position.x, me.position.z)); city.tick(dt)
	if state != "spiel": return
	if city.want_open and not flags.has("deckel"): flags.deckel = true
	if plan.zeit > 0:
		var rest := float(plan.zeit) - clock; if rest < 10 and int(rest) != int(rest + dt): Sfx.play("klack", 0, 1.3)
		if rest <= 0 and not ziel_da(): flags["grund"] = "Zeit um!"; finish(false); return
		if rest <= 0 and not alarm: raise(false, me.position); hud.say("Zeit um! Jetzt aber weg.", 3)
	if city.open > 0 and not flags.has("dk"): flags.dk = true; Sfx.play("deckel", 2)
	elif city.open == 0: flags.erase("dk")
	# Kameras an der Wand
	city.linse_aus = maxf(0, city.linse_aus - dt)
	for n in lenses:
		var e: Dictionary = n.get_meta("e"); n.look = e.look + sin(t * .7) * e.swing; n.get_node("Kopf").rotation.y = n.look
		if city.linse_aus > 0 or not n.visible: n.cone.visible = false; n.sus = 0; continue
		n._cone(); n.cone.visible = city.open > .5
		if n.sees_player() and not alarm and shady():
			n.sus += dt * 1.1
			if n.sus >= 1: raise(false, me.position)
		else: n.sus = maxf(0, n.sus - dt * .5)
	# Alarm: Polizei kommt in Wellen
	if alarm:
		alarm_t += dt; Sfx.loop("glocke", alarm_t < 12, -20)
		if alarm_t > (city.polizei[waves] if waves < 4 else 9999.0): _police()
	Sfx.loop("sirene", police.size() > 0 and fmod(alarm_t, 22) < 11, -22)
	if not _grab: caught = maxf(0, caught - dt * .6)
	_grab = false
	if caught >= 1: finish(false)

## Nicht durch Wände greifen, aber auch knapp neben einem Möbelstück noch zupacken
func greifbar(p: Vector3) -> bool: return city.greifbar(me.position, p)
func _nimm(i: int) -> void:
	var l := loot[i]; l.mine = true; bag.append(i); Sfx.play("beute", 0, 1 + bag.size() * .05); var n: Node3D = l.node; n.reparent(fig.pack); var h := (last() - int(l.kg)) * .42 * (6.0 / cap); var tw := create_tween().set_parallel(); tw.tween_property(n, "position", Vector3(0, h, 0), .28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); tw.tween_property(n, "scale", Vector3.ONE * .82, .28); tw.tween_property(n, "rotation", Vector3(0, PI, 0), .28)
	hud.pop(me.position + Vector3(0, 2, 0), "", int(l.worth)); city.genommen(l)
## Wirft etwas im Bogen in den Kofferraum
func ins_auto(n: Node3D, wert: int, art := "") -> void:
	var vor := ziel_da(); trunk += wert; if art != "" and art == plan.ziel.get("kind", ""): flags["haupt"] = true
	if not vor and ziel_da(): Sfx.play("sieg", -6); hud.ziel_t = 2.2
	n.reparent(self); Sfx.play("plopp", 0, 1.1 + randf() * .2); var tw := create_tween(); var a := n.position; var s := n.scale.x; tw.tween_method(func(k: float) -> void: n.position = a.lerp(city.auto + Vector3(-1.1, .9, 0), k) + Vector3(0, sin(k * PI) * 1.6, 0); n.scale = Vector3.ONE * s * (1 - k * .6), 0.0, 1.0, .35)
	tw.tween_callback(func() -> void: n.queue_free(); flee.hull.position.y = -.1; flee.hull.scale = Vector3(1.06, .9, 1.06); create_tween().tween_property(flee.hull, "scale", Vector3.ONE, .3).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT))

func _rempeln() -> void:
	for x in guards:
		if not x.awake() or x.position.distance_to(me.position) > 1.05: continue
		if x.art == "brocken": hecht = 0; knocked = .45; vv = -hecht_d * 5; Sfx.play("rums", 2, .7); shake = maxf(shake, .5); hud.pop(x.position + Vector3(0, 1.8, 0), "Bong!"); hud.say("Der Brocken wackelt nicht mal!", 2); x.hear(me.position); return
		x.umwerfen(hecht_d * 7, 4.5); Sfx.play("rums", 3); shake = maxf(shake, .45); lupe(.1, .25); frech("Umgerempelt!", 400 if x.cop else 300, x.position)
	for h in dogs: if h.stoss.length() < .3 and h.position.distance_to(me.position) < 1.0: h.umwerfen(hecht_d * 6)
	if is_instance_valid(schwein) and schwein.position.distance_to(me.position) < 1.2: schwein.platze()

## Münzen am Boden: Geldregen und Sparschwein
func muenze_hin(p: Vector3, von := 9.0) -> void:
	var n := Kit.stueck(muenze(), false); n.position = p + Vector3(0, von, 0); add_child(n); coins.append({"node": n, "p": p, "v": 0.0})
func _muenzen(dt: float) -> void:
	if dr("geld"):
		_regen -= dt; if _regen <= 0 and coins.size() < 26: _regen = .28; var p := me.position + Vector3(randf_range(-8, 8), 0, randf_range(-6, 6)); p.x = clampf(p.x, 1, 43); p.z = clampf(p.z, 1, 29); if not city.blocked(p): muenze_hin(p)
	_pl = maxi(0, _pl - int(randf() < dt * .7))
	for c in coins.duplicate():
		var n: Node3D = c.node; n.rotation.y += dt * 4; if n.position.y > .42: c.v += 16 * dt; n.position.y = maxf(.42, n.position.y - c.v * dt)
		if n.position.y < 1.6 and near(c.p, 1.15) and flug < 0: trick += 150; _pl = mini(_pl + 1, 12); Sfx.play("pling", -4, 1 + _pl * .06); hud.pop(c.p + Vector3(0, .4, 0), "", 150); coins.erase(c); n.queue_free()

func left() -> int:
	var n := 0
	for l in loot: if not l.has("mine"): n += 1
	for x in pingu: if x.state != "auto": n += 1
	return n

func _police() -> void:
	waves += 1; var c := Car.make(City.CREAM, "polizei"); var right := waves % 2 == 1; c.dir = -1.0 if right else 1.0; c.position = Vector3(47 if right else -3, 0, 23.8 if right else 25.6); c.want = 11; c.speed = 11; add_child(c); police.append(c); c.set_meta("halt", 31.0 + waves if right else 15.0)

func _drive() -> void:
	flags.rechtzeitig = city.rechtzeitig(); flags.sieg = true; state = "flucht"; me.visible = false; flee.want = 13; Sfx.play("motor", 4); flags.fahrt = 0.0; Sfx.play("beute"); puff(city.auto + Vector3(-1.8, .3, 0), 6); if not alarm: hud.say("Keiner hat was gemerkt! Leise-Bonus!", 3)
	if is_instance_valid(rudi): rudi.visible = false
func _zur_fahrt() -> void:
	if nur_bruch: state = "ende"; return
	var d := {"plan": plan, "ort": plan.ort if plan.ort >= 0 else Levels.welt(level) % 6, "drehs": drehs, "beute": trunk, "trick": trick, "alarm": alarm, "wellen": waves, "seife": 2 + int(tools.get("seife", 0)), "zeit": clock, "pinguine": tiere(), "ziel": true}
	# Wer leise war, fährt ohne Verfolger nach Hause
	if not alarm: heim(Kasse.abrechnung(d, 1.0, trick, true)); return
	tausche(func() -> Node: var f := Fahrt.new(); f.d = d; return f)

## Erwischt. Trickgeld und ein bisschen Kleingeld bleiben
func finish(won: bool) -> void:
	if won: _zur_fahrt(); return
	state = "ende"; flags.sieg = false; flags.socke = trick + trunk / 10 + carried() / 10; Kasse.plus(flags.socke); Kasse.versuch(level)
	Sfx.loop("glocke", false); Sfx.loop("sirene", false); Sfx.song(""); Sfx.play("pech"); hud.end_t = 0

func _walkers(dt: float) -> void:
	for w in walkers.duplicate():
		var f: Figure = w.fig; var sp := 0.0
		if w.way.is_empty():
			w.wait -= dt
			if w.scared and f.position.x > 1.5 and f.position.x < 42.5: w.way = city.path(f.position, Vector3(1 if f.position.x < 22 else 43, 0, w.z))
			elif w.scared: f.visible = false; walkers.erase(w); continue
			elif w.wait <= 0: w.wait = randf_range(1, 5); w.way = city.path(f.position, Vector3(randf_range(2, 42), 0, w.z + randf_range(-.4, .4)))
		else:
			if w.scared and not w.has("los"): w.los = true; w.way = PackedVector3Array(); continue
			var way2: PackedVector3Array = w.way; var d := way2[0] - f.position; d.y = 0
			if d.length() < .1: way2.remove_at(0); w.way = way2
			else: sp = 3.4 if w.scared else 1.25; f.position += d.normalized() * minf(d.length(), sp * dt); f.face = atan2(d.x, d.z)
		f.speed = sp; f.hurry = w.scared

func _traffic(dt: float) -> void:
	for c in cars:
		var stop := false
		var folk: Array[Vector3] = [me.position]; for g in guards: folk.append(g.position)
		for h in dogs: folk.append(h.position)
		for h in pingu: folk.append(h.position)
		for h in police: folk.append(h.position)
		for p in folk:
			var d: Vector3 = p - c.position; if d.x * c.dir > 0 and d.x * c.dir < 4.2 and absf(d.z) < 1.4: stop = true
		c.want = 0.0 if stop else 4.2
		if c.position.x * c.dir > (47 if c.dir > 0 else 3): c.position.x = -4 if c.dir > 0 else 48; c.visible = not alarm
	for c in police:
		var h: float = c.get_meta("halt"); var gap := (h - c.position.x) * c.dir
		if state == "flucht": c.want = 9; c.dir = 1; continue
		c.want = 11.0 if gap > 7 else maxf(1.2, gap * 1.4) if gap > .3 else 0.0
		if gap <= .3 and not c.has_meta("leer"):
			c.set_meta("leer", true); city.solid(c.position.x - 1.8, c.position.z - .9, c.position.x + 1.8, c.position.z + .9, false)
			for i in 2:
				var g := Guard.new(); g.g = self; g.cop = true; g.position = Vector3(c.position.x + (i - .5) * 1.6, 0, c.position.z - 1.5); g.tempo = plan.tempo; g.reach *= float(plan.sicht) * (.62 if (dr("dunkel") or dr("zwerg")) else 1.0); add_child(g); g.fig.hops = fig.hops; guards.append(g); g.state = "jagd"; g._go(last_seen)
	if state == "flucht" and not _weg:
		flags.fahrt += dt; me.position = flee.position
		flee.position.z = lerpf(flee.position.z, 25.0, 1 - exp(-1.5 * dt))
		if flags.fahrt > (1.5 if alarm else 2.0): _zur_fahrt()

func _things(dt: float) -> void:
	for d in ducks.duplicate():
		var n: Node3D = d.node; d.t -= dt; if n.has_meta("fliegt"): continue
		match str(d.art):
			"wurst": if d.t <= 0: ducks.erase(d); n.queue_free()
			"dyn":
				n.scale = Vector3.ONE * (1 + .12 * maxf(0, sin(d.t * d.t * 6))); (n.material_override as ShaderMaterial).set_shader_parameter("glow", .8 if fmod(d.t, .4) < .15 else 0.0)
				if int(d.t * 4) != int((d.t + dt) * 4): Sfx.play("klick", -4, 1.8)
				if d.t <= 0: ducks.erase(d); n.queue_free(); boom(n.position)
			"seife":
				d.neu -= dt
				if state == "spiel":
					for x in guards:
						if x.awake() and x.fig.speed > .3 and x.position.distance_to(d.at) < .95: d.n -= 1; x.umwerfen(Vector3(sin(x.look), 0, cos(x.look)) * 8, 5.5, 3); Sfx.play("rutsch", 0); frech("Ausgerutscht!", 400, x.position)
					for x in dogs: if x.stoss.length() < .3 and x.position.distance_to(d.at) < .9: d.n -= 1; x.umwerfen(Vector3(sin(x.look), 0, cos(x.look)) * 7); Sfx.play("rutsch", 0, 1.3)
					if d.neu <= 0 and flug < 0 and hecht <= 0 and knocked <= 0 and vv.length() > 1.2 and near(d.at, .85): d.n -= 1; d.neu = .7; hecht = .55; hecht_d = vv.normalized(); Sfx.play("rutsch", 0, 1.1)
				if d.t <= 0 or d.n <= 0: ducks.erase(d); puff(n.position, 3, .7); n.queue_free()
			_:
				d.q -= dt; var f := Vector3(sin(n.rotation.y), 0, cos(n.rotation.y)); var q := n.position + f * dt * .9; q.y = 0
				if city.blocked(q + f * .3): n.rotation.y += 2.1
				else: n.position = Vector3(q.x, absf(sin(d.t * 9)) * .09, q.z)
				n.rotation.z = sin(d.t * 9) * .16
				if d.q <= 0 and d.t > .5:
					d.q = randf_range(5, 11) if d.plage else 1.3; if not d.plage or near(n.position, 13): Sfx.play("ente", -9 if d.plage else 1, randf_range(.8, 1.3) if d.plage else 1.0); hud.ring(n.position)
					for g in guards: if g.position.distance_to(n.position) < (7.0 if d.plage else 14.0) and not (g.state == "jagd" and g._lost < .4): g.hear(n.position)
				if d.t <= 0: ducks.erase(d); puff(n.position, 4); n.queue_free()
	for l in loot:
		if l.has("mine") or not is_instance_valid(l.node): continue
		l.node.position.y = absf(sin(t * 2 + l.at.x)) * .08 if city.open > .5 and not l.has("fest") else 0.0

const YAW := .35
## Soll die Kamera das ganze Haus zeigen?
func drinnen() -> bool: return city.want_open
const PITCH := .87
func _camera(dt: float) -> void:
	var a := get_viewport().get_visible_rect().size.aspect(); var goal := me.position + Vector3(0, .6, 0); var d := 33.0 * zoom * (1.12 if alarm else 1.0) * (.8 if dr("zwerg") else 1.0)
	if a < 1: d *= 1.35
	if state == "ende": d *= 1.1
	elif drinnen(): goal = goal.lerp(city.mitte, .28); d *= 1.08   # Drinnen den ganzen Raum zeigen
	if state == "spiel": goal += vv * .28
	else: goal.x = clampf(goal.x, 8, 36)
	view = view.lerp(goal, 1 - exp(-4.5 * dt)); dist = lerpf(dist, d, 1 - exp(-2.6 * dt))
	var q := Basis(Vector3.UP, YAW) * Basis(Vector3.RIGHT, -PITCH); cam.basis = q; cam.position = view + q.z * dist + q * Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * shake * .22
	sun.directional_shadow_max_distance = dist + 26

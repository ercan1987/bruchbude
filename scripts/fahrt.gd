class_name Fahrt
extends Buehne
## Die Flucht: quer über den Basteltisch bis zur Bude. Lenken, springen, Polizei abhängen, Säcke festhalten
const RAND := 5.6
## Welt je Ort: Boden, Farben, Zeug am Rand, Hindernisse, Schranke, Rollendes
const WELT := [
	{"name": "Über den Basteltisch", "art": 0, "a": "1c6a5e", "b": "9edbc2", "himmel": "123f39", "sonne": "fff0d2", "amb": Color(1, 1, 1), "weg": "5f6a7a", "rand": ["stift", "stift2", "klebeband", "schere", "kleber", "radierer", "stift3", "spitzer", "buch2"], "klotz": ["radierer", "spitzer"], "sperre": "stift3", "rolle": "murmel", "pfuetze": "fff6e4", "beute": "stein"},
	{"name": "Durch den Malkasten", "art": 4, "a": "eadfc6", "b": "c9b48f", "himmel": "7a4a5a", "sonne": "fff0d8", "amb": Color(1, .97, .95), "weg": "6b5a7a", "rand": ["farbtopf", "pinsel", "farbtopf2", "tube", "palette", "farbtopf3", "stift2"], "klotz": ["farbtopf2", "farbtopf3"], "sperre": "pinsel", "rolle": "murmel", "pfuetze": "3f77c4", "beute": "nase"},
	{"name": "Nachts über den Nachttisch", "art": 1, "a": "7a5a4a", "b": "4a3a3f", "himmel": "0d1526", "sonne": "8fa4ff", "amb": Color(.54, .60, .96), "weg": "4a5470", "rand": ["wecker", "kerze", "buch", "tasse", "buch2", "kerze"], "klotz": ["buch", "kerze"], "sperre": "stift", "rolle": "murmel", "pfuetze": "49c6e0", "beute": "klo"},
	{"name": "Quer durch die Küche", "art": 2, "a": "f6efe0", "b": "e98a78", "himmel": "7a4a30", "sonne": "ffe6bd", "amb": Color(1, .97, .92), "weg": "7a6a60", "rand": ["tasse", "teller", "milch", "loeffel", "streuer", "nudelholz", "teller"], "klotz": ["milch", "streuer"], "sperre": "wuerfel", "rolle": "riesenkeks", "pfuetze": "ffffff", "beute": "rezept"},
	{"name": "Durch die Modelleisenbahn", "art": 4, "a": "b5a552", "b": "9a8a42", "himmel": "6b4a3f", "sonne": "ffd29a", "amb": Color(1, .93, .86), "weg": "6a6058", "rand": ["baum", "haus", "baum2", "koffer", "signal", "baum", "haus"], "klotz": ["koffer", "haus"], "sperre": "zug", "rolle": "murmel", "pfuetze": "8a6a4a", "beute": "gold"},
	{"name": "Übers Gefrierfach", "art": 3, "a": "a9d8ec", "b": "d9f0f8", "himmel": "47779a", "sonne": "e6f2ff", "amb": Color(.92, .98, 1.08), "weg": "7a92a8", "rand": ["eis", "riesenpinguin", "stieleis", "kugel", "eis2", "stieleis"], "klotz": ["eis", "eis2"], "sperre": "eis2", "rolle": "murmel", "pfuetze": "e6fbff", "beute": "ei"}]
var d := {}                       # vom Bruch: ort, beute, trick, mal, alarm, wellen, seife, sterne ...
var hud := FahrtHud.new()
var w := {}
var h := 0.0                      # Härte 0 bis 1
var nur_flucht := false
var laenge := 560.0
var s := 0.0
var x := 0.0
var y := 0.0
var vx := 0.0
var vy := 0.0
var v := 9.0
var tempo := 18.0
var state := "los"                # los, ziel, sprung, gestoppt
var auto := Node3D.new()
var wagen: Car
var ladung: Array[Node3D] = []
var voll := 4
var saecke := 4
var schutz := 1.0
var turbo := 0.0
var raketen := 0
var seife := 2
var schmier := 0.0
var trick := 0
var kette := 0
var kette_t := 0.0
var clock := 0.0
var plan: Array[Dictionary] = []
var dinge: Array[Dictionary] = []
var cops: Array[Dictionary] = []
var gruppen := {}
var finger := -1
var px := 0.0
var strasse: Array[Node3D] = []
var boden: MeshInstance3D
var bmat: ShaderMaterial
var flammen: Array[Node3D] = []
var _kopien: Array[ShaderMaterial] = []
var _rand := 0.0
var _quietsch := 0.0
var _pl := 0
var _halt := 0.0
var _zk := randf() * 9

func _ready() -> void:
	if d.is_empty(): d = {"plan": Levels.plan(5), "ort": 0, "drehs": [], "beute": 30000, "trick": 0, "alarm": true, "wellen": 2, "seife": 3, "zeit": 30.0, "ziel": true}
	h = d.plan.h; nur_flucht = d.plan.art == "flucht"
	w = WELT[d.ort]; var dunkel: bool = dr("dunkel"); var am: Color = w.amb; if dunkel: am = Color(.40, .45, .72)
	aufbau(hud, Color(w.himmel) if not dunkel else Color("0a1119"), Color(w.sonne) if not dunkel else Color("7a86b8"), am); hud.f = self; Kit.material().set_shader_parameter("g_shade", null); sun.rotation_degrees = Vector3(-50, 32, 0); cam.near = 1; cam.far = 190; (tilt.material as ShaderMaterial).set_shader_parameter("power", .45)
	_vorrat(); _boden(); _wagen(); _planen(); Sfx.song("fahrt"); hud.say(_spruch(), 4); _bild(9)
func _spruch() -> String: return "Lenk mit dem Finger. Halt die Säcke fest!" if info.get("coarse", false) else "Lenken mit Pfeiltasten oder Maus. Halt die Säcke fest!"
func _vorrat() -> void:
	voll = clampi(ceili(int(d.beute) / 7000.0), 3, 6); saecke = voll; seife = int(d.get("seife", 2)); raketen = 1 + Kasse.stufe("rakete") if Kasse.hat("rakete") else 0; laenge = float(d.plan.get("laenge", 390 + int(h * 4) * 30))

# ---------- Aufbau ----------
func _boden() -> void:
	var pm := PlaneMesh.new(); pm.size = Vector2(150, 190); pm.subdivide_depth = 60; pm.subdivide_width = 20; boden = MeshInstance3D.new(); boden.mesh = pm; boden.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; bmat = ShaderMaterial.new(); bmat.shader = load("res://shaders/tisch.gdshader"); boden.material_override = bmat; add_child(boden)
	for n: String in ["a", "b"]: bmat.set_shader_parameter(n, Color(w[n]))
	bmat.set_shader_parameter("art", w.art); bmat.set_shader_parameter("g_day", Kit.material().get_shader_parameter("g_day")); var am: Vector3 = Kit.material().get_shader_parameter("g_amb"); bmat.set_shader_parameter("g_amb", am)
	# Straße aus gesteckten Schienenstücken
	var m := Kit.lager("strasse_" + str(w.weg), func(k: Kit) -> void:
		for i in 10:
			var z := -1.5 - i * 3.0; k.box(Vector3(0, .02, z), Vector3(13.2, .12, 2.97), Kit.col(w.weg, .3), .05, 1)
			for q: float in [-6.6, 6.6]: k.box(Vector3(q, .16, z), Vector3(.42, .34, 2.9), Kit.col(City.CREAM if i % 2 else City.RED, .4), .1, 1)
			if i % 2 == 0: for q: float in [-2.1, 2.1]: k.box(Vector3(q, .085, z), Vector3(.18, .02, 1.7), Kit.col("f7edd6", .3), .005)
		)
	for i in 6: var n := Kit.stueck(m); n.position.z = -i * 30.0 + 30; add_child(n); strasse.append(n)

func _wagen() -> void:
	wagen = Car.make("e8574a", "flucht"); wagen.gelenkt = true; wagen.rotation.y = PI / 2; auto.add_child(wagen); add_child(auto)
	for i in voll: var n := Beute.stueck("sack"); n.position = Vector3([-.38, .38, -.38, .38, 0.0, 0.0][i], [1.86, 1.86, 1.86, 1.86, 2.4, 2.4][i], [-.1, -.1, .62, .62, .1, .7][i]); n.scale = Vector3.ONE * .95; auto.add_child(n); ladung.append(n)
	var t0 := Beute.stueck(w.beute); t0.position = Vector3(0, 1.0, 1.75); t0.scale = Vector3.ONE * .9; auto.add_child(t0)
	for i in mini(int(d.get("pinguine", 0)), 3): var p := Pinguin.stueck(); p.scale = Vector3.ONE * .8; p.position = Vector3(-.6 + i * .6, 1.75, -.7); auto.add_child(p); ladung[0].set_meta("p", true)
	if Kasse.hat("rudi"): var r := Kit.stueck(Kit.lager("rudi", Rudi.form)); r.position = Vector3(.55, .95, -1.1); r.rotation.y = PI; auto.add_child(r)
	for q: float in [-.5, .5]: var f := Kit.stueck(Kram.netz("flamme"), false); f.position = Vector3(q, .55, 2.2); f.visible = false; auto.add_child(f); flammen.append(f)
	if dr("dunkel") or d.ort == 2:
		var l := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(8, 22); l.mesh = pm; l.position = Vector3(0, .14, -9); var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/schein.gdshader"); sm.set_shader_parameter("col", Color(1, .84, .5, .42)); l.material_override = sm; l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; auto.add_child(l)

# ---------- Strecke ----------
func _neu(art: String, z: float, q: float, e := {}) -> void: var o := {"art": art, "s": z, "x": q, "w": 1.0, "l": 1.0, "h": 2.0, "y": 0.0, "v": 0.0, "netz": art}; o.merge(e, true); plan.append(o)
func _coins(z: float, n: int, f: Callable, hoch := 0.0) -> void: for i in n: _neu("muenze", z + i * 2.6, f.call(i), {"y": hoch})
func _planen() -> void:
	_strecke(); var anz: int = int(d.plan.get("cops", 1 + mini(3, int(d.wellen)) + int(h * 2.5))); if dr("doppelt"): anz += 2
	anz = mini(anz, 12); for i in anz: plan.append({"art": "polizei", "s": lerpf(70, laenge - 130, (i + .3) / anz)})
	plan.sort_custom(func(a: Dictionary, b2: Dictionary) -> bool: return a.s < b2.s)
	_neu("tor", laenge, 0, {"netz": "tor", "w": 0.0}); _neu("schanze", laenge + 6, 0, {"w": 9.0, "l": 3.2, "breit": 3.1, "ziel": true})
## Bunte Folge von Abschnitten bis kurz vor Schluss
func _strecke() -> void:
	var z := 46.0; var pool := ["verkehr", "slalom", "kegel", "schanze", "rollen", "turbo", "pfuetzen", "bogen", "gegen", "muenzen"]; var folge: Array = ["muenzen", "kegel", "schanze"] if d.plan.n == 5 else [["muenzen", "schanze"], ["kegel", "verkehr"], ["turbo", "schanze"], ["slalom", "kegel"]].pick_random(); var letzte := ""
	while z < laenge - 70:
		var n: String
		if folge.size(): n = folge.pop_front()
		else:
			if pool.is_empty() or pool.size() < 4: pool += ["verkehr", "slalom", "kegel", "schanze", "rollen", "turbo", "schanze"]
			n = pool.pick_random(); if n == letzte: continue
			pool.erase(n)
		letzte = n; z += call("_m_" + n, z) + 10.0 - 6.0 * h
func _m_muenzen(z: float) -> float: var a := randf_range(2.5, 4.2) * (1 if randf() < .5 else -1); _coins(z, 14, func(i: int) -> float: return sin(i * .42) * a); return 34
func _m_kegel(z: float) -> float:
	var q := randf_range(-2.6, 2.6); var g := "k%d" % int(z); gruppen[g] = 9; _coins(z, 4, func(_i: int) -> float: return q); var i := 0
	for r in 5: for c in [1, 2, 3, 2, 1][r]: _neu("kegel", z + 13 + r * .95, q + (c - ([1, 2, 3, 2, 1][r] - 1) * .5) * 1.0, {"w": .25, "l": .25, "gruppe": g}); i += 1
	return 24
func _m_schanze(z: float) -> float:
	var q: float = [-3.2, 0.0, 3.2].pick_random(); _neu("schanze", z + 6, q, {"w": 2.1, "l": 3.2}); _coins(z - 6, 3, func(_i: int) -> float: return q); _coins(z + 13, 6, func(_i: int) -> float: return q, 2.6)
	if w.sperre == "zug": for i in 7: _neu("sperre", z + 19, -13 + i * 4.1, {"netz": ["waggon", "waggon2", "waggon3"][i % 3], "w": 1.9, "l": .9, "h": 1.5, "vx": 1.6, "gruppe2": z})
	elif w.sperre in ["eis2", "wuerfel"]: for i in 7: _neu("sperre", z + 19, -6 + i * 2.0, {"netz": w.sperre, "w": 1.0, "l": .8, "h": 1.4, "gr": .8})
	else: _neu("sperre", z + 19, .8, {"netz": w.sperre, "w": 7.0, "l": .8, "h": 1.3}); _neu("sperre", z + 21, -.8, {"netz": w.sperre, "w": 7.0, "l": .8, "h": 1.3, "dreh": PI})
	return 40
func _m_verkehr(z: float) -> float:
	for r in 3:
		var frei := randi() % 3
		for i in 3:
			if i == frei: _coins(z + r * 17, 3, func(_i: int) -> float: return (i - 1) * 3.9)
			else: _neu("auto", z + r * 17 + randf_range(-2, 2), (i - 1) * 3.9, {"w": .8, "l": 1.7, "v": 7.0, "netz": "", "farbe": ["f0aa28", "9fd8bd", "8cc7e0", "f2a59b", "b9a2d0"].pick_random()})
	return 74
func _m_gegen(z: float) -> float:
	for i in 3: _neu("auto", z + 16 + i * 19, [-3.9, 0.0, 3.9].pick_random(), {"w": .8, "l": 1.7, "v": -6.0, "netz": "", "farbe": ["f0aa28", "9fd8bd", "8cc7e0", "f2a59b"].pick_random()})
	return 46
func _m_slalom(z: float) -> float:
	var r := 1.0 if randf() < .5 else -1.0
	for i in 5: r = -r; _neu("klotz", z + i * 14, r * 2.9, {"netz": "ente" if dr("enten") else (w.klotz as Array).pick_random(), "w": 1.35, "l": 1.0, "rot": randf_range(-.4, .4)}); _coins(z + i * 14 - 2, 3, func(_i: int) -> float: return -r * 2.6)
	return 66
func _m_rollen(z: float) -> float:
	for i in 3: _neu("rolle", z + i * 15, 0, {"netz": w.rolle, "w": .85, "l": .85, "ph": randf() * TAU}); _coins(z + i * 15 + 5, 2, func(_i: int) -> float: return randf_range(-3, 3))
	return 42
func _m_turbo(z: float) -> float:
	var q := randf_range(-2.5, 2.5); for i in 2: _neu("turbo", z + i * 17, q * (1 if i == 0 else -1), {"w": 1.4, "l": 2.0}); _coins(z + i * 17 + 5, 4, func(k: int) -> float: return lerpf(q, -q, k / 4.0) * (1 if i == 0 else -1))
	for i in 5: _neu("turm", z + 30 + i * 6, randf_range(-4, 4), {"w": .9, "l": .8, "h": 2.4})
	return 60
func _m_pfuetzen(z: float) -> float:
	for i in 4: var q := randf_range(-3.8, 3.8); _neu("pfuetze", z + i * 10, q, {"w": 1.7, "l": 1.6, "gr": randf_range(.85, 1.2)}); _coins(z + i * 10 + 4, 1, func(_i: int) -> float: return -q)
	return 38
func _m_bogen(z: float) -> float:
	var q: float = [-2.6, 0.0, 2.6].pick_random()
	for i in 4: _neu("deko", z + i * 5.5, q, {"netz": "bogen"}); for r: float in [-1, 1]: _neu("huetchen", z + i * 5.5, q + r * 3.3, {"w": .5, "l": .5, "h": 1.0})
	_coins(z, 7, func(_i: int) -> float: return q); return 26

func _erscheint(o: Dictionary) -> void:
	if o.art == "polizei": _streife(); return
	var n: Node3D
	match str(o.art):
		"muenze": n = Kit.stueck(muenze(), false); n.scale = Vector3.ONE * (2.4 if dr("riesig") else 1.55)
		"auto": n = Node3D.new(); var c := Car.make(o.farbe); c.gelenkt = true; c.rotation.y = PI / 2 if o.v > 0 else -PI / 2; n.add_child(c)
		"pfuetze": n = Kit.stueck(Kit.lager("pf_" + str(w.pfuetze), func(k: Kit) -> void: k.lathe(Vector3.ZERO, [[0, .1], [1.75, .1], [1.8, .12], [1.7, .15], [0, .15]], Kit.col(w.pfuetze, .95), 18); for i in 5: k.lathe(Vector3(cos(i * 1.4) * 1.7, 0, sin(i * 1.4) * 1.7), [[0, .1], [.55 + (i % 3) * .14, .1], [.5 + (i % 3) * .14, .145], [0, .145]], Kit.col(w.pfuetze, .95), 12)), false)
		"seife": n = Kit.stueck(Kram.netz("seife")); n.scale = Vector3.ONE * 1.3
		"sack": n = Beute.stueck("sack"); n.scale = Vector3.ONE * 1.7
		_: n = Kit.stueck(Kram.netz(o.netz))
	if o.art == "schanze" and o.get("ziel", false): n.scale.x = 3.15
	if o.has("gr"): n.scale *= o.gr
	n.position = Vector3(o.x, o.y + (.75 if o.art == "muenze" else 0.0), -o.s); n.rotation.y = o.get("rot", 0.0) + o.get("dreh", 0.0); add_child(n); o.node = n; dinge.append(o)

func _streife() -> void:
	var n := Node3D.new(); var c := Car.make(City.CREAM, "polizei"); c.gelenkt = true; c.rotation.y = PI / 2; n.add_child(c); _kopien.append((c.lamp as MeshInstance3D).material_override); add_child(n)
	var q := x + (3.4 if x < 0 else -3.4); cops.append({"node": n, "car": c, "s": s - 20.0, "x": q, "vx": 0.0, "y": 0.0, "st": "holt", "t": randf_range(.2, .8), "seite": signf(q - x)}); if cops.size() == 1: hud.say("Polizei! Abdrängen oder Seife werfen.", 2.6)

# ---------- Eingabe ----------
func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_SPACE, KEY_E, KEY_1: wirf_seife()
			KEY_SHIFT, KEY_2: zuende()
			KEY_M: Sfx.toggle()
	elif e is InputEventScreenTouch:
		if e.pressed:
			var n := hud.hat(e.position); if n != "": hud.druck(n); return
			finger = e.index; px = e.position.x
		elif e.index == finger: finger = -1
	elif e is InputEventScreenDrag and e.index == finger: px = e.position.x

func dr(n: String) -> bool: return n in (d.drehs as Array)
func punkte() -> int: return int(int(d.beute) * float(saecke) / voll) + int(d.trick) + trick
func wirf_seife() -> void:
	if seife <= 0 or state != "los": return
	seife -= 1; Sfx.play("plopp", 0, 1.4)
	if dr("knall"):
		Sfx.play("bumm", 3); shake = .8; puff(auto.position + Vector3(0, .5, 6), 12, 1.6); for c in cops.duplicate(): if c.st != "raus" and absf(c.s - s) < 16: _raus(c, "Abgehoben!", 600)
		return
	for q: float in [-2.1, 0, 2.1]: _erscheint({"art": "seife", "s": s - 3.4 - absf(q) * .5, "x": clampf(x + q, -5.4, 5.4), "w": 1.3, "l": 1.2, "h": 1.0, "y": 0.0, "v": 0.0, "netz": "", "gr": 1.0})
func zuende() -> void:
	if raketen <= 0 or turbo > 0 or state != "los": return
	raketen -= 1; _boost(1.7)
func _boost(z: float) -> void: turbo = maxf(turbo, z); Sfx.play("turbo", 2); shake = maxf(shake, .3); zittern(40)

# ---------- Ablauf ----------
func frech(t0: String, eur: int, p: Vector3) -> void:
	kette = kette + 1 if kette_t > 0 else 1; kette_t = 6.0; var m := mini(kette, 5); trick += eur * m; hud.pop(p + Vector3(0, 1.4, 0), t0, eur * m, m); Sfx.play("kasse", -5, 1 + m * .07)
func biege() -> Vector2: return Vector2(.0017 * sin(s * .012 + _zk) + .0006 * sin(s * .031), .00115)
func verbogen(p: Vector3) -> Vector3: var q := maxf(0, (-s + 2.0) - p.z); var c := biege(); return p + Vector3(c.x * q * q, -c.y * q * q, 0)

func _process(dt: float) -> void:
	dt = grund(dt); clock += dt; kette_t = maxf(0, kette_t - dt); schutz = maxf(0, schutz - dt); turbo = maxf(0, turbo - dt); schmier = maxf(0, schmier - dt); _quietsch -= dt
	if state in ["los", "ziel", "sprung"]: _fahren(dt)
	else: v = move_toward(v, 0, dt * 14); s += v * dt; _halt += dt; if _halt > 1.5: _fertig(geschafft())
	_dinge(dt); _cops(dt); _bild(dt)

func geschafft() -> bool: return false
func grundtempo() -> float: return 17.0 + 6.5 * h + 4.0 * minf(1, s / laenge)
func _fahren(dt: float) -> void:
	tempo = grundtempo(); var ziel := 32.0 if turbo > 0 else tempo; v = move_toward(v, ziel, dt * (26 if turbo > 0 else 9)); s += v * dt
	var soll := 0.0; var ax := Input.get_axis("links", "rechts"); var a0 := cam.unproject_position(Vector3(0, 0, -s)); var a1 := cam.unproject_position(Vector3(1, 0, -s))
	if state != "los": soll = clampf(-x * 3, -8, 8)
	elif absf(ax) > .1: soll = ax * 11.5
	elif finger >= 0: soll = clampf(((px - a0.x) / maxf(1, a1.x - a0.x) - x) * 8.5, -13, 13)
	var griff := 1.3 if schmier > 0 else 2.5 if y > .3 else 5.5 if d.ort == 5 or dr("eis") else 11.0; vx = lerpf(vx, soll, 1 - exp(-griff * dt)); x += vx * dt
	if absf(x) > RAND: x = clampf(x, -RAND, RAND); if absf(vx) > 5: Sfx.play("rums", -4, 1.4); shake = maxf(shake, .3); _funken(Vector3(x + signf(x) * .8, .4, -s))
	if absf(x) >= RAND: vx *= -.25
	if absf(soll - vx) > 12 and _quietsch <= 0 and y < .1: _quietsch = .9; Sfx.play("reifen", -9, randf_range(.9, 1.1))
	# Schanzen, Flug, Landung
	var g := 10.0 if dr("mond") and state == "los" else 22.0; var auf := 0.0; var steig := 0.0
	for o in dinge:
		if o.art != "schanze" or absf(x - o.x) > o.w: continue
		var k: float = (s - (o.s - 3.2)) / 6.4
		if k > 0 and k < 1: auf = k * 1.65; steig = v * .26
	if y <= auf + .02 and vy <= 0.01 or auf > y:
		if auf > 0: y = auf; vy = steig + 1.8
		elif y <= 0:
			if vy < -5: _gelandet()
			y = 0; vy = 0
	if y > auf: vy -= g * dt; y = maxf(auf, y + vy * dt)
	_ankunft(dt); if state == "los" and y > 2.2 and vy < .3 and not has_meta("hoch"): set_meta("hoch", true); frech("Abflug!", 200, auto.position)
func _ankunft(dt: float) -> void:
	if state == "los" and s > laenge - 8: state = "ziel"; finger = -1; schutz = 99
	if state == "ziel" and s > laenge + 9.2: state = "sprung"; vy = 13.5; v = 27; y = 1.7; Sfx.play("boing", 3, .8); Sfx.play("turbo", 0); lupe(1.0, .45); hud.pop(auto.position, "Ab nach Hause!")
	if state == "sprung" and y <= .01 and s > laenge + 16:
		v = move_toward(v, 0, dt * 60)
		if v < 3: _fertig(true)

func _gelandet() -> void:
	Sfx.play("plopp", 2, .6); shake = maxf(shake, .35); puff(auto.position, 5); wagen.hull.scale = Vector3(1.1, .78, 1.1); create_tween().tween_property(wagen.hull, "scale", Vector3.ONE, .4).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	if has_meta("hoch"): remove_meta("hoch")
	for c in cops: if c.st != "raus" and absf(c.x - x) < 1.7 and absf(c.s - s) < 3.2: _raus(c, "Dachlandung!", 900)
func _funken(p: Vector3) -> void: for i in 4: wirf(Kit.lager("funke", func(k: Kit) -> void: k.ball(Vector3.ZERO, Vector3.ONE * .12, Kit.col("ffd98a", 1.0), 6)), p, Vector3(randf_range(-3, 3), randf_range(2, 5), -v * .7), 1.0, .6)

## Treffer: ein Sack fliegt runter. Man kann ihn wieder einsammeln
func _treffer(t0: String) -> void:
	if schutz > 0 or turbo > 0 or state != "los": return
	schutz = 1.5; kette = 0; kette_t = 0; shake = 1.0; v *= .55; Sfx.play("crash", 4); zittern(90); geld(auto.position + Vector3(0, 1, 0), 9, 6); saecke -= 1
	if saecke < 0: state = "gestoppt"; saecke = 0; Sfx.song(""); Sfx.play("pech"); hud.say("Gestoppt!", 3); return
	hud.pop(auto.position + Vector3(0, 1.5, 0), t0); ladung[saecke].visible = false
	_erscheint({"art": "sack", "s": s + 9, "x": clampf(x + randf_range(-3.2, 3.2), -5, 5), "w": 1.3, "l": 1.2, "h": 4.0, "y": 0.0, "v": 13.0, "netz": "", "hoch": 7.0}); hud.say("Sack verloren! Sammel ihn wieder ein.", 2.0)

func _dinge(dt: float) -> void:
	while plan.size() and plan[0].s < s + 105: _erscheint(plan.pop_front())
	for o in dinge.duplicate():
		var n: Node3D = o.node; var rel: float = o.s - s
		if rel < -14 or not is_instance_valid(n): dinge.erase(o); if is_instance_valid(n): n.queue_free(); continue
		var nah: bool = absf(rel) < o.l + (.5 if o.art == "muenze" else 1.5) and absf(x - o.x) < o.w + .75
		match str(o.art):
			"muenze":
				n.rotation.y += dt * 4
				if absf(rel) < 1.7 and absf(x - o.x) < 1.6 and absf(y - o.y) < 1.8: dinge.erase(o); n.queue_free(); var e := 100 if dr("riesig") else 50; trick += e; _pl = _pl + 1 if clock - float(get_meta("pl", 0.0)) < .7 else 0; set_meta("pl", clock); Sfx.play("pling", -7, 1 + mini(_pl, 14) * .055)
			"auto":
				if rel < 62: o.s += o.v * dt
				n.position.z = -o.s; if o.v < 0 and rel < 34 and not o.has("hup"): o.hup = true; Sfx.play("hup", -4, randf_range(.9, 1.2))
				if nah and y < 1.4:
					dinge.erase(o); _weg_damit(o, 11)
					if turbo > 0: frech("Platz da!", 300, n.position)
					else: _treffer("Rums!")
				elif rel < 0 and not o.has("vorbei"): o.vorbei = true; if absf(x - o.x) < 2.5 and y < 1: frech("Haarscharf!", 100, n.position)
			"kegel", "huetchen", "turm":
				if nah and y < o.h:
					dinge.erase(o); Sfx.play("kegel", -3, randf_range(.9, 1.2)); shake = maxf(shake, .15)
					if o.art == "turm": n.queue_free(); frech("Zuckerturm!", 100, n.position); for i in 6: wirf(Kit.lager("zucker", func(k: Kit) -> void: k.box(Vector3.ZERO, Vector3.ONE * .85, Kit.col("fff6e4", .3), .1, 2)), n.position + Vector3(randf_range(-.6, .6), .6 + i * .35, 0), Vector3(randf_range(-6, 6) + vx * .4, randf_range(4, 9), -v * randf_range(.6, 1.2)), 1.0, 2.2)
					else: _weg_damit(o, 8)
					if o.has("gruppe"): gruppen[o.gruppe] -= 1; if gruppen[o.gruppe] == 0: frech("Alle Neune!", 1000, n.position)
			"klotz", "rolle":
				if o.art == "rolle": var a: float = o.ph + clock * 1.7; o.x = sin(a) * 4.4; n.position = Vector3(o.x, 1.1 if o.netz == "murmel" else .25, -o.s); n.rotation.z = -o.x / 1.1; n.position.y += absf(sin(a * 3)) * .3
				if nah and y < 1.7:
					if turbo > 0: dinge.erase(o); _weg_damit(o, 13); frech("Freie Bahn!", 300, n.position)
					else: _treffer("Bong!"); vx = signf(x - o.x + .01) * 9
			"sperre":
				if o.has("vx"): o.x += o.vx * dt * (1.5 if rel < 60 else 0.0); n.position.x = o.x
				if nah and y < o.h - .3: dinge.erase(o); _weg_damit(o, 9); _treffer("Krach!")
			"pfuetze": if nah and y < .2 and not o.has("ja"): o.ja = true; schmier = .75; vx += signf(vx + .01) * 5; Sfx.play("rutsch", -3, 1.2); puff(auto.position, 4)
			"turbo": if nah and y < .4 and not o.has("ja"): o.ja = true; _boost(1.05)
			"sack":
				o.v = move_toward(o.v, 9, dt * 8); o.s += o.v * dt; o.hoch -= 18 * dt; o.y += o.hoch * dt; if o.y < 0: o.y = 0; o.hoch = absf(o.hoch) * .55
				n.position = Vector3(o.x, o.y, -o.s); n.rotation.x -= dt * 5; n.scale = Vector3.ONE * (1.7 + .2 * sin(clock * 14))
				if absf(rel) < 2.4 and absf(x - o.x) < 1.9 and rel < 8 and schutz < 1.1: dinge.erase(o); n.queue_free(); ladung[saecke].visible = true; saecke += 1; frech("Gerettet!", 300, auto.position); Sfx.play("beute")
			"seife":
				for c in cops: if c.st != "raus" and absf(c.s - o.s) < 2.4 and absf(c.x - o.x) < 1.9: _raus(c, "Eingeseift!", 700); Sfx.play("rutsch"); break
			_: _extra(o, rel, dt)

func _extra(_o: Dictionary, _rel: float, _dt: float) -> void: pass
func _weg_damit(o: Dictionary, kraft: float) -> void:
	var n: Node3D = o.node; bits.append({"node": n, "v": Vector3((o.x - x) * 4 + vx * .3 + randf_range(-3, 3), kraft * randf_range(.7, 1.1), -v * randf_range(.8, 1.25)), "s": Vector3(randf_range(3, 9), randf_range(-6, 6), randf_range(-6, 6)), "t": 1.8, "k": n.scale.x})

# ---------- Polizei ----------
func _raus(c: Dictionary, t0: String, eur: int) -> void: c.st = "raus"; c.t = 2.2; c.vy = 7.0; c.vx = (signf(c.x - x + .01) * 9) if t0 != "Eingeseift!" else randf_range(-7, 7); Sfx.play("crash", 1, 1.15); frech(t0, eur, c.node.position); geld(c.node.position, 4); lupe(.1, .35)
func _cops(dt: float) -> void:
	for c in cops.duplicate():
		var n: Node3D = c.node; var rel: float = c.s - s; c.t -= dt; var langsam: float = .55 if dr("muede") else 1.0
		match str(c.st):
			"holt":
				# Aufholen und neben dem Wagen einreihen
				var zs := s - .3; c.s = lerpf(c.s, zs, 1 - exp(-1.1 * langsam * dt)) + minf(v, 24) * dt; c.x = lerpf(c.x, clampf(x + c.seite * 3.1, -5.7, 5.7), 1 - exp(-2.4 * dt))
				if absf(clampf(x + c.seite * 3.1, -5.7, 5.7) - x) < 2: c.seite = -c.seite
				if absf(rel) < 2.2 and c.t <= 0 and state == "los": c.st = "zielt"; c.t = (.72 - .3 * h) / langsam; Sfx.play("quiek", -7, .6)
			"zielt": c.s += v * dt + (s - .2 - c.s) * dt * 3; c.x = lerpf(c.x, clampf(x + c.seite * 3.5, -6, 6), 1 - exp(-5 * dt)); if c.t <= 0: c.st = "rammt"; c.t = .5; c.vx = -c.seite * 12.5 * langsam
			"rammt": c.s += v * dt; c.x += c.vx * dt; if c.t <= 0 or absf(c.x) > 6: c.st = "faellt"; c.t = randf_range(1.0, 2.0); c.x = clampf(c.x, -5.9, 5.9)
			"faellt": c.s += (v - 7) * dt; if c.t <= 0: c.st = "holt"; c.t = randf_range(.5, 1.2); c.seite = signf(c.x - x + .01)
			"raus":
				c.s += v * .5 * dt; c.x += c.vx * dt; c.vy -= 20 * dt; c.y = maxf(0, c.y + c.vy * dt); n.rotation += Vector3(3, 9, 5) * dt; n.scale = Vector3.ONE * clampf(c.t * 2, .01, 1); if c.t <= 0: cops.erase(c); n.queue_free(); continue
		if c.st != "raus":
			# Berührung: Wer mit Schwung lenkt, gewinnt
			var dx: float = c.x - x
			if absf(dx) < 1.75 and absf(c.s - s) < 3.0 and y < 1.2 and state == "los":
				if turbo > 0 or vx * signf(dx) > 4.2: _raus(c, "Abgedrängt!", 800); vx *= -.3
				elif c.st == "rammt": _treffer("Gerammt!"); vx = -signf(dx) * 8; c.st = "faellt"; c.t = 1.8
				else: c.x = x + signf(dx) * 1.76
			for o in dinge: if o.art in ["klotz", "sperre", "rolle", "auto"] and absf(o.s - c.s) < o.l + 1.6 and absf(o.x - c.x) < o.w + .7 and absf(c.s - s) < 9: _raus(c, "Blechschaden!", 600); dinge.erase(o); _weg_damit(o, 8); break
			if state != "los": c.s -= 14 * dt; if rel < -24: cops.erase(c); n.queue_free(); continue
			n.rotation.y = lerpf(n.rotation.y, (-c.vx * .05 if c.st == "rammt" else 0.0), 1 - exp(-10 * dt)); n.rotation.z = sin(clock * 40) * .05 if c.st == "zielt" else 0.0
		n.position = Vector3(c.x, c.y, -c.s); for q: Node3D in (c.car as Car).wheels: q.rotation.z -= v * dt / .36
		((c.car.lamp as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("glow", .9 if fmod(clock, .3) < .15 else 0.0)
	Sfx.loop("sirene", cops.any(func(c: Dictionary) -> bool: return c.st != "raus"), -23)

# ---------- Bild ----------
func _bild(dt: float) -> void:
	auto.position = Vector3(x, y, -s); auto.rotation = Vector3(clampf(vy * .035, -.35, .4) if y > .05 else 0.0, clampf(-vx * .038, -.5, .5), clampf(vx * .012, -.14, .14)); for n in wagen.wheels: n.rotation.z -= v * dt / .36
	wagen.hull.position.y = sin(clock * 34) * .02; auto.visible = schutz <= 0 or schutz > 50 or fmod(clock, .16) < .1 or state != "los"
	for f in flammen: f.visible = turbo > 0 or state == "sprung"; f.scale = Vector3.ONE * randf_range(1.0, 1.9)
	for i in ladung.size(): ladung[i].rotation.z = sin(clock * 9 + i) * .06 - vx * .02
	for n in strasse: if n.position.z > -s + 45: n.position.z -= 180; n.visible = n.position.z > -(laenge - 29)
	# Tisch endet an der Kante, dahinter steht die Bude auf dem Nachbartisch
	var ende := -(laenge + 11.0); boden.position = Vector3(0, -.02, maxf(-s - 60, ende + 95)); _rand -= 0
	while _rand < s + 100 and _rand < laenge - 5: _rand += 8.5; _deko(_rand)
	if s > laenge - 110 and not has_meta("bude"): set_meta("bude", true); var b := Bude.huette_node(); b.position = Vector3(0, 0, -(laenge + 56)); add_child(b)
	var bg := biege(); var g := Vector3(bg.x, bg.y, -s + 2.0); Kit.material().set_shader_parameter("g_biege", g); bmat.set_shader_parameter("g_biege", g); for m in _kopien: m.set_shader_parameter("g_biege", g)
	var hoch := get_viewport().get_visible_rect().size.aspect() < 1; var schub := clampf((v - 18) / 14, 0, 1)
	var p := Vector3(x * .6, (18.5 if hoch else 11.5) + y * .45, -s + (13.5 if hoch else 13.0) + schub * 1.5); var z := Vector3(x * .72, y * .4, -s - (7.0 if hoch else 8.5)); view_p = p if dt > 1 else view_p.lerp(p, 1 - exp(-14 * dt)); view_p.z = p.z; cam.fov = lerpf(cam.fov, (66.0 if hoch else 43.0) + schub * 9, 1 - exp(-5 * dt)) if dt < 1 else 43.0
	cam.position = view_p + Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * shake * .3; cam.look_at(z + Vector3(0, 0, 0)); sun.directional_shadow_max_distance = 62
var view_p := Vector3.ZERO
var _dn := 0
func _deko(z: float) -> void:
	_dn += 1; var l: Array = w.rand; for r: float in [-1, 1]:
		if randf() < .2: continue
		var n: String = l[(_dn * 2 + int(r > 0) * 3 + randi() % 2) % l.size()]; var gr := randf_range(1.0, 1.55); var o := {"art": "deko", "s": z + randf_range(-2, 2), "x": r * randf_range(12, 19), "w": 0.0, "l": 0.0, "h": 0.0, "y": 0.0, "v": 0.0, "netz": n, "gr": gr, "rot": randf() * TAU}; _erscheint(o)

func _fertig(heil: bool) -> void:
	if _weg: return
	Sfx.play("sieg" if heil else "plopp"); Sfx.loop("sirene", false); var q := Kasse.abrechnung(d, float(saecke) / voll, int(d.trick) + trick, heil)
	tausche(func() -> Node: var b := Karte.new(); b.bilanz = q; return b)

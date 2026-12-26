class_name Karte
extends Buehne
## Levelkarte: ein endloser Weg über den Basteltisch. Alle zehn Level beginnt eine neue Welt
const S := 4.6                    # Abstand zweier Level
var hud := KarteHud.new()
var bilanz := {}                  # Ergebnis des letzten Levels
var modus := "karte"              # karte, start, bilanz
var wahl := 1
var roll := 0.0                   # Mitte des Bildes in Leveln
var ziel := 0.0
var schwung := 0.0
var welten := {}
var held: Figure
var held_n := 1
var huepf := -1.0
var uhr := 0.0
var _finger := -1
var _y0 := 0.0
var _r0 := 0.0
var _weit := 0.0
var _punkt := Vector2.ZERO

static func platz(n: int) -> Vector3: return Vector3(sin(n * .82) * 3.0, 0, -(n - 1) * S)
func _ready() -> void:
	Kasse.lade(); aufbau(hud, Color(["174f47", "3a2a4a", "1f3a5c"][Kasse.linie]), Color("ffeccb"), Color(1, .99, .97)); hud.k = self; Kit.material().set_shader_parameter("g_shade", null); cam.fov = 26; cam.near = 4; cam.far = 260; (tilt.material as ShaderMaterial).set_shader_parameter("power", .7)
	var h := Bude.huette_node(); h.scale = Vector3.ONE * .42; h.position = Vector3(1.2, .1, 6.6); add_child(h); held = Figure.make(Kasse.held()); held.scale = Vector3.ONE * 1.15; add_child(held)
	held_n = Kasse.hoch; if bilanz.size() and bilanz.n > 0: held_n = bilanz.n; modus = "bilanz"
	wahl = held_n; roll = held_n - 1 + 1.2; ziel = roll; held.position = platz(held_n) + Vector3(0, .42, 0); held.face = .2; Sfx.song("bude"); _bild(9); _welten()

# ---------- Welten ----------
## Jede Linie beginnt auf einem anderen Tisch
static func tisch(w: int) -> int: return (w + [0, 1, 4][Kasse.linie]) % 6
func linie(l: int) -> void:
	if l == Kasse.linie: return
	Sfx.play("deckel"); Kasse.waehle(l); Kasse.sichere(); tausche(func() -> Node: return Karte.new())
static func _chip(k: Kit, art: String) -> void:
	var c: Array = {"fertig": [City.TEAL, City.MUST], "jetzt": [City.MUST, City.CREAM], "zu": ["b9b2a2", "d5cdbb"], "flucht": [City.RED, City.CREAM], "meister": ["5b3a63", "ffc53a"]}[art]; var r := 1.5 if art == "meister" else 1.12; k.cyl(Vector3.ZERO, r + .16, .22, Kit.col(c[1], .7), 28, Basis.IDENTITY, .07); k.cyl(Vector3(0, .2, 0), r, .2, Kit.col(c[0], .6), 28, Basis.IDENTITY, .07)
	if art == "meister": for i in 10: k.ball(Vector3(cos(i * TAU / 10) * (r + .12), .24, sin(i * TAU / 10) * (r + .12)), Vector3.ONE * .15, Kit.col("ffd76a", .9), 8)
## Kleines Haus neben dem Level: Farbe und Wappen verraten, was einen erwartet
static func _mini(k: Kit, t: String) -> void:
	var th: Dictionary = OrtLevel.THEMEN[t]; k.box(Vector3(0, .62, 0), Vector3(1.9, 1.24, 1.5), Kit.col(th.wand, .25), .1, 2); k.box(Vector3(0, 1.3, 0), Vector3(2.1, .22, 1.7), Kit.col(City.CREAM, .4), .08, 1); k.box(Vector3(0, 1.5, 0), Vector3(1.8, .3, 1.4), Kit.col(th.dach, .35), .1, 2); k.box(Vector3(.38, .42, .77), Vector3(.42, .84, .06), Kit.col(th.schild, .5), .04, 1)
	for x: float in [-.62, -.12]: k.box(Vector3(x, .72, .76), Vector3(.36, .42, .06), Kit.col("35607a", .9), .03, 1)
	k.tf = Transform3D(Basis(Vector3.UP, .2), Vector3(0, 1.62, 0)); OrtLevel._wappen(k, th.wappen); k.tf = Transform3D.IDENTITY
func _welten() -> void:
	var w := int(roll) / 10
	for i in range(maxi(0, w - 1), w + 3): if not welten.has(i): welten[i] = _welt(i); add_child(welten[i]); if uhr > .1: break
	for i: int in welten.keys(): if absi(i - w) > 3: welten[i].queue_free(); welten.erase(i)
## Zeichen auf dem Häuschen: Besuchertag, großer Coup, Razzia
static func _schild(h: Node3D, art: String) -> void:
	var n := Kit.stueck(Kit.lager("schild_" + art, func(k: Kit) -> void:
		match art:
			"hand": for i in 3: k.ball(Vector3(-.6 + i * .6, .34, 1.15), Vector3(.2, .34, .2), Kit.col(["dc4a3a", "f0aa28", "3f77c4"][i], .3), 10); k.ball(Vector3(-.6 + i * .6, .8, 1.15), Vector3(.17, .18, .17), Kit.col("f0b48f", .3), 10)
			"krone": k.lathe(Vector3(0, 2.9, 0), [[.5, 0], [.55, .1], [.6, .5], [.5, .48], [.45, .06]], Kit.col("ffc53a", .92), 14); for i in 6: k.lathe(Basis(Vector3.UP, i * TAU / 6) * Vector3(.54, 0, 0) + Vector3(0, 3.36, 0), [[.15, 0], [0, .4]], Kit.col("ffc53a", .92), 6)
			"marke": for i in 5: k.box(Vector3(0, 3.0, 0) + Basis(Vector3.BACK, i * TAU / 5) * Vector3(0, .34, 0), Vector3(.42, .62, .16), Kit.col("ffc53a", .92), .05, 1, Basis(Vector3.BACK, i * TAU / 5), Vector2(.2, 1)); k.cyl(Vector3(0, 3.0, .06), .24, .08, Kit.col("3f77c4", .7), 14, Basis(Vector3.RIGHT, PI / 2))
		)); h.add_child(n)
func _welt(w: int) -> Node3D:
	var o := Node3D.new(); var e: Dictionary = Fahrt.WELT[tisch(w)]; var r := RandomNumberGenerator.new(); r.seed = w * 77 + 5; var z0 := -w * 10 * S + S / 2; var pm := PlaneMesh.new(); pm.size = Vector2(130, 10 * S if w else 10 * S + 60); var b := MeshInstance3D.new(); b.mesh = pm; b.position = Vector3(0, -.02, z0 - 5 * S + (30 if w == 0 else 0)); b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/tisch.gdshader"); for n: String in ["a", "b"]: m.set_shader_parameter(n, Color(e[n]))
	m.set_shader_parameter("art", e.art); m.set_shader_parameter("g_day", Kit.material().get_shader_parameter("g_day")); b.material_override = m; o.add_child(b)
	# Kante zur nächsten Welt: ein Lineal quer über den Tisch
	var k := Kit.new()
	if w > 0:
		k.box(Vector3(0, .1, z0), Vector3(60, .2, 1.3), Kit.col("f0c766", .6), .06, 1); for i in 60: k.box(Vector3(-29.5 + i, .21, z0 + (.42 if i % 5 else .3)), Vector3(.06, .02, .36 if i % 5 else .6), Kit.col("6b4a1c", .3), .005)
	# Weg aus Knöpfen
	for i in 10:
		var n := w * 10 + i + 1; var a := platz(n); var z := platz(n + 1)
		for q in 5: var v := a.lerp(z, (q + 1) / 6.0); k.cyl(Vector3(v.x, .0, v.z), .26, .13, Kit.col(City.MUST if n < Kasse.hoch else "efe6d2", .5), 12, Basis.IDENTITY, .04)
	o.add_child(k.node())
	for i in 10:
		var n := w * 10 + i + 1; var p := Levels.plan(n); var v := platz(n); var auf := n <= Kasse.hoch; var art := "jetzt" if n == Kasse.hoch else "zu" if not auf else "meister" if (n % 10) == 0 else "flucht" if (n % 10) == 5 else "fertig"
		var c := Kit.stueck(Kit.lager("chip_" + art, _chip.bind(art))); c.position = v; if n % 10 == 0 and art != "meister": c.scale = Vector3(1.3, 1, 1.3)
		o.add_child(c); if n == Kasse.hoch: c.name = "Jetzt"
		var s := 1.0 if v.x >= 0 else -1.0; var h: Node3D
		match str(p.art):
			"bruch", "wache", "besuch", "coup", "razzia": h = Kit.stueck(Kit.lager("mini_" + str(p.thema), _mini.bind(p.thema))); h.scale = Vector3.ONE * .95
			"flucht": h = Car.make("e8574a", "flucht"); (h as Car).gelenkt = true; h.scale = Vector3.ONE * .7; h.rotation.y = .5
			"jagd": h = Streife.gaunerwagen(p.trupps[0]); h.scale = Vector3.ONE * (.62 if p.trupps[0] != "roller" else .8); h.rotation.y = .5
			"boss": h = Streife.gaunerwagen("boss", p.boss); h.scale = Vector3.ONE * .5; h.rotation.y = .5
			_: h = Kit.stueck(Kit.lager("meister_%d" % p.ort, func(q: Kit) -> void: q.cyl(Vector3.ZERO, 1.0, .3, Kit.col(City.CREAM, .4), 22); q.cyl(Vector3(0, .3, 0), .8, .14, Kit.col(City.MUST, .8), 22))); var t := Pinguin.stueck() if p.ort == 5 else Beute.stueck(["stein", "nase", "klo", "rezept", "gold"][p.ort]); t.position.y = .44; t.scale = Vector3.ONE * 2.0; h.add_child(t)
		if p.art in ["besuch", "coup", "razzia"]: _schild(h, {"besuch": "hand", "coup": "krone", "razzia": "marke"}[p.art])
		h.position = v + Vector3(s * 2.45, 0, -.35); if h.rotation.y == 0: h.rotation.y = -s * .22
		o.add_child(h)
	# Riesenkram am Rand
	for i in 9:
		for s: float in [-1, 1]:
			if r.randf() < .25: continue
			var n: String = (e.rand as Array)[r.randi() % (e.rand as Array).size()]; var q := Kit.stueck(Kram.netz(n)); q.position = Vector3(s * r.randf_range(9.5, 15), 0, z0 - (i + .5) * 1.11 * S); q.rotation.y = r.randf() * TAU; q.scale = Vector3.ONE * r.randf_range(.75, 1.15); if w == 0 and i == 0: q.position.x *= 1.3
			o.add_child(q)
	return o

# ---------- Eingabe ----------
func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_ENTER, KEY_SPACE: if uhr > .8: hud.druck({"karte": "spielen", "start": "los", "bilanz": "weiter"}[modus])
			KEY_ESCAPE: zu()
			KEY_UP: ziel += 2
			KEY_DOWN: ziel -= 2
			KEY_M: Sfx.toggle()
	elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and modus == "karte": ziel += 1.2 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -1.2
	elif e is InputEventScreenTouch:
		if e.pressed:
			var n := hud.hat(e.position); if n != "": hud.druck(n); return
			if modus == "karte": _finger = e.index; _y0 = e.position.y; _r0 = roll; _weit = 0; schwung = 0; ziel = roll; _punkt = e.position
		elif e.index == _finger:
			_finger = -1; ziel = roll + schwung * 9; if _weit < 12: var n := hud.level_bei(e.position); if n > 0: oeffne(n)
	elif e is InputEventScreenDrag and e.index == _finger:
		var q: float = (e.position.y - _y0) / get_viewport().get_visible_rect().size.y; _weit = maxf(_weit, e.position.distance_to(_punkt)); var neu: float = _r0 + q * _sicht(); schwung = lerpf(schwung, neu - roll, .5); roll = neu; ziel = roll
func _sicht() -> float: return 8.4 if get_viewport().get_visible_rect().size.aspect() < 1 else 5.4
func oeffne(n: int) -> void:
	if n > Kasse.hoch: Sfx.play("klick", 0, .5); hud.say("Erst Level %d schaffen!" % Kasse.hoch, 1.8); return
	wahl = n; modus = "start"; hud.auf = 0; Sfx.play("deckel", -2); ziel = n - 1 + 1.0
func zu() -> void: modus = "karte"; hud.auf = 0; Sfx.play("klick")
func los(n: int) -> void: Sfx.play("deckel"); tausche(func() -> Node: return Game.neu(n))
func bude() -> void: Sfx.play("klick"); tausche(func() -> Node: return Bude.new())
## Nach dem Sieg hüpft der Held aufs nächste Feld, dann geht das nächste Level auf
func weiter() -> void:
	modus = "karte"; hud.auf = 0
	if bilanz.heil and held_n < Kasse.hoch: huepf = 0; Sfx.play("boing", -2)
	else: oeffne(mini(int(bilanz.n) + 1, Kasse.hoch) if bilanz.heil else int(bilanz.n))

func _process(dt: float) -> void:
	dt = grund(dt); uhr += dt; if uhr > .8: Sfx.vorbauen()
	ziel = clampf(ziel, -.4, Kasse.hoch + 14.0); if _finger < 0: roll = lerpf(roll, ziel, 1 - exp(-5 * dt)); schwung = 0
	_welten()
	if huepf >= 0:
		huepf += dt / .75; var a := platz(held_n); var b := platz(held_n + 1); held.position = a.lerp(b, minf(1, huepf)) + Vector3(0, .42 + sin(minf(1, huepf) * PI) * 2.2, 0); held.rolle = minf(1, huepf); held.face = atan2(b.x - a.x, b.z - a.z); ziel = held_n + 1.2
		if huepf >= 1: huepf = -1; held.rolle = -1; held_n += 1; Sfx.play("plopp", 0, .8); puff(held.position, 5); oeffne(held_n)
	else: held.position.y = .42 + absf(sin(t * 2.6)) * .16; held.face = lerpf(held.face, .2, 1 - exp(-3 * dt))
	if bilanz.size() and modus == "bilanz" and bilanz.heil and int(uhr * 5) != int((uhr - dt) * 5) and uhr > 1.2 and uhr < 3.4: geld(held.position + Vector3(randf_range(-3, 3), 1, randf_range(-3, 1)), 2, 6)
	_bild(dt)
func _bild(dt: float) -> void:
	var hoch := get_viewport().get_visible_rect().size.aspect() < 1; var q := Basis(Vector3.RIGHT, -.92 if hoch else -.82); var z := Vector3(0 if hoch or modus == "karte" else 5.0, 0, -roll * S) + q * Vector3(0, 0, 66.0 if hoch else 40.0); cam.basis = q; cam.position = z if dt > 1 else Vector3(lerpf(cam.position.x, z.x, 1 - exp(-4 * dt)), z.y, z.z); sun.directional_shadow_max_distance = 105 if hoch else 70

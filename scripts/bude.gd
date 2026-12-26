class_name Bude
extends Buehne
## Zuhause: die krumme Hütte auf dem Basteltisch. Hier landet die Beute, hier wird ausgebaut, hier sucht man den nächsten Bruch aus
var hud := BudeHud.new()
var bilanz := {}                  # Ergebnis der letzten Flucht
var modus := "wahl"               # wahl, ausbau, bilanz
var teile := {}                   # Ausbau -> Knoten
var held: Figure
var rudi: Node3D
var wagen: Car
var uhr := 0.0
var zug := 0.0
var schau := Vector3(0, 1.5, 0)
var _nah := 0.0
var _regen := 0
var _wort := 0.0
const HELD_WEG := [Vector3(2.6, 0, 3.6), Vector3(-2.2, 0, 4.2), Vector3(-4.6, 0, 1.8), Vector3(1.0, 0, 4.6)]
var _hi := 0

## Die nackte Hütte: krumm, geflickt, aber gemütlich
static func huette(k: Kit) -> void:
	var a := Kit.col("d9a066", .15); var b := Kit.col("b5793f", .15); var cr := Kit.col(City.CREAM, .3); var tl := Kit.col(City.TEAL, .4); var s := Basis(Vector3.BACK, .045)
	k.box(Vector3(0, 1.35, 0), Vector3(4.6, 2.7, 3.6), a, .14, 2, s)
	for i in 9: k.box(Vector3(-2.05 + i * .51, 1.32, 1.84), Vector3(.46, 2.5 + sin(i * 2.1) * .14, .1), Kit.col(["c98a4e", "d9a066", "b5793f"][i * 5 % 3], .15), .04, 1, Basis(Vector3.BACK, sin(i * 1.7) * .035))
	# Dach aus zwei schiefen Platten mit Flicken
	k.box(Vector3(-1.25, 3.25, 0), Vector3(3.3, .22, 4.5), Kit.col(City.RED, .3), .08, 2, Basis(Vector3.BACK, .62)); k.box(Vector3(1.35, 3.2, 0), Vector3(3.2, .22, 4.5), Kit.col("c23f30", .3), .08, 2, Basis(Vector3.BACK, -.56)); k.box(Vector3(.06, 4.12, 0), Vector3(.5, .3, 4.7), cr, .12, 2)
	k.box(Vector3(1.6, 3.2, 1.0), Vector3(1.1, .1, 1.0), Kit.col(City.MUST, .3), .04, 1, Basis(Vector3.BACK, -.56) * Basis(Vector3.UP, .3)); k.box(Vector3(-1.5, 3.25, -.6), Vector3(1.0, .1, 1.2), tl, .04, 1, Basis(Vector3.BACK, .62) * Basis(Vector3.UP, -.25))
	k.box(Vector3(0, 3.0, 1.72), Vector3(2.9, 1.3, .12), b, .05, 1, s, Vector2(.1, 1))
	# Tür, Fenster, krummes Schild, Schornstein
	k.box(Vector3(.9, 1.1, 1.93), Vector3(1.15, 2.1, .14), tl, .08, 2, Basis(Vector3.BACK, -.05)); k.ball(Vector3(.52, 1.1, 2.04), Vector3.ONE * .09, Kit.col(City.MUST, .9), 8); k.box(Vector3(.9, 1.6, 2.0), Vector3(.5, .5, .08), Kit.col("ffe6a8", 1.0), .04, 1, Basis(Vector3.BACK, -.05))
	k.box(Vector3(-1.05, 1.55, 1.93), Vector3(1.4, 1.2, .12), cr, .05, 1, Basis(Vector3.BACK, .07)); k.box(Vector3(-1.05, 1.55, 1.97), Vector3(1.14, .94, .1), Kit.col("ffd98a", 1.0), .03, 1, Basis(Vector3.BACK, .07)); k.box(Vector3(-1.05, 1.55, 2.02), Vector3(.08, .98, .08), cr, .02, 1, Basis(Vector3.BACK, .07)); k.box(Vector3(-1.05, 1.55, 2.02), Vector3(1.18, .08, .08), cr, .02, 1, Basis(Vector3.BACK, .07)); for x: float in [-.35, .3]: k.box(Vector3(-1.05 + x, 1.3 + x * .3, 2.06), Vector3(1.5, .17, .06), b, .03, 1, Basis(Vector3.BACK, .5 + x * 2.4))
	k.box(Vector3(-1.4, 4.1, -1.2), Vector3(.7, 1.6, .7), Kit.col("a84b3b", .2), .06, 1, Basis(Vector3.BACK, .09)); k.box(Vector3(-1.46, 4.9, -1.2), Vector3(.9, .18, .9), Kit.col("8796a8", .5), .05, 1, Basis(Vector3.BACK, .2))
	for x: float in [-2.6, 2.7]: k.box(Vector3(x, 1.0, .9), Vector3(.18, 2.4, .18), b, .05, 1, Basis(Vector3.BACK, -signf(x) * .3))
static func platz(k: Kit) -> void:
	k.box(Vector3(0, -.45, .8), Vector3(25, .9, 17), Kit.col("c9a878", .15), .4, 3); k.box(Vector3(0, .0, .8), Vector3(24.6, .08, 16.6), Kit.col("9ac47a", .1), .04); k.box(Vector3(1.2, .03, 5.6), Vector3(5.5, .06, 4.6), Kit.col("e2cda0", .1), .03, 1); k.box(Vector3(6.6, .035, 5.4), Vector3(9, .06, 3.4), Kit.col("d9c396", .1), .03, 1)
	for i in 15: k.box(Vector3(-11.6 + i * 1.6 + (.4 if i == 6 else 0.0), .5, -6.8), Vector3(1.35, .9 + sin(i * 3.1) * .2, .14), Kit.col(["c98a4e", "b5793f", "d9a066"][i % 3], .15), .05, 1, Basis(Vector3.BACK, sin(i * 2.3) * .06))
	for e: Array in [[-10.6, -4.8, 1.3], [10.8, -5.0, 1.5], [-11, 5.4, 1.0]]: var p := Vector3(e[0], 0, e[1]); var q: float = e[2]; k.lathe(p, [[.22 * q, 0], [.14 * q, 1.5 * q]], Kit.col("a87a48", .15), 8); k.ball(p + Vector3(0, 2.0, 0) * q, Vector3(1.0, .9, 1.0) * q, Kit.col("4fa566", .15), 13); k.ball(p + Vector3(.45, 2.6, .1) * q, Vector3(.65, .6, .65) * q, Kit.col("3d8f57", .15), 11)
	# Gerümpel: Reifen, Fass, Briefkasten
	k.lathe(Vector3(3.6, .16, 2.6), [[.3, -.16], [.56, -.16], [.62, 0], [.56, .16], [.3, .16], [.3, -.16]], Kit.col(City.INK, .3), 16); k.lathe(Vector3(3.9, .48, 2.5), [[.3, -.16], [.56, -.16], [.62, 0], [.56, .16], [.3, .16], [.3, -.16]], Kit.col("39424f", .3), 16)
	k.cyl(Vector3(-3.3, 0, 2.0), .45, 1.15, Kit.col("3f77c4", .5), 14); k.lathe(Vector3(-1.9, 0, 6.6), [[.06, 0], [.06, 1.1]], Kit.col(City.WOOD), 7); k.box(Vector3(-1.9, 1.3, 6.6), Vector3(.5, .46, .8), Kit.col(City.RED, .5), .16, 3)
static func huette_node() -> Node3D:
	var n := Node3D.new(); n.add_child(Kit.stueck(Kit.lager("bude_platz", platz))); n.add_child(Kit.stueck(Kit.lager("bude_huette", huette)))
	for i: String in Kasse.teile: n.add_child(ausbau(i))
	return n

## Jeder Ausbau ist ein Stück zum Anschauen
static func ausbau(i: String) -> Node3D: var n := Kit.stueck(Kit.lager("ausbau_" + i, _teil.bind(i))); n.name = i; return n
static func _teil(k: Kit, i: String) -> void:
	var gd := Kit.col("ffc53a", .92); var cr := Kit.col(City.CREAM, .4); var hz := Kit.col(City.WOOD, .2); var rt := Kit.col(City.RED, .6); var tl := Kit.col(City.TEAL, .5); var st := Kit.col("a9b6c4", .85)
	match i:
		"schuhe":
			# Riesenturnschuh auf dem Dach
			var b := Basis(Vector3.UP, .5); k.tf = Transform3D(b, Vector3(1.7, 3.75, -.7)); k.box(Vector3(0, .12, 0), Vector3(2.5, .28, 1.0), cr, .12, 2); k.box(Vector3(-.5, .62, 0), Vector3(1.3, .9, .86), rt, .26, 3); k.ball(Vector3(.62, .44, 0), Vector3(.7, .38, .44), rt, 14); k.ball(Vector3(1.0, .36, 0), Vector3(.34, .26, .4), cr, 12); for q in 3: k.box(Vector3(.1 + q * .2, .82 - q * .1, 0), Vector3(.07, .06, .6), cr, .02)
			k.box(Vector3(-.4, .6, .44), Vector3(.8, .14, .04), Kit.col(City.MUST, .7), .02, 1, Basis(Vector3.BACK, .5)); k.tf = Transform3D.IDENTITY
		"sack":
			# Wäscheleine voller Beutesäcke
			for x: float in [-8.6, -4.4]: k.lathe(Vector3(x, 0, 3.6), [[.09, 0], [.07, 2.7]], hz, 8); k.box(Vector3(x, 2.6, 3.6), Vector3(.12, .12, 1.0), hz, .04)
			k.box(Vector3(-6.5, 2.6, 3.6), Vector3(4.2, .035, .035), cr, .01); for q in 4: k.lathe(Vector3(-7.9 + q * .95, 1.55 - (q % 2) * .12, 3.6), [[0, 0], [.3, .05], [.38, .3], [.3, .6], [.1, .82], [.16, 1.0], [0, 1.0]], Kit.col(["cda96d", "e0bd80"][q % 2], .15), 12); k.cyl(Vector3(-7.9 + q * .95, 1.85 - (q % 2) * .12, 3.9), .13, .05, tl, 10, Basis(Vector3.RIGHT, PI / 2))
		"seife":
			# Badewanne auf Stelzen, es schäumt
			for e: Vector2 in [Vector2(-1, -.5), Vector2(1, -.5), Vector2(-1, .5), Vector2(1, .5)]: k.box(Vector3(-4.6 + e.x, .7, -1.8 + e.y), Vector3(.16, 1.4, .16), hz, .04)
			k.box(Vector3(-4.6, 1.42, -1.8), Vector3(2.9, .14, 1.7), hz, .04, 1); k.box(Vector3(-4.6, 1.95, -1.8), Vector3(2.5, .95, 1.4), Kit.col("ffffff", .85), .42, 4, Basis.IDENTITY, Vector2(1.12, 1.15)); for q in 14: k.ball(Vector3(-4.6 + cos(q * 2.4) * .28 * sqrt(q), 2.45 + (q % 4) * .16, -1.8 + sin(q * 2.4) * .15 * sqrt(q)), Vector3.ONE * (.2 + .06 * (q % 3)), Kit.col("eefaff", .9), 8)
			k.lathe(Vector3(-5.9, 2.3, -1.8), [[.06, 0], [.06, .8]], gd, 8); k.box(Vector3(-5.66, 3.08, -1.8), Vector3(.6, .12, .12), gd, .05, 1)
		"rakete":
			# Raketen fürs Auto in der Garage
			k.box(Vector3(9.6, .1, 1.4), Vector3(3.4, .2, 3.0), Kit.col("8796a8", .3), .06, 1); for q in 2: k.tf = Transform3D(Basis(Vector3.BACK, -.12 + q * .2), Vector3(8.8 + q * 1.5, .2, 1.2)); k.lathe(Vector3.ZERO, [[.3, 0], [.42, .3], [.42, 2.2], [.3, 2.9], [0, 3.5]], [rt, tl][q], 16); k.lathe(Vector3.ZERO, [[.43, 1.0], [.44, 1.06], [.44, 1.3], [.43, 1.36]], cr, 16); k.ball(Vector3(0, 2.1, .4), Vector3(.18, .18, .06), Kit.col("35607a", .95), 10); for z in 3: var f := Basis(Vector3.UP, z * TAU / 3); k.box(f * Vector3(.55, .35, 0), Vector3(.45, .7, .08), gd, .03, 1, f, Vector2(.4, 1))
			k.tf = Transform3D.IDENTITY
		"feder":
			# Sprungfeder mit Sprungbrett neben dem Haus
			for q in 7: k.lathe(Vector3(4.6, .1 + q * .26, -2.6), [[.62, -.05], [.74, 0], [.62, .05]], st, 18, Basis(Vector3.RIGHT, .08 * (1 if q % 2 else -1)))
			k.cyl(Vector3(4.6, 1.95, -2.6), 1.1, .24, rt, 24, Basis.IDENTITY, .08); k.cyl(Vector3(4.6, 2.18, -2.6), .6, .03, cr, 20); k.cyl(Vector3(4.6, 0, -2.6), .95, .12, Kit.col(City.INK, .4), 20)
		"rudi":
			# Baumhaus für den Waschbären
			k.lathe(Vector3(-8.4, 0, -3.2), [[.6, 0], [.4, .8], [.36, 3.0]], Kit.col("8a5f3f", .15), 10); k.box(Vector3(-8.4, 3.0, -3.2), Vector3(2.8, .18, 2.4), hz, .06, 1); k.box(Vector3(-8.4, 3.85, -3.3), Vector3(1.9, 1.6, 1.6), Kit.col("e0a45c", .2), .1, 2); k.box(Vector3(-8.4, 5.0, -3.3), Vector3(2.5, .9, 2.2), tl, .12, 2, Basis.IDENTITY, Vector2(.1, 1)); k.cyl(Vector3(-8.4, 3.75, -2.55), .42, .14, Kit.col(City.INK, .3), 14, Basis(Vector3.RIGHT, PI / 2))
			for q in 6: k.box(Vector3(-7.2, .3 + q * .5, -2.1), Vector3(.7, .1, .12), hz, .03)
			for q: float in [-.35, .35]: k.box(Vector3(-7.2 + q, 1.6, -2.1), Vector3(.09, 3.2, .09), hz, .03)
			for e: Vector3 in [Vector3(-9.4, 5.6, -3.8), Vector3(-7.4, 5.9, -4.0), Vector3(-8.4, 6.4, -4.2)]: k.ball(e, Vector3(1.2, 1.0, 1.1), Kit.col("4fa566", .15), 12)
		"garten":
			# Gewächshaus
			k.box(Vector3(7.8, .16, -3.6), Vector3(3.6, .32, 3.0), Kit.col("a84b3b", .2), .06, 1); k.box(Vector3(7.8, 1.2, -3.6), Vector3(3.3, 1.9, 2.7), Kit.col("c9ecef", .97), .1, 2); k.box(Vector3(7.8, 2.6, -3.6), Vector3(3.5, 1.0, 2.9), Kit.col("b5e2e6", .97), .08, 1, Basis.IDENTITY, Vector2(.1, 1)); for x: float in [-1.66, -.55, .55, 1.66]: k.box(Vector3(7.8 + x, 1.2, -2.24), Vector3(.1, 2.0, .1), cr, .02)
			for q in 3: k.lathe(Vector3(6.7 + q * 1.1, 0, -1.4), [[.24, 0], [.36, .5], [.4, .52], [.4, .64], [.3, .64]], Kit.col("c8694a", .3), 12); for z in 4: k.ball(Vector3(6.7 + q * 1.1 + cos(z * 1.6) * .16, .85 + (z % 2) * .2, -1.4 + sin(z * 1.6) * .16), Vector3(.2, .26, .18), Kit.col(["4fa566", "3d8f57"][z % 2], .2), 8)
		"magnet":
			# Riesenmagnet am Kran
			k.box(Vector3(-2.9, 3.4, -2.9), Vector3(.34, 6.8, .34), Kit.col(City.MUST, .5), .06, 1); k.box(Vector3(-1.1, 6.6, -2.9), Vector3(4.4, .3, .3), Kit.col(City.MUST, .5), .06, 1); k.box(Vector3(.6, 6.0, -2.9), Vector3(.06, 1.1, .06), Kit.col(City.INK, .4), .02)
			for q in 9: var w := PI * q / 8; k.ball(Vector3(.6 + cos(w) * .75, 4.75 + sin(w) * .75, -2.9), Vector3(.3, .3, .3), rt, 10)
			for x: float in [-.75, .75]: k.box(Vector3(.6 + x, 4.45, -2.9), Vector3(.56, .7, .56), rt, .08, 1); k.box(Vector3(.6 + x, 4.05, -2.9), Vector3(.58, .36, .58), st, .06, 1)
		"palast":
			# Goldener Turm mit Zwiebelkuppel
			k.cyl(Vector3(2.9, 0, -4.6), 1.5, 6.4, Kit.col("fff0c9", .5), 22, Basis.IDENTITY, .1); for y: float in [.2, 2.2, 4.2, 6.2]: k.lathe(Vector3(2.9, y, -4.6), [[1.5, 0], [1.68, .08], [1.68, .26], [1.5, .34]], gd, 22)
			k.lathe(Vector3(2.9, 6.5, -4.6), [[1.4, 0], [1.9, .7], [1.85, 1.4], [1.1, 2.2], [.3, 2.9], [.14, 3.6], [0, 4.1]], gd, 24); k.ball(Vector3(2.9, 10.6, -4.6), Vector3.ONE * .26, rt, 12)
			for q in 3: k.box(Vector3(2.9, 1.5 + q * 2.0, -3.14), Vector3(.7, 1.0, .12), Kit.col("ffd98a", 1.0), .05, 1)
			k.lathe(Vector3(0, 4.3, .2), [[.5, 0], [.55, .1], [.6, .5], [.5, .48], [.45, .06]], gd, 16); for q in 6: k.lathe(Basis(Vector3.UP, q * TAU / 6) * Vector3(.55, 0, 0) + Vector3(0, 4.76, .2), [[.16, 0], [0, .42]], gd, 6)

func _ready() -> void:
	Kasse.lade(); aufbau(hud, Color("174f47"), Color("ffe9c4"), Color(1, .98, .95)); hud.h = self; Kit.material().set_shader_parameter("g_shade", null); cam.fov = 26; cam.near = 4
	var mp := PlaneMesh.new(); mp.size = Vector2(170, 130); var mt := MeshInstance3D.new(); mt.mesh = mp; mt.position = Vector3(0, -.92, 0); var mm := ShaderMaterial.new(); mm.shader = load("res://shaders/tisch.gdshader"); mm.set_shader_parameter("a", Color("1c6a5e")); mm.set_shader_parameter("b", Color("9edbc2")); mt.material_override = mm; mt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mt)
	for e: Array in [["klebeband", -19, -7, .8], ["stift2", 19, -9, .5], ["schere", 20, 9, -.5], ["kleber", -17, 7, 0.0]]: var q := Kit.stueck(Kram.netz(e[0])); q.position = Vector3(e[1], -.9, e[2]); q.rotation.y = e[3]; add_child(q)
	add_child(Kit.stueck(Kit.lager("bude_platz", platz))); add_child(Kit.stueck(Kit.lager("bude_huette", huette)))
	for i: String in Kasse.teile: teile[i] = ausbau(i); add_child(teile[i])
	_troph(); held = Figure.make(Game.HERO); held.position = HELD_WEG[0]; add_child(held); wagen = Car.make("e8574a", "flucht"); wagen.set_process(false); wagen.position = Vector3(6.8, .06, 5.4); wagen.rotation.y = PI + .1; add_child(wagen)
	if Kasse.hat("rudi"): _rudi()
	modus = "bilanz" if bilanz.size() else "wahl"; if bilanz.size() and not test(): wagen.position.x = 26; zug = 1.0; _regen = clampi(int(bilanz.summe) / 1500, 6, 40)
	Sfx.song("bude"); _bild(9)
## Was man schon heimgebracht hat, steht im Garten
func _troph() -> void:
	var p := [Vector3(-3.0, 0, 6.2), Vector3(-4.6, 0, 6.6), Vector3(-6.2, 0, 6.2), Vector3(-7.8, 0, 6.6), Vector3(-9.2, 0, 6.0), Vector3(-10.4, 0, 3.0)]
	for i in Game.ORTE.size():
		if Kasse.best.get(i, [0, 0])[0] < 1: continue
		var q := Kit.stueck(Kit.lager("sockel", func(k: Kit) -> void: k.cyl(Vector3.ZERO, .62, .3, Kit.col(City.CREAM, .4), 16); k.cyl(Vector3(0, .3, 0), .5, .1, Kit.col(City.MUST, .8), 16))); q.position = p[i]; add_child(q); var n: Node3D
		n = Pinguin.stueck() if i == 5 else Beute.stueck(["stein", "nase", "klo", "rezept", "gold", ""][i]); n.position = p[i] + Vector3(0, .4, 0); n.rotation.y = .4; add_child(n)
func _rudi() -> void: rudi = Kit.stueck(Kit.lager("rudi", Rudi.form)); rudi.position = Vector3(-.6, 0, 5.4); rudi.scale = Vector3.ONE * 1.25; add_child(rudi)

func kaufe(n: String) -> void:
	if not Kasse.kaufe(n):
		Sfx.play("klick", 0, .5); hud.wackel = n; hud.wt = .4; if not Kasse.hat(n): hud.say("Dafür fehlen noch %s." % Malen.euro(Kasse.AUSBAU[n][1] - Kasse.geld), 2.4)
	else:
		var q := ausbau(n); add_child(q); teile[n] = q; q.scale = Vector3.ONE * .01; var tw := create_tween(); tw.tween_property(q, "scale", Vector3.ONE, .55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); Sfx.play("kasse", 3); Sfx.play("wand", -2); Sfx.play("boing", -4, 1.2); shake = .5; zittern(40)
		var m: Vector3 = {"schuhe": Vector3(1.7, 4, 0), "sack": Vector3(-6.5, 1.5, 3.6), "seife": Vector3(-4.6, 2, -1.8), "rakete": Vector3(9.4, 1, 1.4), "feder": Vector3(4.6, 1.5, -2.6), "rudi": Vector3(-8.4, 3, -3.2), "garten": Vector3(7.8, 1.5, -3.6), "magnet": Vector3(.6, 5, -2.9), "palast": Vector3(2.9, 4, -4.6)}[n]; puff(m, 10, 1.7); geld(m, 8, 6); hud.say(Kasse.AUSBAU[n][3], 3.2); hud.pop(m + Vector3(0, 2, 0), Kasse.AUSBAU[n][0] + "!"); schau = m
		if n == "rudi": _rudi()
		if n == "palast": Sfx.play("sieg"); for i in 5: geld(m + Vector3(0, i, 0), 8, 8)
func geh(m: String) -> void: modus = m; Sfx.play("klick"); schau = Vector3(0, 1.5, 0); hud.auf = 0

func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		if modus == "bilanz":
			if uhr > 1.0: geh("wahl")
		elif e.physical_keycode >= KEY_1 and e.physical_keycode < KEY_1 + Game.ORTE.size() and modus == "wahl": los(e.physical_keycode - KEY_1)
		elif e.physical_keycode == KEY_ESCAPE: geh("wahl")
		elif e.physical_keycode == KEY_M: Sfx.toggle()
	elif e is InputEventScreenTouch and e.pressed: var n := hud.hat(e.position); if n != "": hud.druck(n)
func los(i: int) -> void: Sfx.play("deckel"); tausche(func() -> Node: return Game.neu(i))

func _process(dt: float) -> void:
	dt = grund(dt); uhr += dt; if uhr > .6: Sfx.vorbauen()
	# Der Held schlurft durch den Garten, Rudi hüpft
	var z: Vector3 = HELD_WEG[_hi]; var d := z - held.position; d.y = 0
	if d.length() < .1:
		_nah += dt; held.speed = 0; held.face = .3; if _nah > 2.5: _nah = 0; _hi = (_hi + 1) % HELD_WEG.size()
	else: held.position += d.normalized() * minf(d.length(), 1.3 * dt); held.speed = 1.3; held.face = atan2(d.x, d.z)
	if rudi: rudi.position.y = absf(sin(t * 3)) * .25; rudi.rotation.y = .5 + sin(t * .7) * .6
	if teile.has("feder"): (teile.feder as Node3D).scale.y = 1 + sin(t * 3) * .04
	for n: String in teile: if n == "schuhe": (teile[n] as Node3D).rotation.z = sin(t * 1.3) * .012
	# Heimkehr: Auto rollt in die Einfahrt, dann regnet es Geld
	if zug > 0:
		wagen.position.x = lerpf(wagen.position.x, 6.8, 1 - exp(-3.2 * dt)); for n in wagen.wheels: n.rotation.z -= dt * 8 * (wagen.position.x - 6.7)
		if wagen.position.x < 7.2 and _regen > 0: _wort -= dt; if _wort <= 0: _wort = .06; _regen -= 1; var n := wirf(muenze() if _regen % 3 else schein(), Vector3(randf_range(-4, 7), 9, randf_range(1, 7)), Vector3(randf_range(-1, 1), -4, 0), 1.4, 2.6); n.rotation = Vector3(randf(), randf(), randf()) * 6; Sfx.play("pling", -9, 1 + (_regen % 8) * .08)
	_bild(dt)
func _bild(dt: float) -> void:
	var g := get_viewport().get_visible_rect().size; var hoch := g.aspect() < 1; var m := schau if modus == "ausbau" else Vector3(0, 1.5, 0); var weit := (36.0 if modus == "ausbau" else 42.0) * (1.0 if not hoch else 1.62); var tief := (2.4 if modus == "wahl" else 1.2) if not hoch else 5.6
	var yaw := .32 + sin(t * .16) * .14; var q := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -.5); var z := Vector3(m.x * .35, 0, m.z * .2) + Vector3(0, 1.6 - tief, 0) + q * Vector3(0, 0, weit); cam.basis = q; cam.position = z if dt > 1 else cam.position.lerp(z, 1 - exp(-3.5 * dt)); cam.position += q * Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * shake * .12; sun.directional_shadow_max_distance = weit + 24

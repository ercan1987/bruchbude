class_name OrtZoo
extends City
## Zoo nach Feierabend: Pinguine laufen einem nach, Straußendame Gisela schläft auf dem Goldei, die Affen petzen
const WAND := "bfe0ea"
const HOLZ := "b98a55"
const EIS := Rect2(9.5, 2.5, 12, 8)
var affen: Array[Node3D] = []

func _init() -> void:
	haus = Rect2(9, 2, 13, 9); mitte = Vector3(15.5, 0, 6.5); wh = 2.6; pfeil = Vector3(22.2, 3, 18); auftakt = "Der Zoo ist zu. Die Pinguine wollen trotzdem raus!"; forbid = [Rect2(6.5, -.6, 31, 18.6)]
	start = Vector3(12.8, 0, 20.4); auto = Vector3(16, 0, 22); werkzeug = {"dyn": 1, "seife": 3, "ente": 2}; kappe = {WAND: "3f8fb0"}
	amb = Color(.94, .84, .95); sonne = Color("ffc79a"); himmel = Color("39345a"); stern2 = "Alle Pinguine und das Goldei"; laub = ["5a9a5a", "3f7d57"]
	tipps = ["Pinguine einfach anfassen, dann laufen sie nach.", "Weich Gisela im letzten Moment aus.", "Rechts im Zaun fehlt ein Brett."]
	runden = [[Vector3(24, 0, 13), Vector3(24, 0, 1), Vector3(24, 0, 13), Vector3(8, 0, 13)], [Vector3(36.4, 0, 12.4), Vector3(26, 0, 12.6), Vector3(21, 0, 15.8), Vector3(9, 0, 13.4), Vector3(21, 0, 15.8)]]
	wache = {"coat": "4f8a4a", "belt": "6e4a2a", "hat": "hut", "hatc": "d9c08a", "bart": "8a5a3c", "fat": 1.05, "nose": 1.5}
	pinguine = [Vector3(12, 0, 6.4), Vector3(14, 0, 8), Vector3(16.6, 0, 6.6), Vector3(18.6, 0, 8.4), Vector3(19.6, 0, 6)]
	strauss = [[Vector3(31, 0, 5.4), Rect2(26, 2.5, 10, 8.5)]]
	beute = [["ei", 31, 6.6, 15000], ["banane", 27.2, 15.2, 6000], ["sack", 24.6, 17.2, 2000], ["fisch", 11, 9.4, 3000]]

func eisig(p: Vector3) -> bool: return EIS.has_point(Vector2(p.x, p.z))
func ziel() -> String:
	if not verboten(g.me.position): return "Rein in den Zoo. Hol die Pinguine!"
	if g.pingu.any(func(x: Pinguin) -> bool: return x.state == "stand"): return "Fass die Pinguine an"
	return "Klau Gisela das Goldei" if not g.flags.has("ei") else "Weg hier!"
func genommen(l: Dictionary) -> void:
	if l.kind == "ei": g.flags["ei"] = true; for b in g.birds: b.wecke()
	if l.kind == "banane":
		Sfx.play("affe", 4); g.hud.say("Die Affen petzen!"); g.hud.ring(l.at)
		for x in g.guards: if x.position.distance_to(l.at) < 18: x.hear(l.at)
func tick(_dt: float) -> void: pfeil = Vector3(15.5, 4, 9) if verboten(g.me.position) else Vector3(22.2, 3, 18)

func _bau() -> void:
	platte("park", "e2d2b0", "b89a70", "86b866")
	k.box(Vector3(22, .002, 7.6), Vector3(43.6, .02, 21.6), Kit.col("8cc06e", .1), .02); k.box(Vector3(22.2, .006, 13.2), Vector3(30, .02, 2.4), Kit.col("e9dcb8", .15), .02); k.box(Vector3(23.9, .007, 6.6), Vector3(2.4, .02, 15), Kit.col("e9dcb8", .15), .02); k.box(Vector3(22.2, .008, 16), Vector3(2.6, .02, 5), Kit.col("e9dcb8", .15), .02)
	house(.4, -3.6, 5, .4, 4.2, "f5d58a", "b8503c"); house(39.4, -3.6, 43.6, 1, 3.8, SKY, CREAM, "flach"); house(.4, 9, 4.6, 17.6, 3.6, PINK, RED); house(39.6, 11, 43.6, 17.6, 4, MINT, TEAL)
	for x: float in [1.6, 3.6]: window(x, 2.2, 17.64, .8, 1.1)
	# Bretterzaun mit Lücke rechts und Tor vorne
	_zaun(6, -1, 37.5, false); _zaun(-.5, 6, 18.5, true); _zaun(-.5, 37.5, 8, true); _zaun(9.5, 37.5, 18.5, true); _zaun(6.5, 18, 21.25, false); _zaun(23.25, 18, 37.5, false)
	k.box(Vector3(37.9, .1, 8.8), Vector3(.24, .1, 1.4), Kit.col(HOLZ, .15), .03, 1, Basis(Vector3.UP, .5)); k.ball(Vector3(37.75, .4, 7.8), Vector3(.4, .5, .4), Kit.col("4fa566", .1), 8)
	for x: float in [21, 23.5]: k.box(Vector3(x, 1.5, 18.25), Vector3(.6, 3.0, .7), Kit.col("e98a5b", .3), .12, 2)
	k.box(Vector3(22.25, 3.2, 18.25), Vector3(4.4, 1.0, .4), Kit.col("2f7d58", .5), .16, 2); sign_text("ZOO SCHNATTER", Vector3(22.25, 3.18, 18.47), .56, Color(CREAM)); tuer("tor", Vector2(21.25, 18), Vector2(23.25, 18.5), "e0b05a", "Zootor knacken", 1.8, "", 2.0)
	k.box(Vector3(25.8, .9, 16.8), Vector3(1.5, 1.8, 1.4), Kit.col(CREAM, .3), .1, 2); k.box(Vector3(25.8, 2.1, 16.8), Vector3(2.0, .6, 1.9), Kit.col(RED, .4), .14, 2, Basis.IDENTITY, Vector2(.4, .4)); k.box(Vector3(25.02, 1.1, 16.8), Vector3(.1, .7, .9), Kit.col("35607a", .95), .03); solid(25, 16.1, 26.6, 17.5)
	_pinguinhaus(); _gehege(); _affen(); _elefant(10.4, 16)
	for e: Vector2 in [Vector2(7.6, 1), Vector2(7.8, 10.6), Vector2(36.4, 16.6), Vector2(33.4, 16.4)]: baum(e.x, e.y, .95, true, laub[0], laub[1])
	for e: Vector2 in [Vector2(19.4, 14.6), Vector2(25.4, 11.6), Vector2(22.2, .6)]: tub(e.x, e.y, "e98a5b")
	bench(17.4, 17.2, PI); for x: float in [5, 28.4, 38]: lamp(x, 20.55)
	for x: float in [8.5, 22, 36]: bench(x, 28.9, PI)
	# Wegweiser mit Pfeilen
	k.lathe(Vector3(20.2, 0, 13.0), [[.06, 0], [.06, 2.0]], Kit.col(HOLZ), 7); for i in 3: k.box(Vector3(20.2 + (.3 if i % 2 else -.3), 1.8 - i * .34, 13.05), Vector3(1.1, .26, .08), Kit.col([RED, MUST, TEAL][i], .4), .04, 1, Basis(Vector3.UP, .2 * (i - 1)))

func _zaun(a: float, b: float, c: float, quer: bool) -> void:
	# quer: Zaun läuft in z-Richtung von a nach c bei x = b, sonst in x-Richtung von a nach c bei z = b
	var l := c - a; var n := roundi(l / .48)
	for i in n:
		var t := a + (i + .5) * l / n; var h := 1.55 + .16 * sin(i * 2.3); var p := Vector3(b + .25, h / 2, t) if quer else Vector3(t, h / 2, b + .25); k.box(p, Vector3(.14, h, l / n * .9) if quer else Vector3(l / n * .9, h, .14), Kit.col([HOLZ, "a87a48", "c49a63"][i * 7 % 3], .15), .05, 1)
	for y: float in [.45, 1.15]: k.box(Vector3(b + .25, y, (a + c) / 2) if quer else Vector3((a + c) / 2, y, b + .25), Vector3(.22, .12, l) if quer else Vector3(l, .12, .22), Kit.col("8a5f3f", .15), .03)
	if quer: solid(b, a, b + .5, c)
	else: solid(a, b, c, b + .5)

func _pinguinhaus() -> void:
	k.box(Vector3(15.5, .015, 6.5), Vector3(12, .04, 8), Kit.col("dff3fa", .95), .015); for e: Array in [[12, 8.6, 1.4], [18, 5.6, 1.9], [15, 7.2, 1.0], [20, 9.4, .8]]: k.cyl(Vector3(e[0], .02, e[1]), e[2], .02, Kit.col("c4e6f2", .97), 20)
	row(9, 2, 22, 2.5, 4, wh, WAND); row(9, 2.5, 9.5, 10.5, 3, wh, WAND, 0, ["fenster", "", "fenster"]); row(21.5, 2.5, 22, 5.5, 1, wh, WAND, 1.7); row(21.5, 7, 22, 10.5, 1, wh, WAND, 1.7, ["fenster"])
	row(9, 10.5, 14.5, 11, 2, wh, WAND, 1.7, ["fenster", ""]); row(16, 10.5, 22, 11, 2, wh, WAND, 1.7, ["riss", "fenster"])
	tuer("tuer", Vector2(14.5, 10.5), Vector2(16, 11), "3f8fb0", "Pinguinhaus knacken", 2.0, "", 2.1); tuer("luke", Vector2(21.5, 5.5), Vector2(22, 7), "f0923a", "Futterluke öffnen", 1.2, "", 1.9)
	# Becken, Eisberge, Iglu
	k.box(Vector3(15.5, .08, 3.3), Vector3(11.6, .16, 1.7), Kit.col("49c6e0", .99), .05, 1); k.box(Vector3(15.5, .1, 4.25), Vector3(11.8, .2, .26), Kit.col("ffffff", .6), .08, 2); solid(9.5, 2.5, 21.5, 4.4, false)
	for e: Array in [[10.6, 3.2, 1.1], [20.2, 3.0, 1.4], [13, 2.9, .7]]: k.lathe(Vector3(e[0], .1, e[1]), [[.7 * e[2], 0], [.62 * e[2], .4 * e[2]], [.3 * e[2], 1.0 * e[2]], [0, 1.2 * e[2]]], Kit.col("f4fbff", .8), 7)
	k.ball(Vector3(10.9, .1, 7.2), Vector3(1.0, 1.0, 1.0), Kit.col("eef8fc", .6), 14); k.cyl(Vector3(11.7, .36, 7.2), .4, .5, Kit.col("3a5a70", .3), 12, Basis(Vector3.FORWARD, PI / 2)); solid(10, 6.4, 11.8, 8, false)
	# Ball und Planschring
	k.ball(Vector3(17, .3, 9.6), Vector3.ONE * .3, Kit.col(RED, .7), 14); k.lathe(Vector3(16.4, .14, 3.3), [[.3, -.08], [.46, -.08], [.54, .02], [.46, .12], [.3, .12], [.24, .02], [.3, -.08]], Kit.col(MUST, .7), 16)
	lid = Node3D.new(); add_child(lid); lid.position = mitte + Vector3(0, wh, 0); var q := Kit.new(); q.box(Vector3(0, .14, 0), Vector3(13.8, .34, 9.8), Kit.col("f4fbff", .5), .15, 3); q.ball(Vector3(0, .2, 0), Vector3(5.6, 2.9, 4.2), Kit.col("e6f5fb", .7), 26)
	for i in 7: q.lathe(Vector3(0, .2, 0), [[5.62 * cos(i * .2), 2.9 * sin(i * .2)], [5.66 * cos(i * .2 + .03), 2.92 * sin(i * .2 + .03)]], Kit.col("b9dcea", .5), 26, Basis.IDENTITY.scaled(Vector3(1, 1, .75)))
	for x: float in [-5.4, 5.4]: q.lathe(Vector3(x, .3, 3.6), [[.8, 0], [.7, .5], [.35, 1.2], [0, 1.4]], Kit.col("ffffff", .7), 8)
	# Riesenpinguin auf dem Dach
	var p := Kit.new(); Pinguin.form(p); var pn := p.node(); pn.scale = Vector3.ONE * 2.9; pn.position = Vector3(0, 2.7, .4); lid.add_child(pn)
	q.box(Vector3(0, .7, 4.9), Vector3(7.4, .95, .34), Kit.col("3f8fb0", .5), .16, 2); lid.add_child(q.node()); sign_text("PINGUINHAUS", Vector3(0, .68, 5.09), .68, Color(CREAM), lid)

func _gehege() -> void:
	k.box(Vector3(31, .01, 6.75), Vector3(10, .03, 8.5), Kit.col("e8cf96", .1), .015)
	for e: Array in [[26, 2.5, 36, 3], [26, 10.5, 30, 11], [32, 10.5, 36, 11], [26, 3, 26.5, 10.5], [35.5, 3, 36, 10.5]]:
		var lx: bool = e[2] - e[0] > e[3] - e[1]; var l: float = maxf(e[2] - e[0], e[3] - e[1]); var n := maxi(1, roundi(l / 2.0))
		for i in n:
			# Einzelne Stücke, damit Gisela hindurchbrechen kann
			var a: float = lerpf(e[0] if lx else e[1], e[2] if lx else e[3], float(i) / n); var b: float = lerpf(e[0] if lx else e[1], e[2] if lx else e[3], float(i + 1) / n); a = snappedf(a, .5); b = snappedf(b, .5); var x0: float = a if lx else e[0]; var x1: float = b if lx else e[2]; var z0: float = e[1] if lx else a; var z1: float = e[3] if lx else b
			var q := Kit.new(); var w := b - a; var bs := Basis.IDENTITY if lx else Basis(Vector3.UP, PI / 2); for y: float in [.35, .75]: q.box(Vector3(0, y, 0), bs * Vector3(w, .1, .12) if lx else Vector3(.12, .1, w), Kit.col(HOLZ, .2), .04)
			for s: float in [-w / 2 + .1, 0]: q.box(bs * Vector3(s, .5, 0), Vector3(.18, 1.0, .18), Kit.col("8a5f3f", .2), .05, 1)
			var nd := q.node(); nd.position = Vector3((x0 + x1) / 2, 0, (z0 + z1) / 2); add_child(nd); fill(Vector2(x0, z0), Vector2(x1, z1), 1, 0); dark(x0, z0, x1, z1, .6); panels.append({"node": nd, "a": Vector2(x0, z0), "b": Vector2(x1, z1), "sink": 0.0, "wall": HOLZ, "h": 1.0})
	var gt := Kit.new(); for y: float in [.35, .75]: gt.box(Vector3(1, y, 0), Vector3(1.9, .1, .1), Kit.col(RED, .4), .04)
	gt.box(Vector3(1, .55, 0), Vector3(1.9, .1, .1), Kit.col(RED, .4), .04, 1, Basis(Vector3.BACK, .24)); var gn := gt.node(); gn.position = Vector3(30, 0, 10.75); add_child(gn); tor("gatter", gn, Vector2(30, 10.5), Vector2(32, 11)); fill(Vector2(30, 10.5), Vector2(32, 11), 1, 0)
	dinge.append({"id": "gatter", "at": Vector3(31, 1.2, 10.75), "stand": Vector3(31, 0, 11.7), "stand2": Vector3(31, 0, 9.8), "r": 8.0, "far": .7, "time": .5, "label": "Gatter öffnen", "icon": "hand", "tat": oeffne.bind("gatter")})
	# Nest, Tränke, Warnschild
	k.lathe(Vector3(31, 0, 5.6), [[1.35, 0], [1.4, .16], [1.1, .3], [.9, .12], [0, .08]], Kit.col("c9a04f", .05), 16); for i in 16: k.box(Vector3(31 + cos(i * .9) * 1.15, .22, 5.6 + sin(i * .9) * 1.15), Vector3(.6, .05, .06), Kit.col("e0bd6a" if i % 2 else "a87f35", .05), .01, 1, Basis(Vector3.UP, i * 1.3) * Basis(Vector3.BACK, .3))
	k.box(Vector3(34.4, .3, 4.2), Vector3(1.4, .5, .7), Kit.col("8796a8", .5), .1, 2); k.box(Vector3(34.4, .5, 4.2), Vector3(1.2, .08, .5), Kit.col("49c6e0", .98), .02); solid(33.7, 3.8, 35.1, 4.6, false)
	k.box(Vector3(29, 1.1, 11.05), Vector3(1.5, .8, .1), Kit.col(MUST, .4), .06, 1); sign_text("PSST!", Vector3(29, 1.06, 11.12), .44, Color(INK))

func _affen() -> void:
	k.cyl(Vector3(30, 0, 15.2), 2.3, .12, Kit.col("49c6e0", .98), 26); k.lathe(Vector3(30, 0, 15.2), [[1.7, 0], [1.6, .5], [1.2, .8], [0, .9]], Kit.col("c9b08a", .1), 16); k.lathe(Vector3(30, .8, 15.2), [[.14, 0], [.1, 2.2]], Kit.col("a87a48", .15), 8); solid(28, 13.6, 32, 16.8, false)
	for i in 7: var b := Basis(Vector3.UP, TAU * i / 7); k.box(Vector3(30, 3.0, 15.2) + b * Vector3(.7, -.05, 0), Vector3(1.4, .08, .4), Kit.col("3f9a5b" if i % 2 else "57b06a", .3), .04, 1, b * Basis(Vector3.FORWARD, .35))
	k.cyl(Vector3(27.2, .01, 15.2), .5, .1, Kit.col(CREAM, .5), 16)
	for i in 2:
		var q := Kit.lager("affe", func(a: Kit) -> void:
			var c := Kit.col("8a5a3c", .2); var h := Kit.col("f0c9a0", .3); a.ball(Vector3(0, .3, 0), Vector3(.24, .28, .22), c, 11); a.ball(Vector3(0, .7, .03), Vector3(.24, .22, .22), c, 12); a.ball(Vector3(0, .66, .17), Vector3(.18, .15, .1), h, 10)
			for s: float in [-1, 1]: a.ball(Vector3(s * .25, .72, 0), Vector3(.08, .1, .05), h, 8); a.ball(Vector3(s * .07, .74, .24), Vector3(.045, .055, .03), Kit.col("ffffff", .8), 7); a.ball(Vector3(s * .07, .74, .265), Vector3(.02, .03, .015), Kit.col(INK, .6), 6); a.ball(Vector3(s * .28, .42, .08), Vector3(.07, .22, .08), c, 7, Basis(Vector3.BACK, s * .5)); a.ball(Vector3(s * .14, .06, .12), Vector3(.08, .06, .14), h, 7))
		var n := Kit.stueck(q); n.position = Vector3(29.2 + i * 1.6, .78, 15.9 - i * .5); n.rotation.y = -.4 + i * .9; add_child(n); affen.append(n)

func _elefant(x: float, z: float) -> void:
	var c := Kit.col("8fa3b8", .3); var p := Vector3(x, 0, z); k.box(p + Vector3(0, .1, 0), Vector3(4.2, .2, 2.4), Kit.col(CREAM, .3), .1, 2); k.ball(p + Vector3(-.2, 1.5, 0), Vector3(1.25, .95, .85), c, 18); k.ball(p + Vector3(1.15, 1.9, 0), Vector3(.7, .68, .62), c, 16)
	for e: Vector2 in [Vector2(-.9, .45), Vector2(-.9, -.45), Vector2(.5, .45), Vector2(.5, -.45)]: k.cyl(p + Vector3(e.x, .15, e.y), .28, 1.0, c, 12)
	for s: float in [-1, 1]: k.ball(p + Vector3(.95, 2.0, s * .72), Vector3(.5, .6, .12), Kit.col("a9b9ca", .3), 12); k.ball(p + Vector3(1.66, 2.1, s * .3), Vector3(.06, .09, .07), Kit.col(INK, .7), 7); k.lathe(p + Vector3(1.6, 1.5, s * .3), [[.09, 0], [0, .5]], Kit.col("fff6e4", .6), 8, Basis(Vector3.BACK, -1.1))
	for i in 8: k.ball(p + Vector3(1.75 + sin(i * .42) * .55, 1.7 - i * .16 + (maxf(0, i - 4) * .32), 0), Vector3.ONE * (.24 - i * .014), c, 9)
	solid(x - 2, z - 1, x + 2, z + 1)

func _process(dt: float) -> void:
	super(dt); var laut: bool = g.alarm or g.loot.any(func(l: Dictionary) -> bool: return l.kind == "banane" and l.has("mine"))
	for i in affen.size(): affen[i].position.y = .78 + absf(sin(g.t * (9.0 if laut else 2.5) + i)) * (.5 if laut else .08); affen[i].rotation.z = sin(g.t * (11.0 if laut else 1.7) + i * 2) * .15

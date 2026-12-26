class_name OrtVilla
extends City
## Villa bei Nacht: großer Garten, zwei Hunde, die Beute klauen, und eine goldene Toilette
const WAND := "f3e3c8"
const INNEN := "8f6a9c"

func _init() -> void:
	haus = Rect2(15, 2, 15, 9); mitte = Vector3(22.5, 0, 6.5); pfeil = Vector3(6.2, 1.8, 8.75); auftakt = "Links in der Hecke ist ein Loch."; forbid = [Rect2(6.5, -.6, 31, 18.6)]
	start = Vector3(6.6, 0, 20.4); auto = Vector3(10, 0, 22); werkzeug = {"wurst": 4, "seife": 2, "ente": 2}; kappe = {WAND: "3b4a86", INNEN: PLUM}
	amb = Color(.50, .56, .92); sonne = Color("8fa4ff"); himmel = Color("12253a"); stern2 = "Villa leer geräumt"
	tipps = ["Wirf den Hunden eine Wurst hin.", "Links in der Hecke ist ein Loch.", "Geklaute Beute liegt in der Hundehütte."]
	runden = [[Vector3(24, 0, 12), Vector3(33.5, 0, 12), Vector3(33.5, 0, 1), Vector3(12.8, 0, 1), Vector3(13, 0, 11.8)], [Vector3(20, 0, 8.6), Vector3(17, 0, 5), Vector3(24.6, 0, 5), Vector3(28, 0, 5)]]
	wache = {"coat": "2f3546", "belt": "f4e6cb", "hat": "haar", "hair": "c9c4ba", "tie": "dc4a3a", "nose": 1.7, "fat": .95}
	hunde = [[Vector3(10.4, 0, 10), Vector3(9.2, 0, 2.6), [Vector3(9.4, 0, 6), Vector3(10, 0, 14.6), Vector3(18, 0, 15.4), Vector3(12.8, 0, 9)]], [Vector3(24, 0, 14.4), Vector3(35.6, 0, 3.4), [Vector3(23, 0, 16.6), Vector3(35.4, 0, 16.8), Vector3(35.6, 0, 9), Vector3(24, 0, 12)]]]
	beute = [["kerze", 16.6, 3.6, 2000], ["kerze", 20.8, 3.4, 2000], ["bild", 16.3, 9.3, 4000], ["vase", 21.6, 9.6, 3000], ["kette", 25.6, 3.5, 9000], ["krone", 28.6, 3.6, 5000], ["klo", 25, 9.2, 12000]]

func _bau() -> void:
	platte("meer", "cfc7b4", "a99a80")
	k.box(Vector3(22, .002, 7.6), Vector3(43.6, .02, 21.6), Kit.col("6fae72", .1), .02)
	k.box(Vector3(3.2, .006, 9), Vector3(4.6, .02, 19), Kit.col("c9c3b6", .15), .02); k.box(Vector3(22.3, .008, 14.6), Vector3(2.4, .02, 7), Kit.col("e9dcc0", .15), .02); k.box(Vector3(22.5, .007, 11.7), Vector3(17, .02, 1.5), Kit.col("e9dcc0", .15), .02)
	house(.4, -3.6, 4.4, .6, 4, "b9a2d0", "7a4a72"); house(39.6, -3.6, 43.6, 1, 4.4, PINK, RED); house(39.6, 4, 43.6, 9.4, 3.6, SKY, CREAM, "flach"); house(39.6, 11.4, 43.6, 17.6, 4, "f5d58a", "b8503c")
	for z: float in [6, 14]: _licht(43.4 - 2, 2.2, z, true)
	# Hecke rundherum, links ein Loch, vorne ein Tor
	hecke(6, -.5, 6.5, 8, 1.7); hecke(6, 9.5, 6.5, 18.5, 1.7); hecke(37.5, -.5, 38, 18.5, 1.7); hecke(6, -1, 38, -.5, 1.7); hecke(6.5, 18, 21.5, 18.5, 1.7); hecke(23, 18, 37.5, 18.5, 1.7)
	for x: float in [21.2, 23.3]: k.box(Vector3(x, 1.1, 18.25), Vector3(.6, 2.2, .7), Kit.col(CREAM, .3), .1, 2); k.ball(Vector3(x, 2.45, 18.25), Vector3.ONE * .27, Kit.col("ffe6a8", 1.0), 12)
	schein(22.2, 18.8, 3.4); tuer("tor", Vector2(21.5, 18), Vector2(23, 18.5), "3b4a86", "Gartentor knacken", 2.0, "", 1.9)
	for e: Vector3 in [Vector3(6.25, 0, 8), Vector3(6.25, 0, 9.5)]: k.ball(e + Vector3(0, .5, 0), Vector3(.4, .6, .35), Kit.col("3f9157", .1), 8)
	k.box(Vector3(5.1, .75, 7.5), Vector3(.1, 1.5, .1), Kit.col(WOOD), .03); k.box(Vector3(5.15, 1.35, 7.5), Vector3(.12, .5, 1.1), Kit.col(CREAM, .3), .05); k.box(Vector3(5.22, 1.35, 7.5), Vector3(.06, .1, .7), Kit.col(RED, .4), .02)
	# Garten
	hecke(8.4, 12, 13, 12.6, 1.35, "35805a"); hecke(15.2, 13, 15.8, 17, 1.35, "35805a"); hecke(9, 16, 13, 16.6, 1.35, "35805a"); hecke(27, 12.6 + .4, 33, 13.6, 1.35, "35805a")
	for e: Vector2 in [Vector2(14.4, 12.2), Vector2(19.6, 12.6), Vector2(25.2, 12.6), Vector2(36.6, 6.6), Vector2(7.4, 11.2), Vector2(36.6, 13.4), Vector2(17.4, 17.2), Vector2(26, 17.2)]: zypresse(e.x, e.y, 2.8, "2b6f58")
	baum(11.6, 7, 1.1, true, "3f8f66", "357d5a"); baum(33.6, 6 - .4 + 10.9, .9, true, "3f8f66", "357d5a")
	_pool(28, 14.6, 33, 17); _huette(9.2, 1.6, PINK); _huette(35.6, 2.4, SKY)
	for e: Vector2 in [Vector2(10.4, 8.6), Vector2(18.6, 14.2), Vector2(26.2, 15.8), Vector2(35, 11.2)]: _gartenlampe(e.x, e.y)
	for x: float in [12.4, 33, 43]: palm(x, 28.7, 3.4 + fmod(x, .7), x)
	for x: float in [4.4, 16, 28, 40]: _laterne(x, 20.55)
	for x: float in [8.5, 22, 36]: bench(x, 28.9, PI)
	_villa()
	tuer("kueche", Vector2(15, 5.5), Vector2(15.5, 7), "3b4a86", "Küchentür knacken", 2.0, WAND)

func ziel() -> String:
	if not verboten(g.me.position): return "Schleich in den Garten der Villa"
	return "Hol die goldene Toilette. Kein Witz." if haus.has_point(Vector2(g.me.position.x, g.me.position.z)) else "Rein in die Villa. Achtung, Hunde!"

func tick(_dt: float) -> void: pfeil = Vector3(22.5, 5, 10) if verboten(g.me.position) else Vector3(6.2, 1.8, 8.75)

func _laterne(x: float, z: float) -> void:
	lamp(x, z); k.ball(Vector3(x, 3.0, z), Vector3(.26, .29, .26), Kit.col("ffe6a8", 1.0), 12); schein(x, z, 3.6)
func _gartenlampe(x: float, z: float) -> void:
	k.lathe(Vector3(x, 0, z), [[.1, 0], [.05, .08], [.05, .6]], Kit.col(INK, .5), 8); k.ball(Vector3(x, .72, z), Vector3.ONE * .15, Kit.col("ffe6a8", 1.0), 10); schein(x, z, 2.6, Color(1, .75, .35, .4))
func _licht(x: float, y: float, z: float, side := false) -> void: k.box(Vector3(x - 1.82 if side else x, y, z), Vector3(.12, 1.1, .8) if side else Vector3(.8, 1.1, .12), Kit.col("ffd98a", 1.0), .04)
func _huette(x: float, z: float, c: String) -> void:
	k.box(Vector3(x, .5, z), Vector3(1.3, 1.0, 1.2), Kit.col(WOOD, .3), .08, 2); k.box(Vector3(x, 1.25, z), Vector3(1.7, .7, 1.5), Kit.col(c, .4), .1, 2, Basis.IDENTITY, Vector2(.15, 1)); k.cyl(Vector3(x, .42, z + .52), .36, .12, Kit.col(INK, .3), 14, Basis(Vector3.RIGHT, PI / 2)); solid(x - .7, z - .6, x + .7, z + .6)
	k.lathe(Vector3(x + 1.0, 0, z + .8), [[.28, 0], [.22, .14], [.18, .06], [0, .06]], Kit.col(RED, .6), 12)
func _pool(x0: float, z0: float, x1: float, z1: float) -> void:
	var m := Vector3((x0 + x1) / 2, 0, (z0 + z1) / 2); k.box(m + Vector3(0, .06, 0), Vector3(x1 - x0 + .5, .14, z1 - z0 + .5), Kit.col(CREAM, .4), .06, 2); k.box(m + Vector3(0, .1, 0), Vector3(x1 - x0, .1, z1 - z0), Kit.col("49c6e0", .99), .04, 1); solid(x0, z0, x1, z1, false)
	# Flamingo zum Aufblasen
	var f := m + Vector3(.6, .3, .1); var c := Kit.col("ff8fa8", .8); k.lathe(f, [[.4, -.12], [.62, -.1], [.72, .04], [.62, .18], [.4, .2], [.3, .04], [.4, -.12]], c, 16); for i in 6: k.ball(f + Vector3(.6 + sin(i * .55) * .16, .1 + i * .17, 0), Vector3.ONE * .12, c, 8)
	k.ball(f + Vector3(.72, 1.12, 0), Vector3(.2, .16, .15), c, 10); k.ball(f + Vector3(.94, 1.06, 0), Vector3(.12, .06, .06), Kit.col(INK, .5), 8)

func _villa() -> void:
	floor_tiles(15.5, 2.5, 22.5, 10.5, 1, "a8623f", "97563a"); floor_tiles(23, 2.5, 29.5, 6.5, 1, "7a5a94", "6c4f86"); floor_tiles(23, 7, 29.5, 10.5, .7, "f6efe0", "7fc4c4")
	row(15, 2, 30, 2.5, 5, wh, WAND, 0, ["", "", "", "", ""]); row(15, 2.5, 15.5, 5.5, 1, wh, WAND, 0, ["fenster"]); row(15, 7, 15.5, 10.5, 1, wh, WAND, 0, ["fenster"])
	row(15, 10.5, 20, 11, 2, wh, WAND, 1.95, ["fenster", "saeule"]); row(22, 10.5, 30, 11, 3, wh, WAND, 1.95, ["saeule", "fenster", "fenster"]); row(29.5, 2.5, 30, 10.5, 3, wh, WAND, 1.95, ["fenster", "", "fenster"])
	row(22.5, 2.5, 23, 4, 1, 1.15, INNEN); row(22.5, 6, 23, 10.5, 2, 1.15, INNEN); row(23, 6.5, 26.5, 7, 1, 1.15, INNEN); row(28.5, 6.5, 29.5, 7, 1, 1.15, INNEN)
	# Salon: Sofa, Kamin, Flügel
	k.box(Vector3(18.7, .04, 6.6), Vector3(3.4, .05, 2.8), Kit.col("3b4a86", .1), .02); k.box(Vector3(18.7, .3, 8.1), Vector3(2.4, .5, .9), Kit.col(RED, .3), .18, 3); k.box(Vector3(18.7, .7, 8.5), Vector3(2.4, .8, .3), Kit.col(RED, .3), .14, 3); solid(17.5, 7.7, 19.9, 8.7, false)
	k.box(Vector3(18.7, 1.0, 2.75), Vector3(2.0, 2.0, .5), Kit.col("e0bf8d", .2), .08, 2); k.box(Vector3(18.7, .6, 3.0), Vector3(1.1, .9, .16), Kit.col("ff9a3c", 1.0), .1, 2); solid(17.7, 2.5, 19.7, 3.0, false); schein(18.7, 3.9, 2.4, Color(1, .55, .2, .6))
	# Schlafzimmer
	k.box(Vector3(27.2, .3, 3.9 + .6), Vector3(1.8, .5, 2.0), Kit.col(CREAM, .3), .14, 3); k.box(Vector3(27.2, .46, 4.9), Vector3(1.9, .36, 1.3), Kit.col("dc7a9a", .3), .14, 3); k.box(Vector3(27.2, .7, 3.4), Vector3(2.0, 1.1, .2), Kit.col(MUST, .7), .08, 2); solid(26.3, 3.3, 28.1, 5.5, false)
	k.box(Vector3(24.3, .4, 2.9), Vector3(1.4, .8, .6), Kit.col(WOOD, .4), .08, 2); k.ball(Vector3(24.3, 1.4, 2.75), Vector3(.45, .55, .06), Kit.col("b9e2ee", .95), 14); solid(23.6, 2.5, 25, 3.2, false)
	# Bad mit Wanne
	k.lathe(Vector3(28.4, .1, 9.4), [[.5, 0], [.75, .15], [.85, .55], [.75, .56], [.65, .2], [0, .15]], Kit.col("ffffff", .8), 16); for i in 7: k.ball(Vector3(28.4 + cos(i * 2.4) * .4, .62, 9.4 + sin(i * 2.4) * .4), Vector3.ONE * (.18 + .03 * (i % 3)), Kit.col("eefaff", .7), 8)
	solid(27.6, 8.7, 29.2, 10.2, false)
	for e: Vector2 in [Vector2(19, 7), Vector2(26, 5), Vector2(25.6, 8.8)]: schein(e.x, e.y, 3.6, Color(1, .8, .5, .5))
	lid = Node3D.new(); add_child(lid); lid.position = mitte + Vector3(0, wh, 0); var q := Kit.new()
	q.box(Vector3(0, .14, 0), Vector3(15.8, .36, 9.8), Kit.col(CREAM, .3), .14, 3); q.box(Vector3(-2.6, 1.15, 0), Vector3(10, 1.9, 9.4), Kit.col("3b4a86", .4), .24, 3, Basis.IDENTITY, Vector2(.5, .14)); q.box(Vector3(5.1, .9, 0), Vector3(5, 1.3, 8.6), Kit.col(WAND, .2), .14, 2); q.box(Vector3(5.1, 1.6, 0), Vector3(5.4, .3, 9), Kit.col("3b4a86", .4), .1, 2)
	for x: float in [3.8, 6.4]: q.box(Vector3(x, .95, 4.32), Vector3(.8, .8, .1), Kit.col("ffd98a", 1.0), .04)
	q.cyl(Vector3(-5.6, 1.2, -2), .4, 1.6, Kit.col("d9825f", .2), 12); q.lathe(Vector3(5.1, 1.7, 0), [[.5, 0], [.55, .2], [.2, .3], [.16, .9], [.5, 1.2], [.55, 1.5], [.3, 1.9], [0, 2.0]], Kit.col("ffc53a", .9), 16)
	q.box(Vector3(-2.6, .5, 5.05), Vector3(5.6, .8, .24), Kit.col("2a3140", .5), .1, 2); lid.add_child(q.node())
	sign_text("VILLA PROTZ", Vector3(-2.6, .48, 5.2), .6, Color("ffd98a"), lid)

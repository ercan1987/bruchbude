class_name OrtZug
extends City
## Goldzug: hält nur kurz am Bahnsteig. Waggons aufsprengen oder aufknacken, ausräumen, weg
const DAUER := 100.0
const WAGGON := [[8.0, RED], [17.0, TEAL], [26.0, "3f77c4"]]
var zug := Node3D.new()
var rest := DAUER
var weg := -1.0                   # Zeit seit der Abfahrt
var ankunft := 0.0
var raeder: Array[Node3D] = []
var _da := false
var _rauch := 0.0

func _init() -> void:
	extra = false
	haus = Rect2(8, 4, 25.5, 3.5); mitte = Vector3(20.75, 0, 5.75); wh = 2.3; pfeil = Vector3(20.75, 4, 6); forbid = [Rect2(7.5, 3.4, 27, 4.3)]
	start = Vector3(12.2, 0, 20.4); auto = Vector3(9, 0, 22); werkzeug = {"dyn": 4, "wand": 2, "seife": 2}; amb = Color(1.0, .93, .86); sonne = Color("ffd29a"); himmel = Color("6b4a3f")
	laub = ["d9793a", "b0402e"]; kappe = {RED: CREAM, TEAL: CREAM, "3f77c4": CREAM}; stern2 = "Ganzer Zug leer"; auftakt = "Leg Dynamit an die Waggons!"; polizei = [26.0, 50.0, 74.0, 100.0]; stern3 = "Weg, bevor der Zug fährt"
	tipps = ["Dynamit an den Waggon, dann ein paar Schritte weg.", "Lieber zweimal laufen als den Zug verpassen.", "Eine Wand hält die Polizei auf."]
	runden = [[Vector3(12, 0, 9.4), Vector3(24, 0, 9.4)], [Vector3(34, 0, 10), Vector3(22.4, 0, 12.6), Vector3(22.4, 0, 9.6)]]
	beute = [["gold", 9.2, 5.0, 5000], ["gold", 9.4, 6.4, 5000], ["sack", 12, 5, 2000], ["sack", 14.2, 5.2, 2000], ["gold", 14.2, 6.4, 5000], ["gold", 18.2, 5, 5000], ["gold", 18.4, 6.4, 5000], ["gold", 23, 5, 5000], ["gold", 23.2, 6.4, 5000], ["gold", 27.2, 5, 5000], ["gold", 27.4, 6.4, 5000], ["stein", 32.2, 5.6, 12000]]

func _bau() -> void:
	platte("park", "ddceb0", "b39a72", "c9b25e")
	k.box(Vector3(22, .002, 1.4), Vector3(43.6, .02, 10.6), Kit.col("c4b45f", .1), .02)
	# Schotter und Gleise
	k.box(Vector3(22, .01, 5.75), Vector3(44, .06, 4.2), Kit.col("a79c8c", .05), .03); for i in 44: k.box(Vector3(.5 + i, .05, 5.75), Vector3(.42, .08, 3.2), Kit.col("7a5238", .1), .03)
	for z: float in [4.7, 6.8]: k.box(Vector3(22, .12, z), Vector3(44, .1, .14), Kit.col("b9c4d0", .8), .03)
	# Bahnsteig
	k.box(Vector3(22, .02, 11), Vector3(43.6, .05, 6.2), Kit.col("e8dcc4", .15), .02); k.box(Vector3(22, .05, 8.2), Vector3(43.6, .05, .3), Kit.col(CREAM, .4), .02); for i in 22: k.box(Vector3(1 + i * 2, .052, 8.65), Vector3(1.2, .02, .14), Kit.col(MUST, .4), .005)
	# Hügel und Bäume hinter den Gleisen
	for e: Array in [[4, -2.6, 5], [13, -3, 6.4], [24, -2.8, 5.4], [34, -3, 6.6], [42, -2.4, 4.4]]: k.ball(Vector3(e[0], -.4, e[1]), Vector3(e[2], 2.4 + e[2] * .2, 2.4), Kit.col("b8a24e" if int(e[0]) % 2 else "a9974a", .05), 18)
	solid(0, -4, 44, 1.2); for i in 9: baum(2 + i * 5, 1.6 + (i % 2) * .5, .75, true, ["d9793a", "c9503a", "e0a63a"][i % 3], ["c4632c", "b0402e", "cf9230"][i % 3])
	for i in 23: k.box(Vector3(i * 1.95 + .4, .4, 2.9), Vector3(.12, .8, .12), Kit.col(CREAM, .3), .03)
	k.box(Vector3(22, .6, 2.9), Vector3(43.6, .1, .06), Kit.col(CREAM, .3), .02); solid(0, 2.5, 44, 3, false)
	_bahnhof(); _zug()
	for x: float in [4.4, 22.4, 38]: lamp(x, 20.55)
	for x: float in [8.5, 22, 36]: bench(x, 28.9, PI)

func ziel() -> String:
	if weg >= 0: return "Der Zug ist weg! Hau ab" if g.trunk or g.bag.size() else "Zu spät!"
	if ankunft < 3.2: return "Der Goldzug kommt!"
	return "Schnapp dir das Gold" if verboten(g.me.position) and open > .5 else "Spreng die Waggons auf!"
func hinweis() -> String:
	if weg >= 0 or not _da: return ""
	return "Zug fährt in %d:%02d ab" % [ceili(rest) / 60, ceili(rest) % 60]
func rechtzeitig() -> bool: return weg < 0
func drittes() -> bool: return g.flags.get("rechtzeitig", false)

func _bahnhof() -> void:
	house(10, 14, 19.5, 18.2, 3.4, "f0b48a", "a84b3b"); house(26, 14.4, 33, 18.2, 2.8, CREAM, TEAL, "flach"); awning(26.4, 32.6, 2.4, 18.2, TEAL)
	for x: float in [11.4, 14.7, 18]: window(x, 1.7, 18.24, 1.1, 1.3)
	k.box(Vector3(29.5, 1.1, 18.22), Vector3(3.6, 1.4, .12), Kit.col("35607a", .95), .06); k.box(Vector3(14.7, 3.7, 18.5), Vector3(8.4, .9, .26), Kit.col("a84b3b", .5), .14, 2); sign_text("KLECKERSDORF", Vector3(14.7, 3.68, 18.65), .74, Color(CREAM))
	# Uhrturm
	k.box(Vector3(14.75, 5.6, 16), Vector3(1.8, 2.6, 1.8), Kit.col("f0b48a", .2), .14, 2); k.box(Vector3(14.75, 7.3, 16), Vector3(2.3, 1.2, 2.3), Kit.col("a84b3b", .3), .14, 2, Basis.IDENTITY, Vector2(.1, .1)); k.cyl(Vector3(14.75, 5.8, 16.88), .66, .1, Kit.col(CREAM, .5), 20, Basis(Vector3.RIGHT, PI / 2))
	k.box(Vector3(14.75, 6.02, 17.02), Vector3(.08, .44, .04), Kit.col(INK, .5), .02); k.box(Vector3(14.92, 5.8, 17.02), Vector3(.36, .08, .04), Kit.col(INK, .5), .02)
	# Koffer, Bänke, Säulen mit Laternen
	for x: float in [6, 20.6, 24.6, 36]: lamp(x, 12.9)
	bench(16.4, 13.3, PI); bench(29.6, 13.6, PI); tub(19.9, 14.6, RED); tub(25.4, 15, TEAL)
	for e: Array in [[8.4, 11.8, RED], [9.2, 12, MUST], [31.8, 11.4, TEAL], [32.6, 11.6, PINK]]: k.box(Vector3(e[0], .36, e[1]), Vector3(.7, .7, .42), Kit.col(e[2], .4), .1, 2); k.box(Vector3(e[0], .76, e[1]), Vector3(.26, .12, .08), Kit.col(INK, .4), .03)
	solid(8, 11.5, 9.6, 12.4, false); solid(31.4, 11, 33, 12, false)
	house(1, 9.6, 5, 17.6, 3.2, SKY, "4d7ea0"); house(38, 9.6, 43, 17.6, 3.6, "f5d58a", "b8503c")

func _zug() -> void:
	add_child(zug); eltern = zug; flach = true; var u := Kit.new()
	for i in 3:
		var x0: float = WAGGON[i][0]; var c: String = WAGGON[i][1]; var x1 := x0 + 7.5
		u.box(Vector3(x0 + 3.75, .1, 5.75), Vector3(7.5, .14, 3.5), Kit.col("8a5f3f", .2), .05, 1); for j in 7: u.box(Vector3(x0 + .55 + j * 1.07, .18, 5.75), Vector3(1.0, .03, 2.5), Kit.col("a8764e" if j % 2 else "9a6a45", .2), .01)
		row(x0, 4, x1, 4.5, 2, wh, c); row(x0, 4.5, x0 + .5, 7, 1, wh, c); row(x1 - .5, 4.5, x1, 7, 1, wh, c, 1.3)
		panel(x0, 7, x0 + 2.5, 7.5, wh, c, 1.3, "fenster"); panel(x0 + 5, 7, x1, 7.5, wh, c, 1.3, "fenster")
		# Schiebetür
		var q := Kit.new(); q.box(Vector3(1.25, 1.05, 0), Vector3(2.46, 2.1, .24), Kit.col(CREAM, .4), .08, 2); q.box(Vector3(1.25, 1.05, .1), Vector3(1.9, .18, .14), Kit.col(c, .5), .05, 1, Basis(Vector3.BACK, .6)); q.box(Vector3(1.25, 1.05, .1), Vector3(1.9, .18, .14), Kit.col(c, .5), .05, 1, Basis(Vector3.BACK, -.6)); q.cyl(Vector3(1.25, 1.05, .1), .26, .16, Kit.col(MUST, .85), 14, Basis(Vector3.RIGHT, PI / 2))
		var id := "wagen%d" % i; var nd := q.node(); nd.position = Vector3(x0 + 2.5, 0, 7.3); zug.add_child(nd); tor(id, nd, Vector2(x0 + 2.5, 7), Vector2(x0 + 5, 7.5), 0, Vector3(2.4, 0, .2))
		dinge.append({"id": id, "at": Vector3(x0 + 3.75, 1.4, 7.4), "stand": Vector3(x0 + 3.75, 0, 8.1), "stand2": Vector3(x0 + 3.75, 0, 6.4), "r": 8.0, "far": .7, "time": 5.0, "label": "Tür knacken", "icon": "dietrich", "wenn": func() -> bool: return _da and weg < 0, "tat": oeffne.bind(id)})
		u.box(Vector3(x1 + .75, .5, 5.75), Vector3(1.6, .2, .3), Kit.col(INK, .5), .06); solid(x1, 4, x1 + 1.5, 7.5, false)
		for x: float in [x0 + 1.4, x0 + 6.1]: for z: float in [3.95, 7.55]: _rad(Vector3(x, .38, z), .38)
	# Lok
	var r := Basis(Vector3.FORWARD, -PI / 2); u.box(Vector3(38.7, .7, 5.75), Vector3(6.6, .5, 2.8), Kit.col(INK, .5), .14, 2); u.lathe(Vector3(37.6, 1.75, 5.75), [[0, 0], [1.0, 0], [1.1, .1], [1.1, 3.6], [.95, 3.8], [0, 3.85]], Kit.col("2f7d58", .8), 22, r); for x: float in [38.4, 39.8, 41]: u.lathe(Vector3(x, 1.75, 5.75), [[1.12, 0], [1.16, .06], [1.12, .16]], Kit.col(MUST, .9), 22, r)
	u.box(Vector3(36.6, 1.8, 5.75), Vector3(2.0, 2.4, 2.9), Kit.col("2f7d58", .6), .16, 2); u.box(Vector3(36.6, 3.1, 5.75), Vector3(2.5, .26, 3.3), Kit.col(RED, .5), .1, 2); for s: float in [-1, 1]: u.box(Vector3(36.6, 2.2, 5.75 + s * 1.44), Vector3(1.1, .8, .1), Kit.col("35607a", .95), .05, 1)
	u.lathe(Vector3(40.6, 2.7, 5.75), [[.34, 0], [.3, .7], [.55, 1.1], [.55, 1.25], [.4, 1.25]], Kit.col(INK, .6), 14); u.ball(Vector3(39.1, 2.85, 5.75), Vector3(.42, .5, .42), Kit.col(MUST, .9), 14); u.ball(Vector3(41.5, 1.9, 5.75), Vector3(.12, .34, .34), Kit.col("fff0c2", .95), 12); u.box(Vector3(42.3, .4, 5.75), Vector3(.9, .6, 2.6), Kit.col(RED, .5), .1, 2, Basis.IDENTITY, Vector2(.3, 1))
	for x: float in [36.6, 38.4, 40.2]: for z: float in [4.3, 7.2]: _rad(Vector3(x, .6, z), .6)
	solid(35, 4, 43, 7.5, false); zug.add_child(u.node())
	lid = Node3D.new(); zug.add_child(lid); lid.position = mitte + Vector3(0, wh, 0); var q := Kit.new()
	for i in 3: q.box(Vector3(-9 + i * 9, .14, 0), Vector3(7.9, .3, 3.9), Kit.col(CREAM, .3), .12, 3); q.box(Vector3(-9 + i * 9, .42, 0), Vector3(7.5, .5, 3.4), Kit.col(WAGGON[i][1], .4), .2, 3, Basis.IDENTITY, Vector2(.96, .6)); for x: float in [-2, 2]: q.cyl(Vector3(-9 + i * 9 + x, .6, 0), .3, .24, Kit.col(INK, .5), 12)
	lid.add_child(q.node()); eltern = null; flach = false; zug.position.x = -56
func _rad(p: Vector3, r: float) -> void:
	var w := Kit.new(); w.cyl(Vector3(0, 0, -.1), r, .2, Kit.col(RED, .5), 18, Basis(Vector3.RIGHT, PI / 2), .06); w.cyl(Vector3(0, 0, .06), r * .3, .1, Kit.col(MUST, .7), 8, Basis(Vector3.RIGHT, PI / 2)); for i in 4: w.box(Vector3(0, 0, .11), Vector3(r * 1.5, .06, .04), Kit.col(CREAM, .4), .02, 1, Basis(Vector3.BACK, i * PI / 4)); var n := w.node(false); n.position = p; n.set_meta("r", r); zug.add_child(n); raeder.append(n)

func _process(dt: float) -> void:
	super(dt); dt = minf(dt, .05); var x := zug.position.x
	if g.state != "titel" and weg < 0 and ankunft < 3.2:
		if ankunft == 0: Sfx.play("tuut", 2)
		ankunft += dt; zug.position.x = -56 * pow(maxf(0, 1 - ankunft / 3.2), 2.2)
		if ankunft >= 3.2: zug.position.x = 0; _da = true; Sfx.play("wand", 0, .7); g.puff(Vector3(38, .3, 8), 8, 1.4); g.hud.say("Los! Der Zug hält nicht lange.")
	elif g.state == "titel": zug.position.x = 0
	if weg >= 0 and weg < 9: weg += dt; zug.position.x += weg * weg * 1.4 * dt * 3; if zug.position.x > 60: zug.visible = false
	for n in raeder: n.rotation.z -= (zug.position.x - x) / float(n.get_meta("r"))
	for l in g.loot: if not l.has("mine") and not l.has("frei") and is_instance_valid(l.node): l.node.visible = _da and weg < 0
	_rauch -= dt
	if _rauch <= 0 and zug.visible and absf(zug.position.x) < 40: _rauch = .5 if _da and weg < 0 else .16; g.puff(Vector3(40.6 + zug.position.x, 4.1, 5.75), 1, 1.5)

func tick(dt: float) -> void:
	if not _da or weg >= 0: return
	var vor := rest; rest -= dt
	for m: float in [30.0, 10.0]: if vor > m and rest <= m: Sfx.play("tuut", 0); g.hud.say("Noch %d Sekunden!" % int(m))
	if rest <= 0: _abfahrt()

func _abfahrt() -> void:
	weg = 0; Sfx.play("tuut", 4); g.hud.say("Der Zug fährt ab!"); haus = Rect2(-99, -99, 1, 1); forbid = []; want_open = false; var im := Rect2(7.5, 3.5, 36, 4.2)
	for l in g.loot: if not l.has("mine") and im.has_point(Vector2(l.at.x, l.at.z)): l["mine"] = true; l["weg"] = true; l.node.reparent(zug)
	for e in panels.duplicate(): if e.a.y >= 4 and e.b.y <= 7.5: panels.erase(e)
	fill(Vector2(0, 3), Vector2(44, 8), 0, 0)
	if im.has_point(Vector2(g.me.position.x, g.me.position.z)): g.me.position.z = 9.4; g.knocked = 1.4; g.way.clear(); g.job = {}; g.puff(g.me.position, 6); Sfx.play("pech", -10, 1.5); g.hud.say("Rausgeflogen!")
	for x in g.guards: if im.has_point(Vector2(x.position.x, x.position.z)): x.position.z = 9.2; x.stun(3)
	if not g.ziel_da() and g.trunk + g.carried() < maxi(1, int(g.plan.ziel.wert)): g.flags["grund"] = "Zug verpasst!"; g.finish(false)

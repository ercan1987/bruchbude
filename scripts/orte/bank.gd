class_name OrtBank
extends City
## Bank am Kai: der erste Bruch. Hintertür, Büro mit Kamera, Tresorraum
var rad: Node3D                   # Tresortür

func _init() -> void:
	haus = Rect2(14, 6, 16, 12); mitte = Vector3(22, 0, 12); pfeil = Vector3(22, 6, 15); forbid = [Rect2(14.5, 6, 15, 5.7)]
	werkzeug = {"dyn": 2, "seife": 2, "ente": 2, "wand": 2}; stern2 = "Ganzer Tresor leer"; tipps = ["Die Ente lockt Wachen weg.", "Von hinten kannst du Wachen einen Sack überziehen.", "Die Hintertür ist im Hof, hinter dem Café."]
	runden = [[Vector3(17, 0, 13.9), Vector3(21.5, 0, 14), Vector3(21.5, 0, 8.3), Vector3(21.5, 0, 14), Vector3(27, 0, 15.6), Vector3(22, 0, 16.6)], [Vector3(24, 0, 20.2), Vector3(31.8, 0, 20.2), Vector3(31.8, 0, 7.6), Vector3(31.8, 0, 20.2), Vector3(16, 0, 20.2)]]
	beute = [["sack", 24.9, 8.0, 2000], ["sack", 25.7, 8.3, 2000], ["sack", 24.9, 9.9, 2000], ["sack", 25.8, 9.8, 2000], ["gold", 27.0, 8.1, 5000], ["gold", 27.0, 9.8, 5000], ["sack", 27.9, 8.2, 2000], ["sack", 28.0, 9.8, 2000], ["stein", 28.7, 9.0, 12000]]

func _bau() -> void:
	platte("meer")
	k.box(Vector3(22, .003, 3.4), Vector3(43, .02, 4.6), Kit.col("cfd0c4", .15), .02)
	k.box(Vector3(32, .006, 12), Vector3(3.9, .02, 13), Kit.col("c9c3b6", .15), .02); k.box(Vector3(12.5, .006, 12), Vector3(2.9, .02, 13), Kit.col("c9c3b6", .15), .02)
	_houses(); _street(); _haus(); _tresor()
	tuer("tuer", Vector2(20.5, 6), Vector2(22, 6.5), PLUM, "Schloss knacken", 2.2, CREAM)
	k.box(Vector3(14.6, 1.3, 10.4), Vector3(.2, .8, .62), Kit.col("a9b6c4", .6), .06, 2); k.box(Vector3(14.74, 1.35, 10.4), Vector3(.12, .3, .14), Kit.col(RED, .8), .04, 2, Basis(Vector3.BACK, .5))
	dinge.append({"id": "schalter", "at": Vector3(14.75, 1.8, 10.4), "stand": Vector3(15.3, 0, 10.4), "r": 9.0, "far": .6, "time": 1.0, "label": "Kamera ausschalten", "icon": "blitz", "tat": func() -> void: linse_aus = 1e9; g.hud.say("Kamera ist blind.")})
	linsen.append({"at": Vector3(19.75, 2.2, 6.9), "look": .75, "swing": .75, "reach": 5.6})

func ziel() -> String:
	if g.flags.has("tresor") or _loch(): return "Schnapp dir die Beute"
	return "Öffne den Tresor" if verboten(g.me.position) else "Räum den Tresor der Bank aus"
func _loch() -> bool:
	if clear(Vector3(28.7, 0, 8.9), Vector3(31, 0, 9)): return true
	var w := path(Vector3(26.3, 0, 9), Vector3(21.5, 0, 14)); return w.size() > 0 and w[-1].distance_to(Vector3(21.5, 0, 14)) < 1

## Tresortür: großes Rad
func _tresor() -> void:
	var v := Kit.new(); var r := Basis(Vector3.FORWARD, PI / 2); v.cyl(Vector3(.16, .95, 1), 1.0, .34, Kit.col("a9b6c4", .85), 26, r, .1); v.cyl(Vector3(-.12, .95, 1), .72, .12, Kit.col("8796a8", .85), 24, r, .04)
	v.lathe(Vector3(-.3, .95, 1), [[.3, -.04], [.36, 0], [.3, .04], [.24, 0], [.3, -.04]], Kit.col(MUST, .9), 18, r)
	for i in 4: v.box(Vector3(-.3, .95, 1), Vector3(.07, .07, .9), Kit.col(MUST, .9), .03, 1, Basis(Vector3.RIGHT, i * PI / 4))
	for i in 8: v.ball(Vector3(-.13, .95, 1) + Basis(Vector3.RIGHT, i * PI / 4) * Vector3(0, .85, 0), Vector3.ONE * .07, Kit.col(CREAM, .9), 8)
	rad = v.node(); rad.position = Vector3(23.75, 0, 8); add_child(rad); tor("tresor", rad, Vector2(23.5, 8), Vector2(24, 10), -1.75)
	dinge.append({"id": "tresor", "at": Vector3(23.75, 1.4, 9), "stand": Vector3(22.8, 0, 9), "stand2": Vector3(24.8, 0, 9), "r": 9.0, "far": .6, "time": 4.5, "label": "Tresor öffnen", "icon": "tresor", "tat": func() -> void: oeffne("tresor"); g.hud.say("Offen! Alles, was glänzt, gehört dir.")})

func _houses() -> void:
	# Häuserzeile hinten
	house(.6, -3.4, 7.4, .8, 4.6, PINK, "c9563f"); house(8, -3.4, 13.4, .8, 3.6, SKY, CREAM, "flach"); house(14, -3.4, 20.5, .8, 4.2, "f5d58a", "b8503c"); house(21.2, -3.4, 25.6, .8, 5.0, MINT, TEAL, "kuppel"); house(26.2, -3.4, 33, .8, 4.0, "f0b48a", "a84b3b"); house(33.6, -3.4, 38.6, .8, 3.4, CREAM, TEAL, "flach"); house(39.2, -3.4, 43.6, .8, 4.8, "b9a2d0", "7a4a72")
	for x: float in [2.2, 5.6, 9.4, 12, 15.8, 18.6, 22.4, 24.4, 27.8, 31.2, 35, 37.2, 40.4, 42.4]: window(x, 2.5, .84, .8, 1.1)
	# Café an der Ecke
	house(1, 8, 11, 18, 3.4, "f3c6a8", RED, "flach"); awning(1.6, 10.4, 2.7, 18, RED); k.box(Vector3(6, 1.1, 18.02), Vector3(8.2, 1.9, .16), Kit.col(CREAM), .08); k.box(Vector3(4.2, 1.15, 18.08), Vector3(4, 1.5, .12), Kit.col("35607a", .95), .06); k.box(Vector3(8.4, 1.05, 18.08), Vector3(1.3, 1.95, .14), Kit.col(TEAL, .5), .08)
	k.box(Vector3(6, 4.1, 17.4), Vector3(4.6, 1.3, .3), Kit.col(RED, .5), .14, 2); sign_text("CAFÉ", Vector3(6, 4.08, 17.57), 1.0, Color(CREAM))
	k.lathe(Vector3(2.4, 3.7, 14), [[.5, 0], [.75, .15], [.85, .9], [.88, .95], [.78, .95], [.7, .8], [0, .75]], Kit.col(CREAM, .6), 18); k.lathe(Vector3(3.3, 4.2, 14), [[.12, -.2], [.12, .2]], Kit.col(CREAM, .6), 8, Basis(Vector3.RIGHT, PI / 2))
	for x: float in [2.6, 5.4]:
		k.cyl(Vector3(x, 0, 19.6), .06, .7, Kit.col(INK, .5)); k.cyl(Vector3(x, .7, 19.6), .48, .07, Kit.col(CREAM, .5), 16); k.lathe(Vector3(x, 1.0, 19.6), [[.03, -.3], [.03, 1.1]], Kit.col(CREAM), 6); k.lathe(Vector3(x, 2.05, 19.6), [[.95, 0], [.9, .06], [.35, .42], [0, .5]], Kit.col(MINT if x < 4 else MUST, .3), 10); solid(x - .4, 19.2, x + .4, 20.0, false)
	solid(0, 8, 1, 18); solid(43.4, 7, 44, 18)
	# Hotel rechts
	house(34, 7, 43.4, 18, 5.2, MINT, "e98a5b"); awning(35, 42.4, 2.7, 18, TEAL)
	for x: float in [35.6, 38.7, 41.8]: window(x, 4.0, 18.04, 1.1, 1.3)
	k.box(Vector3(38.7, 1.1, 18.04), Vector3(1.6, 2.1, .16), Kit.col(PLUM, .5), .1); window(36, 1.4, 18.04, 1.3, 1.2); window(41.4, 1.4, 18.04, 1.3, 1.2)
	k.box(Vector3(38.7, 5.6, 18.3), Vector3(5, 1.0, .3), Kit.col(PLUM, .5), .14, 2); sign_text("HOTEL NIX", Vector3(38.7, 5.58, 18.47), .78, Color(MUST))

func _street() -> void:
	for x: float in [12.4, 33, 43]: palm(x, 28.7, 3.4 + fmod(x, .7), x)
	palm(1.2, 28.7, 3.8, 1)
	for x: float in [5, 24.8, 38]: lamp(x, 20.55)
	for x: float in [8.5, 22, 36]: bench(x, 28.9, PI)
	for x: float in [16.2, 18.6, 25.6, 28]: tub(x, 19.0, TEAL if x < 22 else RED)
	# Hydrant, Eiswagen
	k.lathe(Vector3(31, 0, 20.4), [[.2, 0], [.2, .08], [.14, .1], [.14, .55], [.19, .58], [.15, .75], [.05, .85], [0, .87]], Kit.col(RED, .6), 12); k.cyl(Vector3(30.8, .42, 20.4), .06, .4, Kit.col(MUST, .6), 8, Basis(Vector3.FORWARD, PI / 2)); solid(30.7, 20.1, 31.3, 20.7, false)
	k.box(Vector3(28, .75, 28.7), Vector3(2.0, 1.0, 1.2), Kit.col(CREAM, .5), .25, 3); k.box(Vector3(28, .6, 28.7), Vector3(2.06, .3, 1.26), Kit.col(PINK, .5), .1, 2)
	for x: float in [27.2, 28.8]: k.cyl(Vector3(x, .25, 29.35), .27, .12, Kit.col(INK, .4), 14, Basis(Vector3.RIGHT, PI / 2))
	k.lathe(Vector3(28, 1.2, 28.7), [[.04, 0], [.04, 1.2]], Kit.col(CREAM), 6); k.lathe(Vector3(28, 2.35, 28.7), [[1.25, 0], [1.2, .07], [.4, .5], [0, .58]], Kit.col(PINK, .3), 10); solid(26.9, 28.0, 29.1, 29.4, false)
	# Hinterhof: Tonnen, Kisten, Hecke
	for i in 3: k.lathe(Vector3(16 + i * .95, 0, 2.0), [[.3, 0], [.36, .8], [.4, .82], [.4, .92], [.2, 1.0], [0, 1.02]], Kit.col([TEAL, MUST, PLUM][i], .5), 12); solid(15.6 + i * .95, 1.6, 16.4 + i * .95, 2.4, false)
	for e: Array in [[27, 2.2, .9], [28, 2.3, .8], [27.5, 2.2, .7]]: k.box(Vector3(e[0], e[2] / 2 + (.88 if e[0] == 27.5 else 0.0), e[1]), Vector3.ONE * e[2], Kit.col(WOOD), .07, 1, Basis(Vector3.UP, e[0]))
	solid(26.5, 1.7, 28.5, 2.8, false)
	for i in 9: k.ball(Vector3(33.6 + i * 1.1, .55, 1.9), Vector3(.72, .68, .55), Kit.col("4fa566" if i % 2 else "3f9157", .15), 10)
	solid(33, 1.4, 43.4, 2.4)
	for z: float in [9.0, 12.4]: k.box(Vector3(33.5, .5, z), Vector3(.8, 1.0, 1.4), Kit.col(TEAL if z < 10 else MUST, .5), .12, 2); solid(33, z - .8, 34, z + .8, false)

func _haus() -> void:
	floor_tiles(14.5, 12, 29.5, 17.5, .5 * 2.2, "f6efe0", "8fcfc4"); floor_tiles(19.5, 6, 23.5, 12, 1, "d9b98b", "caa673"); floor_tiles(14.5, 6.5, 19.5, 11.5, 1, "8f5e7c", "7d4f6c"); floor_tiles(24, 6.5, 29.5, 11.5, 1.1, "6f7f92", "5f6e82")
	# Außen: hinten und links bleiben hoch, vorne und rechts versinken beim Aufklappen
	row(14, 6, 20.5, 6.5, 3, wh, CREAM); row(22, 6, 30, 6.5, 4, wh, CREAM)
	row(14, 6.5, 14.5, 17.5, 5, wh, CREAM, 0, ["fenster", "", "fenster", "", "fenster"])
	row(14, 17.5, 20.5, 18, 4, wh, CREAM, 1.95, ["saeule", "fenster", "saeule", "fenster"]); row(23.5, 17.5, 30, 18, 4, wh, CREAM, 1.95, ["fenster", "saeule", "fenster", "saeule"])
	row(29.5, 6.5, 30, 17.5, 5, wh, CREAM, 1.95, ["", "riss", "", "fenster", "fenster"])
	# Innen niedrig, damit man in jeden Raum schaut
	row(14.5, 11.5, 20, 12, 3, 1.15, "e9c9a0"); row(22.5, 11.5, 29.5, 12, 4, 1.15, "8796a8"); row(19, 6.5, 19.5, 8.5, 1, 1.15, "e9c9a0"); row(19, 10, 19.5, 11.5, 1, 1.15, "e9c9a0")
	row(23.5, 6.5, 24, 8, 1, 1.15, "8796a8"); row(23.5, 10, 24, 11.5, 1, 1.15, "8796a8")
	# Einrichtung
	for x: float in [18.5, 25.5]: k.lathe(Vector3(x, 0, 15), [[.4, 0], [.4, .15], [.3, .22], [.28, 1.0], [.36, 1.08], [.36, 1.2], [0, 1.2]], Kit.col(CREAM, .5), 16); solid(x - .3, 14.7, x + .3, 15.3)
	k.box(Vector3(27.2, .5, 13.6), Vector3(4.0, 1.0, .8), Kit.col(WOOD, .4), .1, 2); k.box(Vector3(27.2, 1.03, 13.6), Vector3(4.2, .12, 1.0), Kit.col(TEAL, .7), .05, 2); solid(25, 13, 29.5, 14, false)
	for i in 3: k.box(Vector3(26 + i * 1.3, 1.2, 13.6), Vector3(.5, .3, .34), Kit.col(INK, .6), .05); k.box(Vector3(26 + i * 1.3, 1.24, 13.78), Vector3(.36, .2, .04), Kit.col(MINT, .8), .01)
	k.box(Vector3(22, .03, 15), Vector3(3.4, .05, 4.4), Kit.col(RED, .1), .02); k.box(Vector3(22, .045, 15), Vector3(2.9, .05, 3.9), Kit.col("e8705c", .1), .02)
	bench(16.2, 13, 0); tub(15.2, 16.8, MUST); tub(28.8, 16.8, MUST)
	k.box(Vector3(16.2, .45, 9.2), Vector3(1.7, .9, 1.0), Kit.col(WOOD, .4), .1, 2); k.box(Vector3(16.2, 1.02, 9.1), Vector3(.7, .4, .1), Kit.col(INK, .6), .04); solid(15.3, 8.7, 17.1, 9.7, false)
	for i in 3: k.box(Vector3(15.2 + i * .85, .75, 6.9), Vector3(.8, 1.5, .6), Kit.col([MINT, SKY, PINK][i], .4), .06); solid(14.7, 6.5, 17.4, 7.3, false)
	for z: float in [7.0, 10.9]:
		for i in 5: k.box(Vector3(25 + i, .6, z - .15), Vector3(.94, 1.2, .5), Kit.col("a9b6c4", .7), .05); k.cyl(Vector3(25 + i, .7, z + .1), .09, .06, Kit.col(MUST, .8), 8, Basis(Vector3.RIGHT, PI / 2))
	solid(24.5, 6.5, 29.5, 7.1, false); solid(24.5, 10.6, 29.5, 11.5, false)
	_lid()

func _lid() -> void:
	lid = Node3D.new(); add_child(lid); var q := Kit.new()
	q.box(Vector3(0, .14, 0), Vector3(16.8, .36, 12.8), Kit.col("fff6e4", .3), .14, 3); q.box(Vector3(0, .5, 0), Vector3(16.2, .5, 12.2), Kit.col(CREAM, .2), .14, 2); q.box(Vector3(0, .74, 0), Vector3(15.3, .1, 11.3), Kit.col("dfc9a4", .1), .04)
	q.ball(Vector3(-3.6, .7, -1), Vector3(2.4, 1.7, 2.4), Kit.col("7cc4cf", .95), 20)
	for i in 6: q.box(Vector3(-3.6, .7, -1) + Basis(Vector3.UP, i * PI / 6) * Vector3(0, .85, 0), Vector3(4.9, 1.8, .1), Kit.col(CREAM), .04, 1, Basis(Vector3.UP, i * PI / 6), Vector2(.35, 1))
	q.box(Vector3(4.4, 1.1, -2.6), Vector3(2.0, .9, 1.4), Kit.col("a9b6c4", .5), .12, 2); q.cyl(Vector3(4.4, 1.5, -2.6), .45, .12, Kit.col(INK, .4), 14)
	# Riesenmünze als Wahrzeichen
	q.box(Vector3(0, 1.05, 5.5), Vector3(7.4, 1.1, .5), Kit.col(TEAL, .5), .2, 3); q.cyl(Vector3(0, 3.0, 5.25), 1.35, .5, Kit.col(MUST, .85), 28, Basis(Vector3.RIGHT, PI / 2), .12); q.cyl(Vector3(0, 3.0, 5.55), 1.05, .26, Kit.col("ffce57", .85), 28, Basis(Vector3.RIGHT, PI / 2), .05)
	q.box(Vector3(0, .1, 6.7), Vector3(4.4, .3, 1.5), Kit.col(TEAL, .5), .12, 2)
	var nd := q.node(); lid.add_child(nd); lid.position = mitte + Vector3(0, wh, 0)
	sign_text("BANK AM KAI", Vector3(0, 1.02, 5.77), .92, Color(CREAM), lid); sign_text("€", Vector3(0, 2.95, 5.83), 1.9, Color("8a4a08"), lid)

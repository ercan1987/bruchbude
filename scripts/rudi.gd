class_name Rudi
extends Node3D
## Waschbär Rudi: läuft mit, schnappt sich Beute in der Nähe und bringt sie zum Auto. Wachen halten ihn für Tierwelt
var g: Game
var state := "folgt"              # folgt, holt, bringt
var way := PackedVector3Array()
var look := 0.0
var hat := -1
var ziel := -1
var body := Node3D.new()
var tail: Node3D
var legs: Array[Node3D] = []
var _t := 0.0
var _re := 0.0
var _such := 0.0
static func form(k: Kit) -> void:
	var a := Kit.col("8a8f98", .2); var d := Kit.col("33363f", .3); var w := Kit.col("f1ece0", .3)
	k.ball(Vector3(0, .36, -.02), Vector3(.23, .24, .32), a, 12); k.ball(Vector3(0, .62, .26), Vector3(.24, .2, .21), a, 12); k.ball(Vector3(0, .57, .43), Vector3(.1, .08, .12), w, 9); k.ball(Vector3(0, .6, .545), Vector3(.04, .035, .035), d, 7)
	for s: float in [-1, 1]: k.ball(Vector3(s * .1, .65, .4), Vector3(.1, .065, .07), d, 9, Basis(Vector3.BACK, -s * .35)); k.ball(Vector3(s * .095, .665, .455), Vector3(.032, .04, .02), Kit.col("ffffff", .8), 7); k.ball(Vector3(s * .17, .8, .22), Vector3(.075, .085, .04), d, 8)
	k.lathe(Vector3(0, .46, .16), [[.17, -.03], [.2, 0], [.17, .03]], Kit.col(City.RED, .5), 12, Basis(Vector3.RIGHT, .8))
func _ready() -> void:
	body.add_child(Kit.stueck(Kit.lager("rudi", form))); add_child(body)
	tail = Kit.stueck(Kit.lager("rudi_schweif", func(k: Kit) -> void: for i in 6: k.ball(Vector3(0, i * .06, -i * .12), Vector3(.1, .1, .1) * (1.0 + sin(i * .6) * .35), Kit.col("33363f" if i % 2 else "a4a8b0", .2), 8))); tail.position = Vector3(0, .38, -.3); body.add_child(tail)
	for i in 4: var n := Kit.stueck(Kit.lager("rudi_bein", func(k: Kit) -> void: k.ball(Vector3(0, .08, .02), Vector3(.07, .12, .09), Kit.col("33363f", .3), 7))); add_child(n); legs.append(n)
func _go(p: Vector3) -> void: way = g.city.path(position, p); _re = .4
func _process(dt: float) -> void:
	dt = minf(dt, .05); _t += dt; if g.state != "spiel": return
	_re -= dt; _such -= dt; var sp := 0.0
	match state:
		"folgt":
			var z := g.me.position - Vector3(sin(g.fig.face), 0, cos(g.fig.face)) * 1.3; var w := position.distance_to(g.me.position)
			if w > 1.8: sp = 5.2; if _re <= 0: _go(z)
			if _such <= 0 and g.clock > 4: _such = .5; _suche()
		"holt":
			sp = 4.8; var l := g.loot[ziel]
			if l.has("mine"): state = "folgt"
			elif position.distance_to(l.at) < .8: l.mine = true; hat = ziel; l.node.reparent(body); l.node.position = Vector3(0, .62, -.12); l.node.scale = Vector3.ONE * .7; state = "bringt"; Sfx.play("beute", -3, 1.4); g.city.genommen(l); _go(g.city.auto + Vector3(0, 0, -1.7))
			elif _re <= 0: _go(l.at); if way.is_empty() or way[-1].distance_to(l.at) > 1: state = "folgt"
		"bringt":
			sp = 4.0 + .4 * Kasse.stufe("rudi")
			if position.distance_to(g.city.auto) < 2.8: g.ins_auto(g.loot[hat].node, int(g.loot[hat].worth), g.loot[hat].kind); g.hud.pop(position + Vector3(0, 1, 0), "Rudi!", int(g.loot[hat].worth)); hat = -1; state = "folgt"
			elif way.is_empty() and _re <= 0: _go(g.city.auto + Vector3(0, 0, -1.7))
	if way.size() and sp > 0:
		var d := way[0] - position; d.y = 0
		if d.length() < .12: way.remove_at(0)
		else: position += d.normalized() * minf(d.length(), sp * dt); look = lerp_angle(look, atan2(d.x, d.z), 1 - exp(-12 * dt))
	else: sp = 0
	rotation.y = look; var m := minf(1, sp / 3); var a := _t * (3 + sp * 4); body.position.y = absf(sin(a)) * .1 * m; body.rotation.x = sin(a) * .1 * m; tail.rotation.y = sin(_t * 4) * .4
	for i in 4: var s := a + (0.0 if i in [0, 3] else PI); legs[i].position = Vector3(-.14 if i % 2 == 0 else .14, maxf(0, sin(s)) * .13 * m, (.2 if i < 2 else -.24) + cos(s) * .13 * m)
## Nächstes Teil, das er tragen kann und erreicht
func _suche() -> void:
	var bd := 7.0 + 2.0 * Kasse.stufe("rudi"); ziel = -1
	for i in g.loot.size():
		var l := g.loot[i]; if l.has("mine") or l.has("fest") or l.kind in ["nase", "klo", "ei"] or not l.node.visible: continue
		var w := position.distance_to(l.at); if w < bd: var q := g.city.path(position, l.at); if q.size() and q[-1].distance_to(l.at) < .8: bd = w; ziel = i
	if ziel >= 0: state = "holt"; _go(g.loot[ziel].at)

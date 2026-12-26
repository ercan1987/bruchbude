class_name Streife
extends Fahrt
## Dieselbe Straße, andere Seite: Im Streifenwagen Gauner einholen, rammen und stoppen, bevor die Tischkante kommt
var trupp: Array = []
var gestoppt := 0
var entwischt := 0
var kopfgeld := 0
var sauber := 0.0                 # so lange ohne Unfall
var netze := 0
var _pause := 1.2
var _hubi := 8.0
var _grund := ""
var _lampe: ShaderMaterial
const HP := {"limo": 3, "roller": 2, "seifer": 3, "laster": 5, "doppel": 3, "torte": 4, "rakete": 4, "panzer": 7, "boss": 9}

func _init() -> void:
	hud.free(); hud = StreifeHud.new(); var p := Game.plan; d = {"plan": p, "ort": p.strecke, "drehs": p.drehs, "beute": 0, "trick": 0, "alarm": true, "wellen": 0, "seife": 0, "zeit": 0.0, "ziel": true}
func _ready() -> void: Kasse.lade(); seed(int(d.plan.saat)); set_meta("bude", true); trupp = (d.plan.trupps as Array).duplicate(); super()
func _spruch() -> String: return str(Levels.neues(d.plan)[4]) if d.plan.neu != "" else str(d.plan.ziel.text) + "!"
func _vorrat() -> void:
	var n: int = d.plan.n; voll = 4 + Kasse.stufe("polster"); saecke = voll; laenge = float(d.plan.laenge); seife = 0
	netze = (1 + int(h * 2) if n >= 2 else 0) + Kasse.stufe("netz"); raketen = (1 + int(h * 2) if n >= 3 else 0) + Kasse.stufe("sirene")
func _wagen() -> void:
	wagen = Car.make(City.CREAM, "polizei"); wagen.gelenkt = true; wagen.rotation.y = PI / 2; auto.add_child(wagen); add_child(auto); _lampe = (wagen.lamp as MeshInstance3D).material_override; _kopien.append(_lampe)
	if Kasse.hat("stange"): var q := Kit.stueck(Kit.lager("stossstange", func(k: Kit) -> void: k.box(Vector3(0, .5, -1.95), Vector3(1.9, .4, .3), Kit.col("a9b6c4", .85), .12, 2); for i in 4: k.lathe(Vector3(-.66 + i * .44, .5, -2.05), [[.14, 0], [0, .34]], Kit.col("f0aa28", .8), 8, Basis(Vector3.RIGHT, -PI / 2)))); auto.add_child(q)
	for q: float in [-.5, .5]: var f := Kit.stueck(Kram.netz("flamme"), false); f.position = Vector3(q, .55, 2.2); f.visible = false; auto.add_child(f); flammen.append(f)
	if dr("dunkel") or d.ort == 2:
		var l := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(8, 22); l.mesh = pm; l.position = Vector3(0, .14, -9); var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/schein.gdshader"); sm.set_shader_parameter("col", Color(1, .84, .5, .42)); l.material_override = sm; l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; auto.add_child(l)
func _planen() -> void: _strecke(); plan.sort_custom(func(a: Dictionary, b2: Dictionary) -> bool: return a.s < b2.s); _neu("tor", laenge, 0, {"netz": "tor", "w": 0.0})

## Fahrzeuge der Gauner, auch für die Levelkarte
static func gaunerwagen(art: String, boss := "ente") -> Car:
	var farbe: String = {"limo": "3a3f4c", "seifer": "8fd8ee", "laster": "b06a2c", "doppel": "b9a2d0", "torte": "ff9fb8", "rakete": "dc4a3a", "panzer": "7f9a5a", "boss": "3a2a4a"}.get(art, "3a3f4c"); var c: Car
	if art == "roller":
		c = Car.new(); c.hull = Node3D.new(); c.add_child(c.hull); c.hull.add_child(Kit.stueck(Kit.lager("roller", func(k: Kit) -> void: var r := Kit.col("2fb39a", .7); k.box(Vector3(-.1, .42, 0), Vector3(1.3, .2, .42), r, .08, 2); k.box(Vector3(-.5, .78, 0), Vector3(.7, .5, .5), r, .16, 3); k.box(Vector3(-.5, 1.06, 0), Vector3(.72, .12, .44), Kit.col(City.INK, .4), .05, 1); k.box(Vector3(.62, .9, 0), Vector3(.12, 1.1, .4), r, .05, 1, Basis(Vector3.BACK, .25)); k.box(Vector3(.5, 1.46, 0), Vector3(.1, .1, .9), Kit.col(City.INK, .4), .04, 1); k.ball(Vector3(.72, 1.15, 0), Vector3.ONE * .14, Kit.col("fff0c2", 1.0), 9))))
		for x: float in [-.6, .72]: var w2 := Kit.new(); w2.cyl(Vector3(0, 0, -.1), .32, .2, Kit.col(City.INK, .4), 14, Basis(Vector3.RIGHT, PI / 2), .06); w2.cyl(Vector3(0, 0, -.12), .14, .24, Kit.col(City.CREAM, .7), 6, Basis(Vector3.RIGHT, PI / 2)); var n := w2.node(); n.position = Vector3(x, .32, 0); c.add_child(n); c.wheels.append(n)
		var f := Figure.make({"coat": "8a3f4a", "mask": "2a2f3f", "hat": "helm", "hatc": "2fb39a", "scarf": "f0aa28", "glove": "2a2f3f", "fat": .8}); f.position = Vector3(-.4, .62, 0); f.scale = Vector3.ONE * .9; f.face = PI / 2; f.rotation.y = PI / 2; c.hull.add_child(f)
	else: c = Car.make(farbe, "flucht" if art == "limo" else "")
	c.gelenkt = true
	if art != "doppel_frei": c.hull.add_child(Kit.stueck(Kit.lager("ladung_%s_%s" % [art, boss if art == "boss" else ""], _ladung.bind(art, boss))))
	return c
static func _ladung(k: Kit, art: String, boss: String) -> void:
	var sack := func(p: Vector3, g: float) -> void: k.lathe(p, [[0, 0], [.26 * g, .02], [.34 * g, .16 * g], [.3 * g, .38 * g], [.12 * g, .54 * g], [.09 * g, .58 * g], [.17 * g, .68 * g], [0, .66 * g]], Kit.col("cda96d", .15), 11)
	match art:
		"limo", "doppel": for p: Vector3 in [Vector3(-.5, 1.66, -.3), Vector3(.2, 1.66, .3), Vector3(-.4, 1.66, .35)]: sack.call(p, 1.15)
		"roller": sack.call(Vector3(-1.0, .9, 0), 1.0)
		"seifer":
			k.box(Vector3(-.1, 1.75, 0), Vector3(2.3, .5, 1.5), Kit.col("ffffff", .85), .22, 3); for i in 12: k.ball(Vector3(-.1 + cos(i * 2.4) * .28 * sqrt(i), 2.1 + (i % 4) * .14, sin(i * 2.4) * .18 * sqrt(i)), Vector3.ONE * (.2 + .06 * (i % 3)), Kit.col("eefaff", .9), 8)
		"laster": k.box(Vector3(-.75, 1.7, 0), Vector3(2.4, 1.9, 1.9), Kit.col("d9a066", .2), .1, 2); for x: float in [-1.5, 0.0]: k.box(Vector3(x, 1.7, 0), Vector3(.16, 1.96, 1.96), Kit.col("a87040", .2), .03, 1); k.box(Vector3(-.75, 2.9, .2), Vector3(.8, .6, .8), Kit.col("c98f58", .2), .07, 1, Basis(Vector3.UP, .3))
		"torte": k.cyl(Vector3(-.15, 1.62, 0), .95, .3, Kit.col("d99a5c", .3), 20); k.lathe(Vector3(-.15, 1.9, 0), [[.9, 0], [.86, .28], [.5, .5], [0, .56]], Kit.col("fffaf0", .5), 20); for i in 6: k.ball(Vector3(-.15 + cos(i * 1.05) * .62, 2.3, sin(i * 1.05) * .62), Vector3.ONE * .13, Kit.col("dc4a3a", .8), 8)
		"rakete": for z: float in [-.62, .62]: var b := Basis(Vector3.BACK, PI / 2); k.lathe(Vector3(-1.7, 1.35, z), [[.2, 0], [.27, -.2], [.27, -1.5], [.18, -2.0], [0, -2.4]], Kit.col("f4e6cb", .6), 14, b); k.lathe(Vector3(-1.7, 1.35, z), [[.28, -.4], [.29, -.5], [.29, -.8], [.28, -.9]], Kit.col("f0aa28", .7), 14, b)
		"panzer":
			for i in 5: for z: float in [-.95, .95]: k.box(Vector3(-1.4 + i * .7, .8, z), Vector3(.72, .8, .36), Kit.col(["f2a59b", "9fd8bd", "f0aa28", "8cc7e0"][(i + int(z > 0)) % 4], .25), .16, 3)
			for i in 3: k.box(Vector3(-.7 + i * .7, 1.75, 0), Vector3(.72, .42, 1.3), Kit.col(["8cc7e0", "f2a59b", "9fd8bd"][i], .25), .18, 3)
			for z: float in [-.45, .45]: k.box(Vector3(1.75, .8, z), Vector3(.4, .7, .85), Kit.col("f0aa28", .25), .17, 3); k.box(Vector3(-1.8, .8, z), Vector3(.4, .7, .85), Kit.col("9fd8bd", .25), .17, 3)
		"boss":
			k.box(Vector3(-.2, 1.5, 0), Vector3(2.9, .3, 1.9), Kit.col("f0aa28", .6), .1, 2)
			# Grimmige Augen nach hinten, damit man weiß, mit wem man es zu tun hat
			for z: float in [-.46, .46]: k.ball(Vector3(-1.62, 1.86, z), Vector3(.2, .34, .36), Kit.col("ffffff", .7), 12); k.ball(Vector3(-1.79, 1.82, z * .82), Vector3(.08, .15, .15), Kit.col("22262f", .7), 9); k.box(Vector3(-1.78, 2.2, z), Vector3(.14, .14, .72), Kit.col(City.INK, .4), .04, 1, Basis(Vector3.RIGHT, -signf(z) * .42))
			var g: float = {"farbtopf": .62, "wecker": .62, "tasse": .6, "koffer": .92, "stieleis": .56}.get(boss, .5); k.tf = Transform3D(Basis(Vector3.UP, PI / 2).scaled(Vector3.ONE * g), Vector3(-.2, 1.64, 0)); if boss == "ente": k.tf = Transform3D(Basis(Vector3.UP, PI / 2), Vector3(-.2, 1.64, 0)); Kram.form(k, boss, .95)
			else: Kram.form(k, boss)
			k.tf = Transform3D.IDENTITY

# ---------- Regeln ----------
func ziel_da() -> bool: return gestoppt >= int(d.plan.ziel.wert) if d.plan.ziel.art == "stopp" else flagge
var flagge := false               # Boss gestoppt
func geschafft() -> bool: return ziel_da() and saecke >= 0 and _grund == ""
func punkte() -> int: return kopfgeld + trick
func grundtempo() -> float: return 19.0 + 5.5 * h + .45 * Kasse.stufe("motor")
func frech(t0: String, eur: int, p: Vector3) -> void:
	kette = kette + 1 if kette_t > 0 else 1; kette_t = 6.0; var m := mini(kette, 5); var w2 := clampi(eur * m, 0, maxi(0, int(maxf(8000, float(d.plan.total) * .45)) - trick)); trick += w2; hud.pop(p + Vector3(0, 1.4, 0), t0, w2, m if w2 > 0 else 0); Sfx.play("kasse", -5, 1 + m * .07)
func aktive() -> Array: return cops.filter(func(c: Dictionary) -> bool: return c.st != "raus" and not c.fremd)

func _ankunft(_dt: float) -> void:
	if state != "los": return
	if trupp.is_empty() and aktive().is_empty() and cops.all(func(c: Dictionary) -> bool: return c.fremd or c.t < 1.2): state = "jubel"; Sfx.play("sieg"); Sfx.song(""); hud.say("Alle gestoppt!" if entwischt == 0 else "Feierabend!", 3)
	elif s > laenge - 34:
		for c in aktive(): entwischt += 1
		entwischt += trupp.size(); trupp.clear(); state = "jubel" if ziel_da() else "gestoppt"; Sfx.song(""); if ziel_da(): Sfx.play("sieg"); hud.say("Geschafft!", 3)
		else: _grund = "Über die Kante!"; Sfx.play("pech"); hud.say("Sie sind über die Tischkante entwischt.", 3)
## Unfall: Beule, und die Gauner gewinnen Abstand
func _treffer(t0: String) -> void:
	if schutz > 0 or turbo > 0 or state != "los": return
	schutz = 1.5; kette = 0; kette_t = 0; sauber = 0; shake = 1.0; v *= .5; Sfx.play("crash", 4); zittern(90); saecke -= 1; hud.pop(auto.position + Vector3(0, 1.5, 0), t0); for i in 5: _funken(auto.position + Vector3(0, .6, -1))
	for c in cops: if c.st != "raus": c.lead += 5.0 + 3.0 * h
	if saecke <= 0: saecke = 0; state = "gestoppt"; _grund = "Auto kaputt!"; Sfx.song(""); Sfx.play("pech"); hud.say("Das Auto braucht eine Pause.", 3); puff(auto.position, 12, 1.4)
	elif saecke == 1: hud.say("Noch eine Beule, dann ist Schluss!", 2)

# ---------- Werkzeug ----------
func wirf_seife() -> void:
	if netze <= 0 or state != "los": return
	var z: Dictionary = {}; for c in aktive(): if c.lead < 44 and c.netz <= 0 and (z.is_empty() or c.lead < z.lead): z = c
	if z.is_empty(): hud.say("Kein Gauner in Reichweite.", 1.2); return
	netze -= 1; Sfx.play("hepp", 1, .8); var n := Kit.stueck(Kram.netz("fangnetz")); add_child(n); n.scale = Vector3.ONE * .3; var tw := n.create_tween()
	tw.tween_method(func(k: float) -> void: n.position = auto.position.lerp((z.node as Node3D).position if is_instance_valid(z.node) else auto.position, k) + Vector3(0, 1.2 + sin(k * PI) * 2.5, 0); n.scale = Vector3.ONE * lerpf(.3, 1.0, k); n.rotation.y += .2, 0.0, 1.0, .42)
	tw.tween_callback(func() -> void:
		if z.st == "raus" or not is_instance_valid(z.node): n.queue_free(); return
		z.netz = 3.2 + .3 * Kasse.stufe("netz"); n.reparent(z.node); n.position = Vector3(0, 1.0, 0); n.rotation = Vector3.ZERO; z.netz_n = n; Sfx.play("magnet", 0, .8); frech("Im Netz!", 300, (z.node as Node3D).position))
func zuende() -> void:
	if raketen <= 0 or turbo > 0 or state != "los": return
	raketen -= 1; _boost(1.9 + .1 * Kasse.stufe("sirene")); Sfx.play("tuut", 0, 1.2); hud.say("Platz da!", 1.2)
	for o in dinge: if o.art == "auto" and o.s > s - 4 and o.s < s + 80: o.weicht = 6.6 * (1.0 if o.x > 0 or (o.x == 0 and randf() < .5) else -1.0)

# ---------- Gauner ----------
func _gauner_hin(art: String) -> void:
	var l := [false]; if art == "doppel": l = [false, true, true]; l.shuffle()
	for i in l.size():
		var n := Node3D.new(); var c := gaunerwagen(art if not l[i] else "doppel_frei", str(d.plan.get("boss", "ente"))); if l[i]: (c as Node3D).queue_free(); c = Car.make("b9a2d0"); c.gelenkt = true
		c.rotation.y = PI / 2; n.add_child(c); add_child(n); var hp: float = 1.0 if l[i] else 2.0 if d.plan.n == 1 else float(HP[art]) + (int(h * 1.5) if art == "roller" else int(h * 4.5)) + (h * 6 if art == "boss" else 0.0); if art == "boss": n.scale = Vector3.ONE * 1.32
		cops.append({"node": n, "car": c, "art": art, "s": s + 46.0, "x": (i - (l.size() - 1) * .5) * 3.6 if l.size() > 1 else randf_range(-3, 3), "vx": 0.0, "y": 0.0, "vy": 0.0, "st": "faehrt", "t": randf_range(.6, 1.6), "seite": 1.0, "hp": hp, "max": hp, "lead": 27.0 + 5.0 * h + i * 1.4, "zx": 0.0, "schutz": 0.0, "wurf": randf_range(1.2, 2.4), "netz": 0.0, "fremd": l[i], "zisch": 0.0, "dumm": {}, "bremst": 0.0, "nr": 0})
	if art == "boss": hud.say(str(d.plan.name) + "!", 2.6); Sfx.play("tuut", 2, .6)
	elif d.plan.neu == art or gestoppt + entwischt == 0: Sfx.play("reifen", -4)
func _raus(c: Dictionary, t0: String, _eur: int) -> void: _schaden(c, 1.0, t0)
func _schaden(c: Dictionary, m: float, t0: String) -> void:
	if c.st == "raus" or c.schutz > 0: return
	var n: Node3D = c.node
	if c.fremd: c.fremd = true; c.st = "raus"; c.t = 1.6; c.vy = 3.0; c.vx = signf(c.x - x + .01) * 8; trick = maxi(0, trick - 500); hud.pop(n.position + Vector3(0, 1.6, 0), "Falscher Wagen!"); Sfx.play("noot", 1); kette = 0; return
	c.hp -= m; c.schutz = .75; Sfx.play("crash", 1, 1.15); shake = maxf(shake, .45); lupe(.07, .35); zittern(40); for i in 5: _funken(n.position + Vector3(randf_range(-.6, .6), .6, 1.4))
	var hu: Node3D = (c.car as Car).hull; hu.scale = Vector3(.82, 1.14, 1.1); create_tween().tween_property(hu, "scale", Vector3.ONE, .35).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	if c.art == "boss" and c.hp <= c.max * .5 and not c.has("halb"): c.halb = true; hud.say("Gleich hat er genug!", 2); if saecke < voll: saecke += 1; hud.pop(auto.position + Vector3(0, 1.4, 0), "Beule raus!")
	if c.hp > 0.01:
		frech(t0, 150, n.position); _erscheint({"art": "muenze", "s": c.s + 6, "x": clampf(c.x + randf_range(-2, 2), -5, 5), "w": 1.0, "l": 1.0, "h": 2.0, "y": 0.0, "v": 0.0, "netz": "muenze"}); return
	c.st = "raus"; c.t = 2.2; c.vy = 7.0; c.vx = signf(c.x - x + .01) * 9; gestoppt += 1; var w2 := int(int(d.plan.kopf) * float(Dienstplan.WERT_AUTO[c.art])); kopfgeld += w2; hud.pop(n.position + Vector3(0, 2.2, 0), "Boss gestoppt!" if c.art == "boss" else "Gestoppt!", w2); geld(n.position, 9, 6); Sfx.play("kasse", 2); if c.art == "boss": flagge = true; lupe(.5, .3); shake = 1.2; geld(n.position, 16, 9)
	if gestoppt == int(d.plan.ziel.wert) and d.plan.ziel.art == "stopp": Sfx.play("sieg", -6); hud.ziel_t = 2.2
	if saecke < voll and c.art != "boss": saecke += 1; hud.pop(auto.position + Vector3(0, 1.4, 0), "Beule raus!")
	for e in cops: if e.fremd: e.st = "raus"; e.t = 2.0; e.vx = signf(e.x + .01) * 6; e.vy = 0.0
func _entwischt(c: Dictionary) -> void:
	cops.erase(c); (c.node as Node3D).queue_free(); if c.fremd: return
	entwischt += 1; hud.say("Einer ist entwischt!", 2); Sfx.play("noot", 0, .7); if c.art == "boss" or (d.plan.ziel.art == "stopp" and int(d.plan.koepfe) - entwischt < int(d.plan.ziel.wert)): state = "gestoppt"; _grund = "Entwischt!"; Sfx.song(""); Sfx.play("pech")

func _versperrt(q: float, von: float, bis: float, c: Dictionary) -> bool:
	for o in dinge: if o.art in ["klotz", "rolle", "auto", "turm", "huetchen", "kiste"] and o.s > von and o.s < bis and absf(o.x - q) < o.w + 1.15 and not c.dumm.get(o.get("id", 0), false): return true
	return false
func _cops(dt: float) -> void:
	sauber += dt; _pause -= dt; if _lampe: _lampe.set_shader_parameter("glow", .9 if fmod(clock, .36) < .18 else 0.0)
	if state == "los" and trupp.size() and _pause <= 0 and aktive().size() < int(d.plan.gleich) and s < laenge - 120: _gauner_hin(trupp.pop_front()); _pause = maxf(.9, 3.0 - 2.0 * h)
	if Kasse.hat("hubi") and state == "los": _hubi -= dt; if _hubi <= 0: _farbbeutel()
	for c in cops.duplicate():
		var n: Node3D = c.node; c.t -= dt; c.schutz = maxf(0, c.schutz - dt)
		if c.st == "raus":
			c.s += v * .55 * dt; c.x += c.vx * dt; c.vy -= 20 * dt; c.y = maxf(0, c.y + c.vy * dt); n.rotation += Vector3(3, 9, 5) * dt; n.scale = Vector3.ONE * clampf(c.t * 2, .01, 1); n.position = Vector3(c.x, c.y, -c.s); if c.t <= 0: cops.erase(c); n.queue_free()
			continue
		var gross := 1.35 if c.art == "boss" else .7 if c.art == "roller" else 1.0; var netz: bool = c.netz > 0
		if netz: c.netz -= dt; if c.netz <= 0 and is_instance_valid(c.get("netz_n")): (c.netz_n as Node3D).queue_free()
		# Abstand: sauber fahren holt auf, Unfälle kosten Meter
		var hol := 2.5 + .3 * Kasse.stufe("motor") + .4 * minf(sauber, 6) + (8.0 if turbo > 0 else 0.0) + (7.5 if netz else 0.0) - 2.0 * h; if schutz > .2: hol = -4.0
		c.zisch = maxf(0, c.zisch - dt); if c.art == "rakete" and c.lead < 6.5 and c.zisch <= 0 and not netz and turbo <= 0: c.zisch = 5.5; c.lead += 1; c.schub = .7; Sfx.play("turbo", -4, 1.2); hud.pop(n.position + Vector3(0, 1.6, 0), "Zisch!")
		if c.get("schub", 0.0) > 0: c.schub -= dt; hol = -22.0
		if c.bremst > 0:
			c.bremst -= dt; hol = 0.0 if c.bremst > .75 else 26.0
			if c.bremst <= 0: c.lead += 6
		if state == "los": c.lead = maxf(2.9 * gross if c.schutz > 0 else 1.6, c.lead - hol * dt)
		else: c.lead += 9 * dt
		c.s = lerpf(c.s, s + c.lead, 1 - exp(-7 * dt)) if c.s < s + c.lead + 30 else s + c.lead
		if c.lead > 52 and state == "los": _entwischt(c); continue
		# Ausweichen: Hindernissen und dem Streifenwagen
		if c.t <= 0:
			c.t = randf_range(.75, 1.5) - .45 * h; var dx0: float = c.x - x
			if c.lead < 10 and absf(dx0) < 2.2 and not netz: c.zx = clampf(x + (signf(dx0 + randf_range(-.5, .5)) if absf(x) < 3.4 else -signf(x)) * randf_range(2.8, 4.6), -4.9, 4.9)
			elif randf() < .6: c.zx = randf_range(-4.4, 4.4)
		if _versperrt(c.zx, c.s + 1, c.s + 17, c):
			for o in dinge: if o.s > c.s + 1 and o.s < c.s + 17 and not o.has("id"): o.id = randi(); c.dumm[o.id] = randf() < .16 - .1 * h
			var bd := 99.0; var zq: float = c.zx; for i in 9: var q := -4.8 + i * 1.2; if not _versperrt(q, c.s + 1, c.s + 17, c) and absf(q - c.x) < bd: bd = absf(q - c.x); zq = q
			c.zx = zq
		var qv: float = (3.8 + 3.2 * h) * (1.5 if c.art == "roller" else .7 if c.art in ["laster", "panzer", "boss"] else 1.0) * (.35 if netz else 1.0); var alt_x: float = c.x; c.x = move_toward(c.x, c.zx, qv * dt); c.vx = (c.x - alt_x) / maxf(dt, .001)
		# Schranken überspringen, Kisten und Klötze tun auch Gaunern weh
		for o in dinge.duplicate():
			if o.art == "sperre" and o.s > c.s and o.s < c.s + 8 and c.y <= 0: c.vy = 10.5
			elif o.art in ["klotz", "auto", "rolle", "turm"] and absf(o.s - c.s) < o.l + 1.4 and absf(o.x - c.x) < o.w + .65 * gross and c.y < 1: dinge.erase(o); _weg_damit(o, 9); if c.lead < 45 and not c.fremd: _schaden(c, 1.0, "Blechschaden!"); c.lead = maxf(3, c.lead - 4)
		if c.y > 0 or c.vy > 0: c.vy -= 22 * dt; c.y = maxf(0, c.y + c.vy * dt); if c.y == 0: c.vy = 0.0
		if state == "los" and not netz and not c.fremd: _angriff(c, dt)
		# Berührung
		var dx: float = c.x - x; var tief: float = 3.1 * gross
		if state == "los" and absf(dx) < 1.35 + .4 * gross and absf(c.s - s) < tief and y < 1.4 and c.st != "raus":
			if c.bremst > 0 and c.bremst < .75: c.bremst = 0.0; c.lead += 8; _treffer("Ausgebremst!")
			elif c.schutz <= 0:
				var hart := 1.0 + .35 * Kasse.stufe("stange") + (1.0 if turbo > 0 else 0.0); _schaden(c, hart, ["Dotz!", "Rumms!", "Beule!", "Zack!"].pick_random()); if c.st != "raus" and not c.fremd: c.lead += 7.0 + 3.0 * h; c.t = 0.0
				vx = -signf(dx + .01) * 4; v *= .93
		if c.st == "raus": continue
		n.position = Vector3(c.x, c.y, -c.s); n.rotation.y = lerpf(n.rotation.y, clampf(-c.vx * .045, -.4, .4), 1 - exp(-9 * dt)); n.rotation.z = sin(clock * 38) * .06 if netz or c.bremst > .75 else 0.0; for q: Node3D in (c.car as Car).wheels: q.rotation.z -= v * dt / .36
	Sfx.loop("sirene", state == "los", -27)

func _angriff(c: Dictionary, dt: float) -> void:
	c.wurf -= dt; if c.wurf > 0 or c.lead < 6 or c.lead > 30: return
	var art: String = c.art; if art == "boss": c.nr += 1; art = ["laster", "seifer", "bremst", "torte"][int(c.nr) % 4]
	match art:
		"seifer": _erscheint({"art": "pfuetze", "s": c.s - 2.4, "x": c.x, "w": 1.7, "l": 1.6, "h": 2.0, "y": 0.0, "v": 0.0, "netz": "", "gr": 1.05}); Sfx.play("plopp", -2, 1.4); c.wurf = randf_range(1.5, 2.6) - .7 * h
		"laster": for i in (2 if c.art == "boss" and h > .3 else 1): _erscheint({"art": "kiste", "s": c.s - 3.0, "x": clampf(c.x + (i * 2 - 1) * 2.2 if c.art == "boss" and h > .3 else c.x, -5, 5), "w": .75, "l": .7, "h": 1.5, "y": 0.0, "v": 5.0, "netz": "kiste"})
		"torte": _erscheint({"art": "torte", "s": c.s - 2.0, "x": c.x, "w": 1.0, "l": 1.0, "h": 3.0, "y": 2.0, "v": v - 11.0, "netz": "tortenwurf", "gr": 1.5}); Sfx.play("hepp", -3, 1.3); c.wurf = randf_range(2.2, 3.4) - .8 * h
		"bremst": c.bremst = 1.5; hud.pop((c.node as Node3D).position + Vector3(0, 3, 0), "Achtung!"); Sfx.play("reifen", 0, .7)
		_: return
	if art == "laster": Sfx.play("kegel", -2, .8); c.wurf = randf_range(1.3, 2.3) - .5 * h
	if c.art == "boss": c.wurf = randf_range(1.8, 2.8) - .7 * h
func _extra(o: Dictionary, rel: float, dt: float) -> void:
	var n: Node3D = o.node
	match str(o.art):
		"kiste":
			o.v = move_toward(o.v, 0, dt * 9); o.s += o.v * dt; n.position.z = -o.s; n.rotation.y += o.v * dt * .4
			if absf(rel) < o.l + 1.5 and absf(x - o.x) < o.w + .75 and y < o.h: 
				dinge.erase(o); _weg_damit(o, 11); if turbo > 0: frech("Kleinholz!", 150, n.position)
				else: _treffer("Krach!")
		"torte":
			o.s += o.v * dt; o.x = move_toward(o.x, x, dt * (1.2 + 1.6 * h)); n.position = Vector3(o.x, .9 + absf(rel) * .07, -o.s); n.rotation.y += dt * 9
			if absf(rel) < 2.0:
				dinge.erase(o); n.queue_free(); if absf(x - o.x) < 1.5 and y < 1.6: (hud as StreifeHud).sahne = 2.4; Sfx.play("plopp", 4, .5); hud.pop(auto.position + Vector3(0, 1.6, 0), "Sahne!"); shake = maxf(shake, .4)
				else: frech("Daneben!", 100, auto.position)
	if o.has("weicht"): pass
func _dinge(dt: float) -> void:
	for o in dinge: if o.has("weicht"): o.x = move_toward(o.x, o.weicht, dt * 9); (o.node as Node3D).position.x = o.x; o.w = .4
	super(dt)
func _farbbeutel() -> void:
	var z: Dictionary = {}; for c in aktive(): if c.lead < 40 and (z.is_empty() or c.lead < z.lead): z = c
	if z.is_empty(): _hubi = 1.0; return
	_hubi = 13.0 - 1.6 * Kasse.stufe("hubi"); var n: Node3D = z.node; puff(n.position + Vector3(0, 1, 0), 10, 1.4); z.netz = maxf(z.netz, 1.6); _schaden(z, 1.0, "Farbbeutel!"); Sfx.play("plopp", 3, .6)

func _fertig(heil: bool) -> void:
	if _weg: return
	Sfx.loop("sirene", false); var z := [["Kopfgeld", kopfgeld if heil else kopfgeld / 5]]; if trick > 0: z.append(["Trickgeld", trick])
	if heil:
		var b := int(snappedf(float(d.plan.total) * .15 * saecke / voll, 100)); if b > 0: z.append(["Heil geblieben", b])
		var q := int(snappedf(clampf(1 - s / laenge, 0, 1) * float(d.plan.total) * .3, 100)); if q > 0: z.append(["Tempo-Bonus", q])
	var e := Kasse._buche(d.plan, z, heil); if _grund != "": e.grund = _grund
	tausche(func() -> Node: var k := Karte.new(); k.bilanz = e; return k)

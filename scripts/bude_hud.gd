class_name BudeHud
extends Malen
## Menü in der Bude: Orte mit ihrem Dreh, Ausbau, Abrechnung nach der Flucht
var h: Bude
var auf := 0.0                    # Zeit seit dem letzten Umschalten
var wackel := ""
var wt := 0.0
func _process(dt: float) -> void: super(dt); auf += dt; wt = maxf(0, wt - dt)
func _draw() -> void:
	_btn.clear(); var a := area()
	match h.modus:
		"wahl": _wahl(a)
		"ausbau": _ausbau(a)
		"bilanz": _bilanz(a)
	pops()
func _geld(a: Rect2, y: float) -> float:
	var e := euro(Kasse.geld); var w := wide(bold, e, 22) + 30; var r := Rect2(a.end.x - w - 60, y, w, 40); box(Rect2(r.position + Vector2(0, 3), r.size), Color(INK, .4), 20); box(r, TEAL, 20); txt(bold, r.position + Vector2(15, 28), e, 22, CREAM)
	var t := Rect2(a.end.x - 52, y, 40, 40); _btn["ton"] = t; box(t, CREAM, 20); _icon("ton" if Sfx.on else "stumm", t.get_center(), INK); return r.position.x

func _wahl(a: Rect2) -> void:
	var tall := a.size.x < a.size.y; var n := Game.ORTE.size(); var z := int(minf(a.size.x * (.125 if tall else .085), 78)); var gap := 8.0 if tall else 9.0; var name_ := "BRUCHPALAST" if Kasse.hat("palast") else "BRUCHBUDE"; if name_.length() > 9: z = int(z * .82)
	var cw := minf(440, a.size.x - 24) if tall else minf(210, (a.size.x - 32 - gap * (n - 1)) / n); var ch := clampf((a.size.y * .56 - gap * (n - 1)) / n, 58, 78) if tall else 148.0
	var x0 := a.get_center().x - (cw if tall else cw * n + gap * (n - 1)) / 2; var y0 := a.end.y - 20 - (ch * n + gap * (n - 1) if tall else ch); var al := MITTE if tall else HORIZONTAL_ALIGNMENT_LEFT
	var x := a.position.x if tall else x0; var w := a.size.x if tall else -1.0; var y := a.position.y + (62.0 + z if tall else z + 14.0)
	for o: Vector2 in [Vector2(0, 7), Vector2(0, 4)]: draw_string_outline(bold, Vector2(x, y) + o, name_, al, w, z, 16, INK)
	rand(bold, Vector2(x, y), name_, z, RED, al, w, 14, CREAM); _geld(a, a.position.y + 12)
	# Ausbau-Knopf, wackelt, wenn das Geld reicht
	var offen := Kasse.AUSBAU.keys().filter(func(i: String) -> bool: return not Kasse.hat(i)); var kann := offen.filter(func(i: String) -> bool: return Kasse.geld >= Kasse.AUSBAU[i][1]).size(); var kw := 178.0; var kr := Rect2(a.end.x - kw - 12, a.position.y + 62, kw, 46) if not tall else Rect2(a.get_center().x - kw / 2, y0 - 100, kw, 46)
	if kann: kr.position.y += sin(b.t * 6) * 2.5
	knopf("ausbau", kr, "    Ausbauen", MUST if kann else CREAM, 18); _icon("hammer", kr.position + Vector2(28, 23), INK, .95); if kann: draw_circle(kr.position + Vector2(kw - 6, 4), 14, RED, true, -1, true); txt(bold, kr.position + Vector2(kw - 26, 10), str(kann), 16, CREAM, MITTE, 40)
	var s := "Such dir einen Bruch aus!"; rand(bold, Vector2(x + (0.0 if tall else 4.0), y0 - (22 if tall else 26)), s, 20, CREAM, al, w)
	var neu := -1; for i in n: if Kasse.gespielt.get(i, 0) == 0: neu = i; break
	for i in n:
		var e: Array = Game.ORTE[i]; var c := Color(e[3]); var r := Rect2(x0 + (0.0 if tall else i * (cw + gap)), y0 + (i * (ch + gap) if tall else 0.0), cw, ch); var st: int = Kasse.best.get(i, [0, 0])[0]; _btn["ort%d" % i] = r; var dr: String = Kasse.dreh.get(i, "")
		var hebt := smoothstep(0.0, .3, auf - i * .05); r.position += (Vector2(90, 0) if tall else Vector2(0, 90)) * (1 - hebt)
		box(Rect2(r.position + Vector2(0, 5), r.size), INK, 20); box(r, CREAM, 20, MUST if i == neu else CREAM, 5 if i == neu and fmod(b.t, 1) < .5 else 4)
		if tall:
			var m := Vector2(r.position.x + ch / 2, r.get_center().y); draw_circle(m, ch * .36, c, true, -1, true); _icon(e[2], m, CREAM, 1.15)
			txt(bold, Vector2(r.position.x + ch + 2, m.y - 4), e[0], 18, INK); txt(body, Vector2(r.position.x + ch + 2, m.y + 17), e[1] if dr == "" else Kasse.DREHS[dr][0], 15, GRAU if dr == "" else RED)
			for j in 3: _star(Vector2(r.end.x - 66 + j * 22, m.y - 11), 8.5, MUST if j < st else Color("d5cdbb"))
			if dr != "": _mal(Vector2(r.end.x - 36, m.y + 14), dr)
		else:
			var f := clampf(cw / 186, .62, 1); var m := Vector2(r.get_center().x, r.position.y + 37); draw_circle(m, 26, c, true, -1, true); _icon(e[2], m, CREAM, 1.25)
			txt(bold, Vector2(r.position.x, r.position.y + 85), e[0], int(18 * f), INK, MITTE, cw); txt(body, Vector2(r.position.x, r.position.y + 105), e[1] if dr == "" else Kasse.DREHS[dr][0], int((14 if dr == "" else 15.5) * f), GRAU if dr == "" else RED, MITTE, cw)
			for j in 3: _star(Vector2(m.x - 20 + j * 20, r.position.y + 125), 8, MUST if j < st else Color("d5cdbb"))
			if dr != "": draw_circle(Vector2(r.position.x + 21, r.position.y + 21), 16, INK, true, -1, true); _icon(dr, Vector2(r.position.x + 21, r.position.y + 21), CREAM, .78); _mal(Vector2(r.end.x - 23, r.position.y + 15), dr)
	blase(a, y0 - 74)
func _mal(p: Vector2, dr: String) -> void:
	var m: float = Kasse.DREHS[dr][1]; if m <= 1: return
	var s := "x" + str(m).replace(".", ","); var w := wide(bold, s, 14) + 14; box(Rect2(p.x - w / 2, p.y - 11, w, 22), MUST, 11); txt(bold, Vector2(p.x - w / 2, p.y + 5), s, 14, INK, MITTE, w)

func _ausbau(a: Rect2) -> void:
	var tall := a.size.x < a.size.y; var l: Array = Kasse.AUSBAU.keys(); var sp := 1 if tall else 3; var gap := 8.0; var zl := ceili(l.size() / float(sp)); var ch := clampf((a.size.y * .60 - gap * zl) / zl, 50, 66) if tall else clampf((a.size.y * .5 - gap * zl) / zl, 50, 70); var cw := minf(330, (a.size.x - 24 - gap * (sp - 1)) / sp) if not tall else minf(440, a.size.x - 24); var x0 := a.get_center().x - (cw * sp + gap * (sp - 1)) / 2; var y0 := a.end.y - 14 - (ch + gap) * zl
	_geld(a, a.position.y + 12); knopf("zurueck", Rect2(a.position.x + 12, a.position.y + 12, 120, 42), "Zurück", CREAM, 17)
	for i in l.size():
		var n: String = l[i]; var e: Array = Kasse.AUSBAU[n]; var hat_ := Kasse.hat(n); var kann: bool = Kasse.geld >= e[1]; var r := Rect2(x0 + (i % sp) * (cw + gap), y0 + (i / sp) * (ch + gap), cw, ch); if wackel == n and wt > 0: r.position.x += sin(wt * 50) * 5
		if not hat_: _btn["kauf_" + n] = r
		box(Rect2(r.position + Vector2(0, 4), r.size), INK, 16); box(r, Color("cfe6c8") if hat_ else CREAM if kann else Color("cfc8b8"), 16, MUST if kann and not hat_ else Color(0, 0, 0, 0), 4 if kann and not hat_ else 0); var m := Vector2(r.position.x + 31, r.get_center().y); draw_circle(m, 22, TEAL if hat_ or kann else Color("8b8878"), true, -1, true); _icon(n, m, CREAM, 1.0)
		var preis: String = "Da!" if hat_ else str(e[1] / 1000) + "k €"; var pw := wide(bold, preis, 17); var platz := cw - 62 - pw - 24; txt(bold, Vector2(r.position.x + 60, m.y - 3), e[0], 16, INK, HORIZONTAL_ALIGNMENT_LEFT, platz)
		var z := 13; while z > 9 and wide(body, e[2], z) > cw - 68: z -= 1
		txt(body, Vector2(r.position.x + 60, m.y + 16), e[2], z, Color("5c5b50")); txt(bold, Vector2(r.end.x - pw - 13, m.y - 3), preis, 17, Color("2f7d58") if hat_ else INK if kann else RED)
	blase(a, y0 - 52)

func _bilanz(a: Rect2) -> void:
	var q := h.bilanz; var t := h.uhr; var k := 1 - pow(1 - clampf((t - .5) * 1.8, 0, 1), 3); var w := minf(440, a.size.x - 24); var hh := 388.0; var eng := a.size.y < 440; if eng: hh = minf(388, a.size.y - 16)
	var r := Rect2(a.get_center().x - w / 2 if a.size.x < 760 else a.position.x + 28, a.get_center().y - hh / 2 + (1 - k) * 500, w, hh); box(Rect2(r.position + Vector2(0, 7), r.size), Color(INK, .5), 28); box(r, CREAM, 28); var o := r.position; var f := hh / 388
	txt(bold, o + Vector2(0, 50 * f), "Heil daheim!" if q.heil else "Gestoppt!", 32, TEAL if q.heil else RED, MITTE, w); _geld(a, a.position.y + 12)
	var z := [["Beute (%d von %d Säcken)" % [q.saecke, q.voll] if q.heil else "Kleingeld aus der Socke", euro(q.beute), INK], ["Trickgeld", euro(q.trick), Color("c2557a")]]; if q.mal > 1: z.append([Kasse.DREHS[q.dreh][0], "x" + str(q.mal).replace(".", ","), Color("b06a10")])
	for i in z.size(): var al := clampf((t - 1.0 - i * .35) * 4, 0, 1); var y := o.y + (86 + i * 29) * f; txt(body, Vector2(o.x + 28, y), z[i][0], 18, Color(GRAU, al)); txt(bold, Vector2(o.x + 28, y), z[i][1], 19, Color(z[i][2], al), HORIZONTAL_ALIGNMENT_RIGHT, w - 56)
	var s0 := 1.0 + z.size() * .35; var su := int(int(q.summe) * clampf((t - s0) / .9, 0, 1)); if t > s0: txt(bold, Vector2(o.x, o.y + 206 * f), euro(su), int((46 + 8 * maxf(0, 1 - absf(t - s0 - .9) * 6)) * minf(1, f + .1)), INK, MITTE, w)
	for i in 3:
		var y := o.y + (240 + i * 28) * f; var on: bool = q.sterne[i] and t > s0 + .9 + i * .22; var pl := 1 + maxf(0, .4 - absf(t - s0 - 1.05 - i * .22) * 3) if q.sterne[i] else 1.0; _star(Vector2(o.x + 42, y - 6), 12 * pl, MUST if on else Color("d5cdbb")); txt(body, Vector2(o.x + 64, y), q.ziele[i], 17, INK if on else Color("8b8878"))
	var bw := (w - 52) / 2; knopf("wahl", Rect2(o.x + 20, r.end.y - 64 * f, bw, 48 * f), "Nächster Bruch", MUST, 17, t > 1.0); knopf("ausbau", Rect2(o.x + 32 + bw, r.end.y - 64 * f, bw, 48 * f), "Ausbauen", Color("9fd8bd"), 17, t > 1.0)

func druck(n: String) -> void:
	if n == "ton": Sfx.toggle()
	elif n == "ausbau": h.geh("ausbau")
	elif n in ["zurueck", "wahl"]: h.geh("wahl")
	elif n.begins_with("kauf_"): h.kaufe(n.substr(5))
	elif n.begins_with("ort"): h.los(int(n.substr(3)))

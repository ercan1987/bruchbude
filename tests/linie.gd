extends "res://tests/hilfe.gd"
## Karte, Startfenster und Ausbau aller drei Linien, dazu: Fortschritt bleibt getrennt
func _ready() -> void:
	groesse(); await wait(.1); Kasse.geld = 777; Kasse.hoch = 4; Kasse.level = {1: [3, 9000], 2: [2, 8000], 3: [5, 20000]}
	for l: int in [1, 2]:
		Kasse.waehle(l); ok(Kasse.hoch == 1 and Kasse.geld == 0, "Linie %d beginnt bei null" % l); Kasse.hoch = 12; for n in range(1, 12): Kasse.level[n] = [1 + (n * 7) % 5, 9000 + n * 2300]
		Kasse.geld = 34500; var k := Karte.new(); add_child(k); await wait(2.0); await snap("l%d_karte" % l); k.ziel = 1.2; await wait(2.0); await snap("l%d_anfang" % l); k.ziel = 22; await wait(2.0); await snap("l%d_weit" % l)
		for n: int in [5, 10, 12]: k.oeffne(n); await wait(1.2); await snap("l%d_start%d" % [l, n]); k.zu()
		k.queue_free(); var b := Bude.new(); add_child(b); await wait(1.4); await snap("l%d_haus" % l); var erstes: String = Kasse.ausbau().keys()[0]; await tipp((b.hud._btn["kauf_" + erstes] as Rect2).get_center()); ok(Kasse.stufe(erstes) == 1 and Kasse.geld == 26500, "%s gekauft" % erstes); b.queue_free()
		var alt := Kasse.teile.duplicate(); for n: String in Kasse.ausbau(): Kasse.teile[n] = Kasse.hoechstens(n)
		b = Bude.new(); add_child(b); await wait(1.4); await snap("l%d_voll" % l); b.queue_free(); Kasse.teile = alt
	Kasse.waehle(0); ok(Kasse.geld == 777 and Kasse.hoch == 4 and Kasse.sterne(3) == 5, "Dieb-Fortschritt unverändert"); Kasse.waehle(1); ok(Kasse.stufe("sohlen") == 1 and Kasse.hoch == 12, "Wach-Fortschritt gemerkt"); Kasse.waehle(0)
	var m := Karte.new(); add_child(m); await wait(1.0); await snap("l0_karte"); await tipp((m.hud._btn["linie2"] as Rect2).get_center()); await wait(1.0); ok(Kasse.linie == 2, "Umschalter antippen"); m = finde("Karte"); ok(m != null, "Neue Karte da"); 
	if m: m.queue_free()
	# Eine ganze Schicht: alle fangen, Abrechnung, dann eine verlieren
	Kasse.waehle(1); Kasse.level = {}; Kasse.hoch = 1; Kasse.versuche = {}; var d: Dienst = Game.neu(1); g = d; add_child(d); await wait(1.0); var e := 40.0
	while is_instance_valid(d) and d.state == "spiel" and e > 0:
		e -= .05; for x in d.gauner.duplicate(): if x.state != "seil": d.fange(x, "Geschnappt!")
		await wait(.05)
	ok(is_instance_valid(d) and d.state == "flucht" and d.gefangen == 4, "Schicht geschafft"); await wait(3.0); m = finde("Karte"); ok(m != null and Kasse.hoch == 2 and Kasse.sterne(1) > 0, "Abrechnung: %d Sterne, weiter mit %d" % [Kasse.sterne(1), Kasse.hoch]); g = null
	if m: await wait(3.5); await snap("l1_bilanz"); m.queue_free()
	d = Game.neu(1); g = d; add_child(d); await wait(.5); d.schlange.clear(); for i in 3: d._dazu("dieb", d.bummelziel(), "sucht")
	for x in d.gauner.duplicate(): if d.state == "spiel": d.entkommen(x)
	ok(d.state == "ende" and Kasse.versuche.get(1, 0) == 1, "Zu viele weg"); await wait(1.5); await snap("l1_weg"); await tipp((d.hud._btn["nochmal"] as Rect2).get_center()); await wait(1.0); d = finde("Dienst"); ok(d != null and d.state == "spiel", "Noch mal"); if d: d.queue_free()
	g = null; print("Fehler: ", bad); print("ENDE")

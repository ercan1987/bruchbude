extends Node
## Lädt jedes Skript einzeln, damit der erste echte Schreibfehler sichtbar wird
func _ready() -> void:
	for n: String in ["kit", "sfx", "malen", "kasse", "blende", "buehne", "beute", "car", "figure", "city", "guard", "hund", "pinguin", "strauss", "schwein", "rudi", "kram", "hud", "levels", "dienstplan", "saug", "gauner", "waldi", "dienst_hud", "dienst", "stube", "game", "fahrt_hud", "fahrt", "streife_hud", "streife", "bude_hud", "bude", "karte_hud", "karte", "orte/level", "orte/bank", "orte/museum", "orte/villa", "orte/fabrik", "orte/zug", "orte/zoo"]: print("-- ", n); load("res://scripts/%s.gd" % n)
	for n: String in ["schleichen", "jagd", "fahrt", "bude"]: print("Musik ", n, " ", snappedf(Sfx.get_s(n).get_length(), .1), " s")
	while Sfx.vorbauen(): pass
	print("Klänge aus Code: ", Sfx.CODE.size()); print("ENDE")

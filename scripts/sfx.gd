extends Node
## Klänge und Musik
var on := true
var pool: Array[AudioStreamPlayer] = []
var music := AudioStreamPlayer.new()
var loops: Dictionary = {}
var _i := 0
var _song := ""
var _c: Dictionary = {}
func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	for i in 14: var p := AudioStreamPlayer.new(); add_child(p); pool.append(p)
	add_child(music); music.volume_db = -11
func get_s(n: String) -> AudioStream:
	if not _c.has(n) and CODE.has(n): _c[n] = bau(n)
	# Neue Musik ohne Godot-Import liegt roh im Paket
	if not _c.has(n) and not ResourceLoader.exists("res://assets/sfx/%s.ogg" % n) and FileAccess.file_exists("res://assets/sfx/%s.ogg" % n): _c[n] = AudioStreamOggVorbis.load_from_buffer(FileAccess.get_file_as_bytes("res://assets/sfx/%s.ogg" % n))
	if not _c.has(n): _c[n] = load("res://assets/sfx/%s.%s" % [n, "ogg" if ResourceLoader.exists("res://assets/sfx/%s.ogg" % n) else "wav"])
	return _c[n]
func play(n: String, db := 0.0, pitch := 1.0) -> void:
	if not on: return
	_i = (_i + 1) % pool.size(); var p := pool[_i]; p.stream = get_s(n); p.volume_db = db - 4; p.pitch_scale = pitch * randf_range(.96, 1.04); p.play()
func song(n: String) -> void:
	if n == _song: return
	_song = n
	if n == "": music.stop(); return
	var s := get_s(n) as AudioStreamOggVorbis; if not s: return
	s.loop = true; music.stream = s; music.stream_paused = not on; music.play()
func loop(n: String, go: bool, db := -14.0) -> void:
	if go and not loops.has(n): var p := AudioStreamPlayer.new(); var s := get_s(n) as AudioStreamOggVorbis; s.loop = true; p.stream = s; p.volume_db = db; add_child(p); p.play(); loops[n] = p
	if loops.has(n): (loops[n] as AudioStreamPlayer).stream_paused = not go or not on
func toggle() -> void:
	on = not on; music.stream_paused = not on
	for n: String in loops: if not on: loops[n].stream_paused = true
	if on and _song != "" and not music.playing: music.play()

## Kleine Klänge aus Code: Name -> Länge in Sekunden
const CODE := {"wuff": .16, "tuut": 1.1, "stampf": .22, "boing": .55, "hepp": .17, "kasse": .5, "klack": .08, "rums": .3, "rutsch": .5, "quiek": .2, "kegel": .5, "klirr": .55, "noot": .24, "affe": .62, "magnet": .6, "pling": .24, "hup": .34, "reifen": .42, "crash": .5, "turbo": .9}
## Schon im Menü nach und nach bauen, damit später nichts ruckelt
func vorbauen() -> bool:
	for n: String in CODE: if not _c.has(n): _c[n] = bau(n); return true
	return false
func bau(n: String) -> AudioStreamWAV:
	var hz := 22050; var l: float = CODE[n]; var c := int(l * hz); var d := PackedByteArray(); d.resize(c * 2); var ph := 0.0; var pl := 0.0; var lp := 0.0; var bp := 0.0
	for i in c:
		var x := float(i) / c; var z := float(i) / hz; var v := 0.0; var r := randf_range(-1, 1); lp += (r - lp) * .12; bp += (r - bp) * .5; var aus := minf(1, (1 - x) * 12)
		match n:
			"wuff": ph += TAU * lerpf(430, 170, x) / hz; v = (sin(ph) + .6 * sin(ph * 2) + .35 * sin(ph * 3.02) + r * .35) * sin(PI * pow(x, .45)) * .42
			"tuut": ph += TAU * 392 / hz; pl += TAU * 494 / hz; v = (sin(ph) + sin(pl) + .3 * sin(ph * 2) + r * .12) * minf(1, minf(x * 14, (1 - x) * 5)) * .3
			"stampf": ph += TAU * lerpf(120, 45, x) / hz; v = (sin(ph) + r * .5 * (1 - x) * (1 - x)) * (1 - x) * .7
			"boing": ph += TAU * (170 + 330 * x + 90 * sin(z * 62) * (1 - x)) / hz; v = (sin(ph) + .35 * sin(ph * 2) + .15 * sin(ph * 3)) * minf(1, x * 40) * pow(1 - x, 1.3) * .6
			"hepp": ph += TAU * lerpf(420, 880, x) / hz; v = (lp * 1.6 + .25 * sin(ph)) * sin(PI * x) * .8
			"kasse": ph += TAU * 1568 / hz; pl += TAU * 2093 / hz; v = (sin(ph) * exp(-z * 14) + (sin(pl) * exp(-(z - .09) * 9) if z > .09 else 0.0) + bp * exp(-z * 60) * .6) * .45 * aus
			"klack": ph += TAU * 1250 / hz; v = (sin(ph) * .7 + bp * .7) * exp(-z * 55) * .8
			"rums": ph += TAU * lerpf(150, 48, sqrt(x)) / hz; v = (sin(ph) + lp * 2.2 * exp(-z * 22)) * pow(1 - x, 1.6) * .75
			"rutsch": ph += TAU * (lerpf(1250, 330, x) + 26 * sin(z * 48)) / hz; v = (sin(ph) + .12 * sin(ph * 2)) * minf(1, x * 20) * aus * .42
			"quiek": ph += TAU * (900 + 700 * sin(PI * minf(1, x * 1.3))) / hz; v = (sin(ph) + .4 * signf(sin(ph))) * sin(PI * x) * .36
			"kegel": for q: float in [0.0, .05, .085, .15, .24]: if z > q: v += (bp * .8 + sin(TAU * (900 + q * 2600) * z)) * exp(-(z - q) * 55) * .34
			"klirr": for q: float in [2110.0, 3340.0, 4720.0, 5900.0]: v += sin(TAU * q * z + q) * exp(-z * (6 + q * .0016)) * .17
			"noot": ph += TAU * lerpf(470, 380, x) / hz; v = (sin(ph) + .55 * sin(ph * 2) + .4 * sin(ph * 3) + .2 * sin(ph * 5)) * sin(PI * pow(x, .5)) * .3
			"affe": var q := int(x * 5); ph += TAU * ([520, 560, 900, 980, 1040][mini(q, 4)] as float) * (1 - .25 * fmod(x * 5, 1)) / hz; v = (sin(ph) + .4 * sin(ph * 2) + r * .1) * sin(PI * fmod(x * 5, 1)) * .42
			"magnet": ph += TAU * lerpf(160, 1100, x * x) / hz; v = (sin(ph) + .3 * sin(ph * 2)) * (.6 + .4 * sin(z * 90)) * sin(PI * pow(x, .7)) * .42
			"pling": ph += TAU * 1760 / hz; pl += TAU * 2637 / hz; v = (sin(ph) + .7 * sin(pl)) * exp(-z * 18) * .36 * minf(1, x * 60)
			"hup": ph += TAU * 330 / hz; pl += TAU * 415 / hz; v = (signf(sin(ph)) + signf(sin(pl)) + sin(ph) + sin(pl)) * minf(1, minf(x * 30, (1 - x) * 14)) * .13
			"reifen": ph += TAU * (1180 + lp * 1500) / hz; v = (sin(ph) + .3 * sin(ph * 2.01)) * minf(1, x * 16) * aus * .26
			"crash": v = (lp * 2.6 * exp(-z * 9) + sin(TAU * 1330 * z) * exp(-z * 15) * .3 + sin(TAU * 2170 * z) * exp(-z * 11) * .2) * .8
			"turbo": ph += TAU * lerpf(70, 260, x) / hz; v = (lp * 1.8 + .4 * signf(sin(ph))) * minf(1, x * 10) * aus * .5
		d.encode_s16(i * 2, int(clampf(v, -1, 1) * 30000))
	var w := AudioStreamWAV.new(); w.format = AudioStreamWAV.FORMAT_16_BITS; w.mix_rate = hz; w.data = d; return w

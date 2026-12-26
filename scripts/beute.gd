class_name Beute
extends RefCounted
## Alles, was man klauen kann
const NAME := {"stein": "den Riesendiamanten", "nase": "die Goldene Nase", "klo": "das goldene Klo", "rezept": "das Geheimrezept", "krone": "die Krone", "ei": "das Goldei"}
const KG := {"nase": 4, "klo": 3, "ei": 3}
static func netz(kind: String) -> ArrayMesh: return Kit.lager("beute_" + kind, func(q: Kit) -> void: form(q, kind))
static func stueck(kind: String) -> MeshInstance3D: return Kit.stueck(netz(kind))
static func form(k: Kit, kind: String) -> void:
	match kind:
		"sack": k.lathe(Vector3.ZERO, [[0, 0], [.26, .02], [.34, .16], [.3, .38], [.12, .54], [.09, .58], [.17, .68], [0, .66]], Kit.col("cda96d", .15), 12); k.lathe(Vector3.ZERO, [[.11, .52], [.14, .55], [.11, .59]], Kit.col(City.RED, .4), 10); k.cyl(Vector3(0, .24, .27), .13, .06, Kit.col(City.TEAL, .4), 12, Basis(Vector3.RIGHT, PI / 2 - .1))
		"gold": for i: Vector2 in [Vector2(-.16, 0), Vector2(.16, 0), Vector2(0, .2)]: k.box(Vector3(i.x, .1 + i.y, 0), Vector3(.29, .19, .6), Kit.col("ffc53a", .95), .04, 1, Basis.IDENTITY, Vector2(.75, .88))
		"stein": k.lathe(Vector3(0, .1, 0), [[0, 0], [.34, .36], [.36, .42], [.22, .56], [0, .56]], Kit.col("ff7fa8", .98), 8); k.lathe(Vector3.ZERO, [[.3, 0], [.26, .1], [.12, .16], [0, .16]], Kit.col(City.PLUM, .6), 12)
		"nase": k.lathe(Vector3.ZERO, [[0, 0], [.5, 0], [.5, .12], [.3, .16], [0, .16]], Kit.col(City.PLUM, .6), 16); City.nase(k, Vector3(0, .16, 0), .62)
		"helm": k.lathe(Vector3.ZERO, [[.3, 0], [.33, .1], [.33, .36], [.26, .56], [.1, .66], [0, .67]], Kit.col("b9c4d0", .92), 14); k.box(Vector3(0, .34, .26), Vector3(.4, .07, .16), Kit.col(City.INK, .5), .03); k.ball(Vector3(0, .82, -.1), Vector3(.09, .2, .24), Kit.col(City.RED, .3), 8)
		"vase": k.lathe(Vector3.ZERO, [[.16, 0], [.18, .04], [.3, .3], [.28, .46], [.12, .62], [.12, .7], [.2, .78], [.15, .77], [0, .6]], Kit.col("3f77c4", .9), 14); k.lathe(Vector3.ZERO, [[.29, .24], [.315, .3], [.3, .42], [.27, .46]], Kit.col(City.CREAM, .9), 14)
		"bild": k.box(Vector3(0, .42, 0), Vector3(1.0, .8, .1), Kit.col(City.MUST, .85), .05, 2, Basis(Vector3.RIGHT, -.15)); k.box(Vector3(0, .42, .04), Vector3(.8, .6, .07), Kit.col(City.SKY, .3), .02, 1, Basis(Vector3.RIGHT, -.15)); k.ball(Vector3(.06, .4, .09), Vector3(.17, .2, .03), Kit.col(City.PINK, .3), 10); k.ball(Vector3(.2, .38, .11), Vector3(.12, .07, .03), Kit.col(City.RED, .3), 8)
		"krone":
			k.lathe(Vector3.ZERO, [[.28, .02], [.3, .05], [.33, .26], [.28, .25], [.25, .04]], Kit.col("ffc53a", .95), 16)
			for i in 6: k.lathe(Basis(Vector3.UP, i * TAU / 6) * Vector3(.3, .24, 0), [[.09, 0], [.0, .22]], Kit.col("ffc53a", .95), 6); k.ball(Basis(Vector3.UP, i * TAU / 6) * Vector3(.3, .48, 0), Vector3.ONE * .055, Kit.col([City.RED, City.TEAL][i % 2], .95), 7)
		"kerze":
			var gd := Kit.col("ffc53a", .95); k.lathe(Vector3.ZERO, [[.22, 0], [.2, .06], [.05, .12], [.05, .5]], gd, 12); k.box(Vector3(0, .5, 0), Vector3(.62, .07, .07), gd, .03, 1)
			for x: float in [-.28, 0, .28]: k.cyl(Vector3(x, .52, 0), .055, .26, Kit.col(City.CREAM, .4), 8); k.ball(Vector3(x, .84, 0), Vector3(.04, .08, .04), Kit.col("ffd98a", 1.0), 7)
		"kette":
			k.lathe(Vector3.ZERO, [[.2, 0], [.24, .1], [.16, .36], [.1, .5], [.12, .6], [0, .64]], Kit.col(City.PLUM, .3), 12); for i in 12: var w := TAU * i / 12; k.ball(Vector3(cos(w) * .19, .36 - sin(w) * .06, sin(w) * .19), Vector3.ONE * .05, Kit.col("fff6e4", .98), 7)
			k.ball(Vector3(0, .26, .23), Vector3(.09, .11, .06), Kit.col("4aa3ff", .98), 8)
		"klo":
			var gd := Kit.col("ffc53a", .95); k.lathe(Vector3(0, 0, .05), [[.2, 0], [.18, .2], [.3, .4], [.32, .46], [.24, .46], [.2, .36], [0, .3]], gd, 14); k.box(Vector3(0, .62, -.26), Vector3(.6, .5, .22), gd, .07, 2); k.lathe(Vector3(0, .47, .05), [[.2, 0], [.33, 0], [.33, .05], [.2, .05], [.2, 0]], Kit.col(City.CREAM, .7), 14); k.ball(Vector3(0, .9, -.26), Vector3.ONE * .06, Kit.col(City.RED, .8), 7)
		"keks": k.lathe(Vector3(0, .06, 0), [[0, 0], [.32, 0], [.38, .05], [.38, .12], [.3, .19], [0, .22]], Kit.col("ffc53a", .95), 12); for i in 6: k.ball(Vector3(cos(i * 2.4) * .06 * (i + .5), .25 - i * .008, sin(i * 2.4) * .06 * (i + .5)), Vector3(.05, .035, .05), Kit.col("b7743f", .5), 6)
		"rezept": k.box(Vector3(0, .1, 0), Vector3(.56, .16, .72), Kit.col(City.RED, .5), .04, 1); k.box(Vector3(.02, .1, 0), Vector3(.54, .11, .66), Kit.col(City.CREAM, .2), .02); k.box(Vector3(0, .185, 0), Vector3(.56, .03, .72), Kit.col(City.RED, .5), .01); k.lathe(Vector3(0, .2, 0), [[0, 0], [.17, 0], [.17, .04], [0, .06]], Kit.col("ffc53a", .9), 12)
		"ei": k.ball(Vector3(0, .52, 0), Vector3(.42, .54, .42), Kit.col("ffc53a", .95), 20); k.lathe(Vector3(0, .52, 0), [[.41, -.1], [.435, -.04], [.435, .06], [.41, .12]], Kit.col(City.RED, .6), 20)
		"banane":
			for i in 7: var a := (i - 3) * .32; k.ball(Vector3(sin(a) * .5, .62 - cos(a) * .42, 0), Vector3(.17, .13 - absf(i - 3) * .012, .13 - absf(i - 3) * .012), Kit.col("ffc53a", .95), 10, Basis(Vector3.BACK, a))
			k.ball(Vector3(.53, .42, 0), Vector3(.05, .08, .05), Kit.col("6e3b25", .4), 7); k.ball(Vector3(-.53, .42, 0), Vector3(.04, .06, .04), Kit.col("6e3b25", .4), 7)
		"fisch": k.ball(Vector3(0, .2, 0), Vector3(.42, .2, .12), Kit.col("ffc53a", .95), 12); k.box(Vector3(-.46, .2, 0), Vector3(.24, .36, .06), Kit.col("ffc53a", .95), .03, 1, Basis.IDENTITY, Vector2(1, .6)); k.ball(Vector3(.24, .25, .1), Vector3.ONE * .04, Kit.col(City.INK, .7), 7)

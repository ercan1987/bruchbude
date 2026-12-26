class_name Stube
extends RefCounted
## Häuser und Ausbauten der beiden Gegenlinien: Wachstube (1) und Polizeirevier (2). Gebaut auf demselben Grundstück wie die Bude
const ORT := {"sohlen": Vector3(-1.6, 4.6, 0), "pfeife": Vector3(-6.5, 2, 3.4), "kleber": Vector3(-5.0, 2, -2.2), "donut": Vector3(9.0, 2, .8), "waldi": Vector3(-9.0, 1, -3.0), "alarm": Vector3(4.6, 3, -3.0), "pokal": Vector3(8.0, 4, -4.4),
	"motor": Vector3(-6.6, 1, 3.4), "stange": Vector3(-9.2, 1, -.6), "polster": Vector3(-5.2, 1.4, -2.8), "sirene": Vector3(0, 5, 0), "netz": Vector3(9.4, 2, 1.0), "hubi": Vector3(8.2, 2, -4.0), "marke": Vector3(3.2, 6, -5.0)}
static func platz(k: Kit, l: int) -> void:
	k.box(Vector3(0, -.45, .8), Vector3(25, .9, 17), Kit.col("cfc4b0" if l == 1 else "b9c4d0", .15), .4, 3); k.box(Vector3(0, .0, .8), Vector3(24.6, .08, 16.6), Kit.col("a9cc86" if l == 1 else "c4ccd2", .1), .04); k.box(Vector3(1.2, .03, 5.6), Vector3(5.5, .06, 4.6), Kit.col("e8dcc4", .1), .03, 1); k.box(Vector3(6.6, .035, 5.4), Vector3(9, .06, 3.4), Kit.col("8a95a3", .1), .03, 1)
	for i in 4: k.box(Vector3(3.4 + i * 2.1, .075, 5.4), Vector3(1.0, .02, .16), Kit.col(City.CREAM, .3), .005)
	if l == 1:
		# Zaun mit Schranke
		for i in 11: k.box(Vector3(-11.4 + i * 2.28, .75, -6.9), Vector3(.16, 1.5, .16), Kit.col("5f6a7a", .5), .04, 1); if i < 10: for y: float in [.45, 1.05]: k.box(Vector3(-10.26 + i * 2.28, y, -6.9), Vector3(2.2, .09, .07), Kit.col("8a95a3", .5), .02)
		k.box(Vector3(3.2, .7, 7.6), Vector3(.5, 1.4, .5), Kit.col("7b4fa0", .5), .1, 2); for i in 7: k.box(Vector3(3.7 + i * .72, 1.2, 7.6), Vector3(.72, .24, .2), Kit.col(City.RED if i % 2 else City.CREAM, .5), .03, 1)
	else:
		for i in 9: k.lathe(Vector3(-11.2 + i * 2.8, 0, -6.8), [[.3, 0], [.3, .5], [.2, .7], [0, .74]], Kit.col("3f77c4", .5), 12)
		k.lathe(Vector3(-2.6, 0, 6.8), [[.1, 0], [.08, 3.2]], Kit.col("5f6a7a", .5), 8); k.box(Vector3(-2.0, 2.8, 6.8), Vector3(1.2, .8, .08), Kit.col("3f77c4", .5), .03, 1)
	for e: Array in [[-10.8, -5.0, 1.2], [11.0, 6.6, .9], [-11, 6.0, 1.0]]: var p := Vector3(e[0], 0, e[1]); var q: float = e[2]; k.lathe(p, [[.22 * q, 0], [.14 * q, 1.5 * q]], Kit.col("a87a48", .15), 8); k.ball(p + Vector3(0, 2.0, 0) * q, Vector3(1.0, .9, 1.0) * q, Kit.col("4fa566", .15), 13); k.ball(p + Vector3(.45, 2.6, .1) * q, Vector3(.65, .6, .65) * q, Kit.col("3d8f57", .15), 11)
static func haus(k: Kit, l: int) -> void:
	var cr := Kit.col(City.CREAM, .4); var gl := Kit.col("ffe6a8", 1.0)
	if l == 1:
		# Rundes Wachhäuschen mit großem Fenster und Mützendach
		k.cyl(Vector3.ZERO, 2.5, 2.9, Kit.col("f5d58a", .25), 28, Basis.IDENTITY, .15); k.lathe(Vector3.ZERO, [[2.52, .1], [2.62, .16], [2.62, .5], [2.52, .56]], Kit.col("7b4fa0", .4), 28); k.lathe(Vector3.ZERO, [[2.52, 1.25], [2.58, 1.3], [2.58, 2.25], [2.52, 2.3]], Kit.col("bfe4f2", .95), 28)
		for i in 8: var b := Basis(Vector3.UP, i * PI / 4 + .2); k.box(b * Vector3(0, 1.78, 2.56), Vector3(.14, 1.1, .12), cr, .03, 1, b)
		k.box(Vector3(.9, 1.05, 2.36), Vector3(1.1, 2.1, .3), Kit.col("7b4fa0", .5), .1, 2, Basis(Vector3.UP, .36)); k.ball(Vector3(.62, 1.05, 2.62), Vector3.ONE * .09, Kit.col(City.MUST, .9), 8)
		k.lathe(Vector3(0, 2.9, 0), [[2.6, 0], [2.75, .1], [2.7, .55], [3.1, 1.0], [3.0, 1.3], [0, 1.65]], Kit.col("4a2f6b", .35), 30); k.ball(Vector3(0, 3.05, 1.7), Vector3(2.0, .18, 1.6), Kit.col("2a2a35", .5), 20); k.cyl(Vector3(0, 3.65, 2.78), .42, .14, Kit.col("ffc53a", .9), 16, Basis(Vector3.RIGHT, PI / 2 - .35))
	else:
		# Revier: breites blaues Haus mit Säulen, Uhr und Schild
		k.box(Vector3(0, 1.5, -.2), Vector3(6.2, 3.0, 3.8), Kit.col("dfe8f0", .25), .16, 3); k.box(Vector3(0, .3, -.2), Vector3(6.4, .6, 4.0), Kit.col("3f77c4", .4), .1, 2); k.box(Vector3(0, 3.15, -.2), Vector3(6.7, .4, 4.3), Kit.col("3f77c4", .4), .12, 2); k.box(Vector3(0, 3.7, -.2), Vector3(3.6, .9, 3.0), Kit.col("dfe8f0", .25), .14, 2); k.box(Vector3(0, 4.22, -.2), Vector3(4.0, .26, 3.4), Kit.col("2a4a86", .4), .1, 2)
		for x: float in [-1.35, 1.35]: k.cyl(Vector3(x, 0, 2.2), .24, 2.6, cr, 14); k.cyl(Vector3(x, 2.6, 2.2), .36, .16, cr, 14)
		k.box(Vector3(0, 2.86, 2.1), Vector3(3.5, .36, 1.0), Kit.col("3f77c4", .4), .1, 2); k.box(Vector3(0, 1.05, 1.74), Vector3(1.5, 2.1, .14), Kit.col("2a4a86", .5), .06, 1); for x: float in [-.36, .36]: k.box(Vector3(x, 1.35, 1.82), Vector3(.5, .9, .06), gl, .03, 1)
		for x: float in [-2.35, 2.35]: k.box(Vector3(x, 1.6, 1.72), Vector3(1.1, 1.2, .1), cr, .04, 1); k.box(Vector3(x, 1.6, 1.76), Vector3(.9, 1.0, .1), gl, .03, 1); k.box(Vector3(x, 1.6, 1.82), Vector3(.08, 1.0, .05), cr, .01)
		k.cyl(Vector3(0, 3.72, 1.32), .5, .1, cr, 20, Basis(Vector3.RIGHT, PI / 2)); k.box(Vector3(0, 3.86, 1.44), Vector3(.06, .3, .04), Kit.col(City.INK), .01); k.box(Vector3(.1, 3.72, 1.44), Vector3(.24, .06, .04), Kit.col(City.INK), .01)
static func teil(k: Kit, i: String) -> void:
	var gd := Kit.col("ffc53a", .92); var cr := Kit.col(City.CREAM, .4); var rt := Kit.col(City.RED, .6); var st := Kit.col("a9b6c4", .85); var li := Kit.col("7b4fa0", .5); var bl := Kit.col("3f77c4", .5); var ink := Kit.col(City.INK, .5)
	match i:
		"sohlen": for x: float in [-.7, .7]: k.tf = Transform3D(Basis(Vector3.UP, .4 + x * .2), Vector3(-1.4 + x * 1.1, 4.5, .1 + x * .3)); k.box(Vector3(0, .12, 0), Vector3(1.7, .24, .72), ink, .1, 2); k.box(Vector3(-.36, .5, 0), Vector3(.9, .7, .62), Kit.col("4a3a35", .85), .2, 3); k.ball(Vector3(.42, .36, 0), Vector3(.5, .28, .32), Kit.col("4a3a35", .85), 12); k.tf = Transform3D.IDENTITY
		"pfeife":
			k.lathe(Vector3(-6.5, 0, 3.4), [[.5, 0], [.3, .2], [.14, .4], [.12, 1.5]], st, 12); k.cyl(Vector3(-6.7, 2.3, 2.9), .85, 1.0, gd, 24, Basis(Vector3.RIGHT, PI / 2), .1); k.box(Vector3(-5.6, 2.86, 3.4), Vector3(1.9, .56, .9), gd, .1, 2); k.cyl(Vector3(-6.7, 2.3, 3.92), .34, .06, rt, 16, Basis(Vector3.RIGHT, PI / 2)); k.box(Vector3(-6.2, 3.16, 3.4), Vector3(.4, .1, .6), ink, .02)
		"kleber":
			k.lathe(Vector3(-5.0, 0, -2.2), [[.75, 0], [.6, .3], [.28, .5], [.28, 1.3], [.8, 1.5], [.8, 1.75]], rt, 20); k.ball(Vector3(-5.0, 2.75, -2.2), Vector3.ONE * 1.12, Kit.col("d8f0f6", .97), 20); for q in 20: k.ball(Vector3(-5.0 + cos(q * 2.4) * .22 * sqrt(q), 2.2 + (q % 5) * .3, -2.2 + sin(q * 2.4) * .24 * sqrt(q) + .06), Vector3.ONE * .24, Kit.col(["ff7fb0", "f0aa28", "63d6c0", "8cc7e0", "dc4a3a"][q % 5], .8), 8)
			k.lathe(Vector3(-5.0, 3.7, -2.2), [[.6, 0], [.62, .2], [.2, .4], [0, .44]], rt, 18); k.box(Vector3(-5.0, 1.0, -1.88), Vector3(.4, .5, .16), gd, .06, 1)
		"donut":
			k.box(Vector3(9.0, .8, .8), Vector3(3.0, 1.6, 2.0), Kit.col("f2a59b", .3), .14, 2); k.box(Vector3(9.0, 1.64, 1.0), Vector3(3.3, .16, 2.6), cr, .06, 1); for x: float in [-1.4, 1.4]: k.box(Vector3(9.0 + x, 2.2, .1), Vector3(.14, 1.4, .14), cr, .04, 1)
			for q in 6: k.box(Vector3(7.7 + q * .52, 2.95, .7), Vector3(.52, .14, 2.3), rt if q % 2 else cr, .04, 1, Basis(Vector3.RIGHT, .2))
			for q in 14: var w := q * TAU / 14; k.ball(Vector3(9.0 + cos(w) * .95, 4.3 + sin(w) * .95, .7), Vector3(.44, .44, .44), Kit.col("d99a5c", .3), 10); k.ball(Vector3(9.0 + cos(w) * .95, 4.3 + sin(w) * .95, .92), Vector3(.4, .4, .32), Kit.col("ff8fb8", .7), 10); k.box(Vector3(9.0 + cos(w + .2) * (.8 + (q % 3) * .15), 4.3 + sin(w + .2) * (.8 + (q % 3) * .15), 1.24), Vector3(.2, .06, .06), Kit.col(["ffffff", "63d6c0", "f0aa28"][q % 3], .5), .02, 1, Basis(Vector3.BACK, w * 3))
		"waldi":
			k.box(Vector3(-9.0, .8, -3.0), Vector3(2.2, 1.6, 2.2), Kit.col("d9a066", .2), .1, 2); for s: float in [-1, 1]: k.box(Vector3(-9.0 + s * .62, 1.95, -3.0), Vector3(1.7, .16, 2.6), li, .05, 1, Basis(Vector3.BACK, -s * .7)); k.cyl(Vector3(-9.0, .62, -1.94), .56, .1, ink, 18, Basis(Vector3.RIGHT, PI / 2)); k.lathe(Vector3(-7.3, 0, -1.6), [[.34, 0], [.44, .22], [.36, .22], [.3, .08], [0, .08]], rt, 14)
			k.tf = Transform3D(Basis(Vector3.UP, .5).scaled(Vector3.ONE * 1.3), Vector3(-8.0, .05, -.9)); Waldi.form(k); k.tf = Transform3D.IDENTITY
		"alarm":
			for x: float in [-.55, .55]: for z: float in [-.55, .55]: k.box(Vector3(4.6 + x, 2.2, -3.4 + z), Vector3(.14, 4.4, .14), st, .03, 1)
			for q in 5: k.box(Vector3(4.6, .6 + q * .85, -2.86), Vector3(1.4, .1, .1), st, .02, 1, Basis(Vector3.BACK, .5 * (1 if q % 2 else -1)))
			k.box(Vector3(4.6, 4.45, -3.4), Vector3(1.7, .16, 1.7), cr, .05, 1); k.lathe(Vector3(4.6, 4.5, -3.4), [[.5, 0], [.55, .1], [.5, .7], [.25, .95], [0, 1.0]], rt, 18); for s: float in [-1, 1]: k.lathe(Vector3(4.6 + s * .5, 4.8, -3.0), [[.1, 0], [.16, .3], [.42, .7]], gd, 14, Basis(Vector3.BACK, -s * 1.2))
		"pokal":
			k.cyl(Vector3(8.0, 0, -4.4), 1.4, .8, Kit.col("8a8f98", .3), 24, Basis.IDENTITY, .1); k.cyl(Vector3(8.0, .8, -4.4), 1.1, .4, cr, 24, Basis.IDENTITY, .08); var p := Vector3(8.0, 1.2, -4.4); k.lathe(p, [[0, 0], [.9, .1], [1.15, .8], [1.0, 1.8], [.6, 2.4], [.4, 2.6]], gd, 24); k.ball(p + Vector3(0, 3.3, 0), Vector3(.95, 1.0, .92), gd, 20); k.ball(p + Vector3(0, 3.2, 1.0), Vector3(.38, .35, .45), gd, 12)
			for s: float in [-1, 1]: k.ball(p + Vector3(s * .3, -.35 + 3.3, .92), Vector3(.4, .17, .18), gd, 10, Basis(Vector3.BACK, -s * .25)); k.ball(p + Vector3(s * 1.35, 1.7, .3), Vector3(.34, .36, .36), gd, 10)
			k.lathe(p + Vector3(0, 3.3, 0), [[.98, .46], [1.0, .75], [1.26, 1.04], [1.2, 1.2], [0, 1.34]], gd, 24); k.ball(p + Vector3(0, 3.8, .85), Vector3(.7, .1, .46), gd, 12)
		"motor":
			k.box(Vector3(-6.6, .5, 3.4), Vector3(2.4, .2, 1.6), Kit.col(City.WOOD, .2), .05, 1); for x: float in [-.9, .9]: k.box(Vector3(-6.6 + x, .25, 3.4), Vector3(.2, .5, 1.4), Kit.col(City.WOOD, .2), .04, 1)
			k.box(Vector3(-6.6, 1.15, 3.4), Vector3(1.6, 1.1, 1.0), st, .12, 2); for q in 3: k.cyl(Vector3(-7.1 + q * .5, 1.7, 3.4), .2, .4, rt, 12); k.cyl(Vector3(-7.1 + q * .5, 2.1, 3.4), .24, .1, gd, 12)
			k.cyl(Vector3(-5.8, 1.1, 3.4), .44, .16, ink, 18, Basis(Vector3.BACK, PI / 2)); k.lathe(Vector3(-7.4, 1.0, 3.8), [[.12, 0], [.12, .9], [.2, 1.2]], gd, 10, Basis(Vector3.BACK, .9))
		"stange":
			for x: float in [-1.2, 1.2]: k.box(Vector3(-9.2 + x, .5, -.6), Vector3(.24, 1.0, 1.0), Kit.col(City.WOOD, .2), .05, 1)
			k.box(Vector3(-9.2, 1.2, -.6), Vector3(3.2, .6, .5), st, .2, 3); for q in 5: k.lathe(Vector3(-10.4 + q * .6, 1.2, -.36), [[.24, 0], [0, .7]], gd, 10, Basis(Vector3.RIGHT, PI / 2))
		"polster": for q in 9: k.box(Vector3(-5.2 + sin(q * 2.1) * .7, .28 + (q / 3) * .5, -2.8 + cos(q * 2.1) * .6), Vector3(1.3, .5, 1.1), Kit.col(["f2a59b", "9fd8bd", "f0aa28", "8cc7e0", "b9a2d0"][q % 5], .2), .22, 3, Basis(Vector3.UP, q * .7))
		"sirene": k.cyl(Vector3(0, 4.35, -.2), 1.0, .3, ink, 24, Basis.IDENTITY, .06); k.lathe(Vector3(0, 4.6, -.2), [[.86, 0], [.9, .1], [.84, 1.0], [.5, 1.5], [0, 1.64]], Kit.col("4aa3ff", 1.0), 24); k.lathe(Vector3(0, 4.6, -.2), [[.92, .5], [.96, .56], [.92, .62]], cr, 24)
		"netz":
			for x: float in [-1.5, 1.5]: k.lathe(Vector3(9.4 + x, 0, 1.0), [[.1, 0], [.1, 2.7]], cr, 8)
			k.box(Vector3(9.4, 2.7, 1.0), Vector3(3.2, .16, .16), cr, .05, 1); for q in 8: k.box(Vector3(8.05 + q * .38, 1.35, .7), Vector3(.05, 2.7, .05), Kit.col("f7edd6", .3), .01, 1, Basis(Vector3.RIGHT, .22)); k.box(Vector3(9.4, .2 + q * .34, .45 + q * .075), Vector3(2.9, .05, .05), Kit.col("f7edd6", .3), .01)
			for q in 3: k.ball(Vector3(8.5 + q * .8, .3, 1.9), Vector3.ONE * .32, Kit.col(["f0aa28", "dc4a3a", "9fd8bd"][q], .4), 10)
		"hubi":
			k.cyl(Vector3(8.2, 0, -4.0), 2.2, .12, Kit.col("5f6a7a", .3), 28); k.box(Vector3(8.2, .13, -4.0), Vector3(.3, .03, 1.6), cr, .01); for x: float in [-.5, .5]: k.box(Vector3(8.2 + x, .13, -4.0), Vector3(.3, .03, 1.8), cr, .01)
			k.ball(Vector3(8.2, 1.7, -3.8), Vector3(1.05, .95, 1.3), bl, 20); k.ball(Vector3(8.2, 1.8, -3.0), Vector3(.86, .74, .7), Kit.col("bfe4f2", .97), 16); k.box(Vector3(8.2, 1.9, -5.7), Vector3(.3, .34, 2.2), bl, .1, 2, Basis(Vector3.RIGHT, -.06)); k.box(Vector3(8.2, 2.3, -6.7), Vector3(.12, .9, .5), cr, .04, 1)
			k.cyl(Vector3(8.2, 2.6, -3.8), .12, .4, ink, 10); for q in 2: k.box(Vector3(8.2, 3.02, -3.8), Vector3(5.0, .06, .34), cr, .02, 1, Basis(Vector3.UP, .5 + q * PI / 2)); for s: float in [-.7, .7]: k.box(Vector3(8.2 + s, .5, -3.8), Vector3(.12, .12, 2.2), st, .04, 1); k.box(Vector3(8.2 + s * .85, .8, -3.8), Vector3(.1, .6, .1), st, .02)
		"marke":
			k.box(Vector3(3.2, .6, -5.0), Vector3(2.2, 1.2, 1.4), Kit.col("8a8f98", .3), .12, 2); k.lathe(Vector3(3.2, 1.2, -5.0), [[.5, 0], [.2, .4], [.2, 2.4]], gd, 14); var m := Vector3(3.2, 6.0, -5.0); for q in 6: var b := Basis(Vector3.BACK, q * TAU / 6); k.box(m + b * Vector3(0, 1.5, 0), Vector3(1.7, 2.0, .5), gd, .1, 1, b, Vector2(.05, 1)); k.ball(m + b * Vector3(0, 2.6, 0), Vector3.ONE * .28, gd, 12)
			k.cyl(m - Vector3(0, 0, .32), 1.5, .64, gd, 28, Basis(Vector3.RIGHT, PI / 2), .08); k.cyl(m + Vector3(0, 0, .3), 1.1, .1, bl, 26, Basis(Vector3.RIGHT, PI / 2)); for q in 5: k.box(m + Vector3(0, 0, .44) + Basis(Vector3.BACK, q * TAU / 5) * Vector3(0, .38, 0), Vector3(.5, .7, .1), cr, .03, 1, Basis(Vector3.BACK, q * TAU / 5), Vector2(.1, 1))

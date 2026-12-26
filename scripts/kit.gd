class_name Kit
extends RefCounted
## Baukasten: runde Formen aus Code, alle in einem Netz gesammelt. Farbe.a = Glanz
var v := PackedVector3Array()
var n := PackedVector3Array()
var c := PackedColorArray()
var ix := PackedInt32Array()
var tf := Transform3D.IDENTITY

static func col(h: String, gloss := .35) -> Color: var k := Color(h); k.a = gloss; return k

func _add(p: Vector3, no: Vector3, k: Color) -> void: v.append(tf * p); n.append((tf.basis * no).normalized()); c.append(k)

# Vorlagen je Feinheit: Die Engine verschiebt und dreht ganze Listen auf einmal, das ist viel schneller als Ecke für Ecke
static var _ecken := {}           # seg -> [8 Eckgruppen, Vorzeichen, alle Richtungen, Dreiecke]
static var _kreis := {}           # seg -> Einheitskreis
static var _ringe := {}           # [seg, Ringe] -> Dreiecke
static func _vorlage(seg: int) -> Array:
	if _ecken.has(seg): return _ecken[seg]
	var g: Array[PackedVector3Array] = []; var vz: Array[Vector3] = []; var wo := []; var m := (seg + 1) * 2
	for q in 8: g.append(PackedVector3Array()); vz.append(Vector3(1 if q & 1 else -1, 1 if q & 2 else -1, 1 if q & 4 else -1))
	for f in 6:
		var ax := f / 2; var sg := 1 if f % 2 == 0 else -1; var u := (ax + 1) % 3; var w := (ax + 2) % 3
		for a in m:
			for b in m:
				var d := Vector3.ZERO; d[ax] = sg; d[u] = -(1.0 - float(a) / seg) if a <= seg else float(a - seg - 1) / seg; d[w] = -(1.0 - float(b) / seg) if b <= seg else float(b - seg - 1) / seg
				var q := (int(sg > 0) << ax) | (int(a > seg) << u) | (int(b > seg) << w); wo.append([q, g[q].size()]); g[q].append(d.normalized())
	var ab := [0]; for q in 7: ab.append(ab[q] + g[q].size())
	var alle := PackedVector3Array(); for q in 8: alle.append_array(g[q])
	var tri := PackedInt32Array()
	for f in 6:
		for a in m - 1:
			for b in m - 1:
				var e := []; for z: int in [0, 1, m, m + 1]: var q: Array = wo[f * m * m + a * m + b + z]; e.append(ab[q[0]] + q[1])
				if f % 2 == 0: tri.append_array([e[0], e[1], e[2], e[1], e[3], e[2]])
				else: tri.append_array([e[0], e[2], e[1], e[1], e[2], e[3]])
	_ecken[seg] = [g, vz, alle, tri]; return _ecken[seg]
func _farbe(k: Color, m: int) -> void: var cc := PackedColorArray(); cc.resize(m); cc.fill(k); c.append_array(cc)
func _dreiecke(tri: PackedInt32Array, b: int) -> void:
	var o := ix.size(); var m := tri.size(); ix.resize(o + m)
	for i in m: ix[o + i] = tri[i] + b

## Quader mit runden Kanten. taper verjüngt nach oben (Dächer, Pfosten)
func box(at: Vector3, size: Vector3, k: Color, r := .07, seg := 1, rot := Basis.IDENTITY, taper := Vector2.ONE) -> Kit:
	if taper != Vector2.ONE: return _box_schraeg(at, size, k, r, seg, rot, taper)
	var h := size * .5; r = minf(r, minf(h.x, minf(h.y, h.z)) * .98); var inn := h - Vector3.ONE * r; var t := tf * Transform3D(rot, at); var b := v.size(); var q := _vorlage(seg); var g: Array[PackedVector3Array] = q[0]; var sb := Basis(t.basis.x * r, t.basis.y * r, t.basis.z * r)
	for i in 8: v.append_array(Transform3D(sb, t * (inn * (q[1][i] as Vector3))) * g[i])
	n.append_array(Transform3D(t.basis, Vector3.ZERO) * (q[2] as PackedVector3Array)); _farbe(k, v.size() - b); _dreiecke(q[3], b); return self
func _box_schraeg(at: Vector3, size: Vector3, k: Color, r := .07, seg := 1, rot := Basis.IDENTITY, taper := Vector2.ONE) -> Kit:
	var h := size * .5; r = minf(r, minf(h.x, minf(h.y, h.z)) * .98); var inn := h - Vector3.ONE * r
	var st := PackedFloat32Array()
	for i in seg + 1: st.append(-1.0 + float(i) / (seg + 1))
	var m := st.size() * 2
	for f in 6:
		var ax := f / 2; var sg := 1.0 if f % 2 == 0 else -1.0; var u := (ax + 1) % 3; var w := (ax + 2) % 3; var b := v.size()
		for i in m:
			for j in m:
				var p := Vector3.ZERO; p[ax] = h[ax] * sg
				# In den Ecken fein, dazwischen eine einzige Fläche
				p[u] = -inn[u] - r * (1.0 - float(i) / seg) if i <= seg else inn[u] + r * float(i - seg - 1) / seg
				p[w] = -inn[w] - r * (1.0 - float(j) / seg) if j <= seg else inn[w] + r * float(j - seg - 1) / seg
				var q := p.clamp(-inn, inn); var d := (p - q).normalized(); var o := q + d * r
				var t := (o.y + h.y) / size.y
				if taper != Vector2.ONE:
					d.y += absf(d.x) * (1 - taper.x) * h.x / size.y + absf(d.z) * (1 - taper.y) * h.z / size.y
					o.x *= lerpf(1, taper.x, t); o.z *= lerpf(1, taper.y, t); d = d.normalized()
				_add(at + rot * o, rot * d, k)
		for i in m - 1:
			for j in m - 1:
				var a := b + i * m + j
				if sg > 0: ix.append_array([a, a + 1, a + m, a + 1, a + m + 1, a + m])
				else: ix.append_array([a, a + m, a + 1, a + 1, a + m, a + m + 1])
	return self

static func _rund(seg: int) -> PackedVector3Array:
	if not _kreis.has(seg): var o := PackedVector3Array(); for i in seg + 1: o.append(Vector3(cos(TAU * i / seg), 0, sin(TAU * i / seg))); _kreis[seg] = o
	return _kreis[seg]
static func _netzwerk(seg: int, m: int) -> PackedInt32Array:
	var k := seg * 1000 + m
	if not _ringe.has(k):
		var o := PackedInt32Array(); for j in m - 1: for i in seg: var a := j * (seg + 1) + i; o.append_array([a, a + 1, a + seg + 1, a + 1, a + seg + 2, a + seg + 1])
		_ringe[k] = o
	return _ringe[k]
## Drehkörper: Profil aus [Radius, Höhe], von unten nach oben
func lathe(at: Vector3, prof: Array, k: Color, seg := 14, rot := Basis.IDENTITY) -> Kit:
	var b := v.size(); var m := prof.size(); var t := tf * Transform3D(rot, at); var bs := t.basis; var kr := _rund(seg)
	for j in m:
		var a: Array = prof[maxi(0, j - 1)]; var z: Array = prof[mini(m - 1, j + 1)]; var dn := Vector2(z[1] - a[1], a[0] - z[0]).normalized(); var ra: float = prof[j][0]
		v.append_array(Transform3D(Basis(bs.x * ra, bs.y, bs.z * ra), t * Vector3(0, prof[j][1], 0)) * kr); n.append_array(Transform3D(Basis(bs.x * dn.x, bs.y, bs.z * dn.x), bs.y * dn.y) * kr)
	_farbe(k, v.size() - b); _dreiecke(_netzwerk(seg, m), b); return self

func cyl(at: Vector3, r: float, h: float, k: Color, seg := 14, rot := Basis.IDENTITY, e := .06) -> Kit:
	e = minf(e, minf(r * .5, h * .4))
	return lathe(at, [[0.0, 0.0], [r - e, 0.0], [r - e * .3, e * .3], [r, e], [r, h - e], [r - e * .3, h - e * .3], [r - e, h], [0.0, h]], k, seg, rot)

func ball(at: Vector3, r: Vector3, k: Color, seg := 12, rot := Basis.IDENTITY) -> Kit:
	var b := v.size(); var rows := maxi(4, seg / 2 + 1); var t := tf * Transform3D(rot, at); var bs := t.basis; var kr := _rund(seg)
	for j in rows + 1:
		var w := PI * j / rows - PI * .5; var co := cos(w); var si := sin(w)
		v.append_array(Transform3D(Basis(bs.x * (co * r.x), bs.y, bs.z * (co * r.z)), t * Vector3(0, si * r.y, 0)) * kr); n.append_array(Transform3D(Basis(bs.x * (co / r.x), bs.y, bs.z * (co / r.z)), bs.y * (si / r.y)) * kr)
	_farbe(k, v.size() - b); _dreiecke(_netzwerk(seg, rows + 1), b); return self

func mesh() -> ArrayMesh:
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = n; a[Mesh.ARRAY_COLOR] = c; a[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m

## Fertige Netze wiederverwenden: beim ersten Mal bauen, danach nur noch holen
static var _lager := {}
static func lager(n: String, bau: Callable) -> ArrayMesh:
	if not _lager.has(n): var q := Kit.new(); bau.call(q); _lager[n] = q.mesh()
	return _lager[n]
static func stueck(m: Mesh, shadow := true) -> MeshInstance3D:
	var o := MeshInstance3D.new(); o.mesh = m; o.material_override = material(); if not shadow: o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return o

static var mat: ShaderMaterial
static func material() -> ShaderMaterial:
	if not mat: mat = ShaderMaterial.new(); mat.shader = load("res://shaders/toy.gdshader")
	return mat

func node(shadow := true) -> MeshInstance3D:
	var o := MeshInstance3D.new(); o.mesh = mesh(); o.material_override = material()
	if not shadow: o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return o

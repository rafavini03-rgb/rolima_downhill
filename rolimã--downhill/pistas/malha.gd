class_name Malha
extends RefCounted
## Monta malhas low poly com cor por vertice e normais planas, e colisao com o mesmo desenho.

var _v := PackedVector3Array()
var _n := PackedVector3Array()
var _c := PackedColorArray()

## Verdadeiro para lampadas, fogo e bandeirinhas a noite: a cor aparece inteira, sem luz.
var acesa := false

static var _material: StandardMaterial3D
static var _material_aceso: StandardMaterial3D


static func material() -> StandardMaterial3D:
	if _material == null:
		_material = StandardMaterial3D.new()
		_material.vertex_color_use_as_albedo = true
		_material.vertex_color_is_srgb = true
		_material.roughness = 0.9
	return _material


static func material_aceso() -> StandardMaterial3D:
	if _material_aceso == null:
		_material_aceso = material().duplicate()
		_material_aceso.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return _material_aceso


## Na chuva tudo escurece um pouco e brilha.
static func molhar(sim: bool) -> void:
	material().albedo_color = Color(0.8, 0.83, 0.9) if sim else Color.WHITE
	material().roughness = 0.45 if sim else 0.9


## Vertices em sentido horario vistos de fora, como o Godot espera.
func tri(a: Vector3, b: Vector3, c: Vector3, cor: Color) -> void:
	var n := (c - a).cross(b - a).normalized()
	_v.append_array([a, b, c])
	_n.append_array([n, n, n])
	_c.append_array([cor, cor, cor])


func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, cor: Color) -> void:
	tri(a, b, c, cor)
	tri(a, c, d, cor)


## Caixa com o fundo no plano y = 0 de t. topo encolhe a face de cima.
func caixa(t: Transform3D, tam: Vector3, cor: Color, topo := 1.0) -> void:
	var x := tam.x * 0.5
	var z := tam.z * 0.5
	var p: Array[Vector3] = []
	for e in [Vector3(-x, 0, -z), Vector3(x, 0, -z), Vector3(x, 0, z), Vector3(-x, 0, z)]:
		p.append(t * e)
	for e in [Vector3(-x, 0, -z), Vector3(x, 0, -z), Vector3(x, 0, z), Vector3(-x, 0, z)]:
		p.append(t * Vector3(e.x * topo, tam.y, e.z * topo))
	quad(p[4], p[5], p[6], p[7], cor)
	quad(p[3], p[2], p[1], p[0], cor)
	for i in 4:
		var j := (i + 1) % 4
		quad(p[i], p[j], p[j + 4], p[i + 4], cor)


func cilindro(t: Transform3D, r0: float, r1: float, h: float, cor: Color, lados := 8) -> void:
	for i in lados:
		var a := TAU * i / lados
		var b := TAU * (i + 1) / lados
		var pa := Vector3(cos(a), 0, sin(a))
		var pb := Vector3(cos(b), 0, sin(b))
		var up := Vector3.UP * h
		quad(t * (pb * r0), t * (pb * r1 + up), t * (pa * r1 + up), t * (pa * r0), cor)
		tri(t * up, t * (pa * r1 + up), t * (pb * r1 + up), cor)
		tri(t * Vector3.ZERO, t * (pb * r0), t * (pa * r0), cor)


## Triangulo virado para longe de `centro`, para formas convexas.
func _tri_fora(centro: Vector3, a: Vector3, b: Vector3, c: Vector3, cor: Color) -> void:
	if (c - a).cross(b - a).dot(a + b + c - centro * 3.0) >= 0.0:
		tri(a, b, c, cor)
	else:
		tri(a, c, b, cor)


func _quad_fora(centro: Vector3, a: Vector3, b: Vector3, c: Vector3, d: Vector3, cor: Color) -> void:
	_tri_fora(centro, a, b, c, cor)
	_tri_fora(centro, a, c, d, cor)


## Bola achatavel, com o centro na origem de t. corte < 1 para antes de fechar embaixo (chapeu, cabelo).
func bola(t: Transform3D, raios: Vector3, cor: Color, lados := 8, aneis := 5, corte := 1.0) -> void:
	for j in aneis:
		var f0 := PI * corte * j / aneis
		var f1 := PI * corte * (j + 1) / aneis
		for i in lados:
			var a0 := TAU * i / lados
			var a1 := TAU * (i + 1) / lados
			var p: Array[Vector3] = []
			for q: Vector2 in [Vector2(a0, f0), Vector2(a1, f0), Vector2(a1, f1), Vector2(a0, f1)]:
				p.append(t * (Vector3(cos(q.x) * sin(q.y), cos(q.y), sin(q.x) * sin(q.y)) * raios))
			if j > 0:
				_tri_fora(t.origin, p[0], p[1], p[2], cor)
			if j < aneis - 1 or corte < 1.0:
				_tri_fora(t.origin, p[0], p[2], p[3], cor)


## Cano de `a` ate `b`, dentro de t.
func cano(t: Transform3D, a: Vector3, b: Vector3, ra: float, rb: float, cor: Color, lados := 6) -> void:
	var y := (b - a).normalized()
	var x := y.cross(Vector3.BACK if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	cilindro(t * Transform3D(Basis(x, y, x.cross(y)), a), ra, rb, a.distance_to(b), cor, lados)


## Caixa com as quinas chanfradas e o fundo em y = 0.
func bloco(t: Transform3D, tam: Vector3, cor: Color, r := 0.03, topo := 1.0) -> void:
	var c := t * Vector3(0, tam.y * 0.5, 0)
	var h := tam * 0.5
	r = minf(r, minf(h.x, minf(h.y, h.z)) * 0.9)
	var v := {}
	for x: int in [-1, 1]:
		for y: int in [-1, 1]:
			for z: int in [-1, 1]:
				var e := topo if y > 0 else 1.0
				var q := Vector3(x * h.x * e, h.y + y * h.y, z * h.z * e)
				v[Vector3i(x, y, z)] = [t * (q - Vector3(0, y * r, z * r)), t * (q - Vector3(x * r, 0, z * r)), t * (q - Vector3(x * r, y * r, 0))]
				var w: Array = v[Vector3i(x, y, z)]
				_tri_fora(c, w[0], w[1], w[2], cor)
	for i: int in [-1, 1]:
		_quad_fora(c, v[Vector3i(i, -1, -1)][0], v[Vector3i(i, 1, -1)][0], v[Vector3i(i, 1, 1)][0], v[Vector3i(i, -1, 1)][0], cor)
		_quad_fora(c, v[Vector3i(-1, i, -1)][1], v[Vector3i(1, i, -1)][1], v[Vector3i(1, i, 1)][1], v[Vector3i(-1, i, 1)][1], cor)
		_quad_fora(c, v[Vector3i(-1, -1, i)][2], v[Vector3i(1, -1, i)][2], v[Vector3i(1, 1, i)][2], v[Vector3i(-1, 1, i)][2], cor)
		for k: int in [-1, 1]:
			var a: Array = v[Vector3i(i, k, -1)]
			var b: Array = v[Vector3i(i, k, 1)]
			_quad_fora(c, a[0], a[1], b[1], b[0], cor)
			a = v[Vector3i(i, -1, k)]
			b = v[Vector3i(i, 1, k)]
			_quad_fora(c, a[0], a[2], b[2], b[0], cor)
			a = v[Vector3i(-1, i, k)]
			b = v[Vector3i(1, i, k)]
			_quad_fora(c, a[1], a[2], b[2], b[1], cor)


## Telhado de duas aguas, com a cumeeira ao longo de Z e os oitoes na cor da parede.
func telhado(t: Transform3D, tam: Vector3, cor: Color, parede: Color) -> void:
	var x := tam.x * 0.5
	var z := tam.z * 0.5
	var c := t * Vector3(0, tam.y * 0.3, 0)
	var e := Vector3(0, 0.16, 0)
	var a := [Vector3(-x, 0, -z), Vector3(x, 0, -z), Vector3(x, 0, z), Vector3(-x, 0, z)]
	var k0 := Vector3(0, tam.y, -z)
	var k1 := Vector3(0, tam.y, z)
	_quad_fora(c, t * a[0], t * a[3], t * (k1 + e), t * (k0 + e), cor)
	_quad_fora(c, t * a[1], t * a[2], t * (k1 + e), t * (k0 + e), cor.darkened(0.08))
	_quad_fora(c, t * a[0], t * a[1], t * a[2], t * a[3], cor.darkened(0.3))
	var d := Vector3(0, 0, 0.25)
	_tri_fora(c, t * (a[0] + d), t * (a[1] + d), t * (k0 + d), parede)
	_tri_fora(c, t * (a[3] - d), t * (a[2] - d), t * (k1 - d), parede)


## Copia uma malha pronta para outro lugar. Bem mais rapido do que montar de novo.
func carimbar(outra: Malha, t: Transform3D) -> void:
	_v.append_array(t * outra._v)
	_n.append_array(Transform3D(t.basis.orthonormalized(), Vector3.ZERO) * outra._n)
	_c.append_array(outra._c)


func juntar(outra: Malha) -> void:
	_v.append_array(outra._v)
	_n.append_array(outra._n)
	_c.append_array(outra._c)


func vazia() -> bool:
	return _v.is_empty()


func malha() -> ArrayMesh:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = _v
	a[Mesh.ARRAY_NORMAL] = _n
	a[Mesh.ARRAY_COLOR] = _c
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	m.surface_set_material(0, material_aceso() if acesa else material())
	return m


func instancia(pai: Node, sombra := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = malha()
	if not sombra:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(mi)
	return mi


func colisao(pai: Node3D, camada: int, piso := &"") -> StaticBody3D:
	var forma := ConcavePolygonShape3D.new()
	forma.backface_collision = true
	forma.set_faces(_v)
	var corpo := StaticBody3D.new()
	corpo.collision_layer = camada
	corpo.collision_mask = 0
	if piso != &"":
		corpo.set_meta(&"piso", piso)
	var cs := CollisionShape3D.new()
	cs.shape = forma
	corpo.add_child(cs)
	pai.add_child(corpo)
	return corpo

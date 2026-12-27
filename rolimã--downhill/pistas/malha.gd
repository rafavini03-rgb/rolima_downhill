class_name Malha
extends RefCounted
## Monta malhas low poly com cor por vertice e normais planas, e colisao com o mesmo desenho.

var _v := PackedVector3Array()
var _n := PackedVector3Array()
var _c := PackedColorArray()

static var _material: StandardMaterial3D


static func material() -> StandardMaterial3D:
	if _material == null:
		_material = StandardMaterial3D.new()
		_material.vertex_color_use_as_albedo = true
		_material.vertex_color_is_srgb = true
		_material.roughness = 0.9
	return _material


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
	m.surface_set_material(0, material())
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

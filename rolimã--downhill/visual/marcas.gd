class_name Marcas
extends MultiMeshInstance3D
## Riscos no chao quando as rodas escorregam ou o chinelo arrasta. Os mais velhos sao reaproveitados.

const QUANTAS := 260

var carrinho: Carrinho
var _i := 0
var _antes := Vector3.INF


func _init(c: Carrinho) -> void:
	carrinho = c
	var q := PlaneMesh.new()
	q.size = Vector2(0.07, 1.0)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.08, 0.07, 0.1, 0.5)
	q.material = m
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = q
	multimesh.instance_count = QUANTAS
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3(-4000, -1000, -4000), Vector3(8000, 2000, 8000))
	limpar()


func limpar() -> void:
	for i in QUANTAS:
		multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3.DOWN * 900))
	_antes = Vector3.INF


func registrar() -> void:
	var c := carrinho
	if not visible or not c.no_chao() or c.estado != Carrinho.Estado.CORRENDO or maxf(c.derrapagem * 1.6, c.freando) < 0.4 or c.rapidez() < 4.0:
		_antes = Vector3.INF
		return
	var p := c.global_position
	if _antes == Vector3.INF or _antes.distance_to(p) > 4.0:
		_antes = p
		return
	var m := _antes.distance_to(p)
	if m < 0.4:
		return
	var b := Basis.looking_at((p - _antes).normalized(), c.normal)
	for x: float in [-0.45, 0.45]:
		multimesh.set_instance_transform(_i, Transform3D(b.scaled_local(Vector3(1, 1, m * 1.05)), (p + _antes) * 0.5 + b.x * x + c.normal * 0.03))
		_i = (_i + 1) % QUANTAS
	_antes = p

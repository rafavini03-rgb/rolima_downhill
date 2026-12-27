class_name CameraCorrida
extends Camera3D
## Segue o carrinho, abre com a velocidade e treme nas batidas.

var alvo: VisualCarrinho
## 0 desliga o tremor.
var tremor_maximo := 1.0
## No menu a camera so passeia em volta do carrinho.
var passeio := false
var _volta := 0.6

var _rumo := 0.0
var _tremor := 0.0
var _rolo := 0.0
var _altura := 0.0


func _init() -> void:
	far = 480.0


func seguir(v: VisualCarrinho) -> void:
	alvo = v
	tremor_maximo = Ajustes.ler("tremor")
	v.carrinho.tropecou.connect(func(_o: StringName) -> void: tremer(0.22))
	v.carrinho.bateu.connect(func(f: float, _p: Vector3) -> void: tremer(f * 0.06))
	v.carrinho.pousou.connect(func(f: float) -> void: tremer(f * 0.03))
	saltar()


func tremer(f: float) -> void:
	_tremor = minf(_tremor + f, 0.6)


func saltar() -> void:
	_rumo = alvo.carrinho.rumo
	_altura = alvo.carrinho.global_position.y
	_tremor = 0.0
	_rolo = 0.0
	fov = 66.0


func _process(dt: float) -> void:
	far = Ambiente.alcance
	if alvo == null:
		return
	var c := alvo.carrinho
	if passeio:
		_volta += dt * 0.16
		var centro := c.global_position + Vector3.UP * 0.55
		var frente := c.rumo - 0.35 + 0.6 * sin(_volta)
		global_position = centro + Vector3(-sin(frente), 0.34, -cos(frente)) * 3.1
		look_at(centro)
		# O menu fica do lado esquerdo, e o carrinho aparece no direito
		h_offset = -0.95
		fov = 56.0
		return
	h_offset = 0.0
	var v := c.rapidez()
	var rapido := clampf(v / 30.0, 0.0, 1.0)
	# Entre para onde o carrinho aponta e para onde ele anda, para a derrapagem aparecer
	var destino := c.rumo
	if v > 4.0 and c.estado == Carrinho.Estado.CORRENDO:
		destino = lerp_angle(c.rumo, atan2(-c.velocidade.x, -c.velocidade.z), 0.4)
	_rumo = lerp_angle(_rumo, destino, 1.0 - exp(-7.5 * dt))
	var p := alvo.global_position
	_altura = lerpf(_altura, p.y, 1.0 - exp(-20.0 * dt))
	p.y = _altura
	var f := Vector3(-sin(_rumo), 0, -cos(_rumo))
	var longe := lerpf(3.3, 3.9, rapido)
	var ladeira := clampf(c.frente().y, -0.35, 0.2)
	var alto := lerpf(1.75, 1.45, rapido) - c.abaixado * 0.22
	global_position = p - f * longe + Vector3.UP * (alto - ladeira * longe)
	look_at(p + f * 7.0 + Vector3.UP * (0.55 + ladeira * 7.0))
	_rolo = lerpf(_rolo, -c.inclinacao * 0.05 * rapido, 1.0 - exp(-6.0 * dt))
	_tremor = move_toward(_tremor, 0.0, 1.3 * dt)
	var t := (_tremor * _tremor * 0.5 + rapido * rapido * 0.0012) * tremor_maximo
	rotate_object_local(Vector3.BACK, _rolo + randf_range(-t, t))
	rotate_object_local(Vector3.RIGHT, randf_range(-t, t))
	fov = lerpf(fov, lerpf(66.0, 94.0, rapido * rapido), 1.0 - exp(-4.0 * dt))

class_name VisualCarrinho
extends Node3D
## So aparencia. Le o estado do Carrinho, interpola entre ticks e nunca muda a simulacao.

var carrinho: Carrinho
var cor := Color("e23d3d")
var camisa := Color("f7d038")
var _fantasma := false
var _malhas := {}  # no -> Malha: tudo o que mexe junto vira um desenho so

var _de := Transform3D.IDENTITY
var _ate := Transform3D.IDENTITY
var _base := Basis.IDENTITY
var _corpo := Node3D.new()      # tabua e rodas
var _eixo := Node3D.new()
var _piloto := Node3D.new()
var _tronco := Node3D.new()
var _braco_e := Node3D.new()
var _braco_d := Node3D.new()
var _perna_d := Node3D.new()
var _perna_e := Node3D.new()
var _rodas: Array[Node3D] = []
var _faiscas: Array[CPUParticles3D] = []
var _poeira: CPUParticles3D
var _quique := 0.0
var _giro := 0.0


func _init(c: Carrinho, cor_tabua: Color, cor_camisa := Color("f7d038")) -> void:
	carrinho = c
	cor = cor_tabua
	camisa = cor_camisa
	add_child(_corpo)
	_montar_tabua()
	_montar_piloto()
	for no: Node3D in _malhas:
		_malhas[no].instancia(no)
	_malhas.clear()
	_montar_efeitos()
	c.tombou.connect(func() -> void: _giro = 0.0)
	c.pousou.connect(func(f: float) -> void: _quique = minf(f * 0.02, 0.16))
	c.tropecou.connect(func(_o: StringName) -> void: _quique = 0.14)


## Transparente, sem sombra e sem efeitos.
func virar_fantasma() -> void:
	_fantasma = true
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.65, 0.92, 1.0, 0.34)
	for n: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		n.material_override = m
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _parte(pai: Node3D, tam: Vector3, pos: Vector3, c: Color, topo := 1.0) -> void:
	if not _malhas.has(pai):
		_malhas[pai] = Malha.new()
	_malhas[pai].caixa(Transform3D(Basis.IDENTITY, pos), tam, c, topo)


func _montar_tabua() -> void:
	_parte(_corpo, Vector3(0.52, 0.06, 1.55), Vector3(0, 0.2, 0.02), Color("d39a5b"))
	_parte(_corpo, Vector3(0.53, 0.065, 0.22), Vector3(0, 0.2, 0.5), cor)
	_parte(_corpo, Vector3(0.53, 0.065, 0.1), Vector3(0, 0.2, 0.2), cor)
	_parte(_corpo, Vector3(0.9, 0.07, 0.12), Vector3(0, 0.12, 0.55), Color("8f5f34"))
	_eixo.position = Vector3(0, 0, -0.6)
	_corpo.add_child(_eixo)
	_parte(_eixo, Vector3(1.0, 0.07, 0.13), Vector3(0, 0.12, 0), cor)
	for i in 4:
		var r := Node3D.new()
		var frente := i < 2
		var x := -0.5 if i % 2 == 0 else 0.5
		r.position = Vector3(x, 0.12, 0.0 if frente else 0.55)
		(_eixo if frente else _corpo).add_child(r)
		var m := Malha.new()
		var deitado := Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(0.05, 0, 0))
		m.cilindro(deitado, 0.12, 0.12, 0.1, Color("aeb6c4"), 10)
		m.cilindro(Transform3D(deitado.basis, Vector3(0.06, 0, 0)), 0.06, 0.06, 0.12, Color("4a4e5a"), 6)
		m.caixa(Transform3D(Basis.IDENTITY, Vector3(0, 0.07, 0)), Vector3(0.125, 0.045, 0.04), Color("e9eef7"))
		m.instancia(r)
		_rodas.append(r)


func _montar_piloto() -> void:
	var pele := Color("9c6239")
	var short := Color("2f6fd0")
	_piloto.position = Vector3(0, 0.26, 0.3)
	_corpo.add_child(_piloto)
	_parte(_piloto, Vector3(0.36, 0.17, 0.3), Vector3.ZERO, short)
	_piloto.add_child(_tronco)
	_tronco.position = Vector3(0, 0.12, 0.02)
	_parte(_tronco, Vector3(0.36, 0.46, 0.22), Vector3.ZERO, camisa, 1.08)
	_parte(_tronco, Vector3(0.385, 0.08, 0.24), Vector3(0, 0.2, 0), Color("2c9a55"))
	_parte(_tronco, Vector3(0.26, 0.27, 0.26), Vector3(0, 0.5, -0.02), pele)
	_parte(_tronco, Vector3(0.29, 0.12, 0.29), Vector3(0, 0.68, -0.02), cor, 0.85)
	_parte(_tronco, Vector3(0.24, 0.03, 0.16), Vector3(0, 0.68, 0.18), cor.darkened(0.25))
	for x: float in [-0.065, 0.065]:
		_parte(_tronco, Vector3(0.065, 0.075, 0.02), Vector3(x, 0.61, -0.155), Color("ffffff"))
		_parte(_tronco, Vector3(0.03, 0.045, 0.02), Vector3(x, 0.615, -0.166), Color("1d1a24"))
	_parte(_tronco, Vector3(0.12, 0.035, 0.02), Vector3(0, 0.535, -0.155), Color("fff4e6"))
	for l: float in [-1.0, 1.0]:
		var b := _braco_e if l < 0 else _braco_d
		b.position = Vector3(l * 0.22, 0.4, 0)
		_tronco.add_child(b)
		_parte(b, Vector3(0.1, 0.1, 0.5), Vector3(0, -0.05, -0.24), pele)
		_parte(b, Vector3(0.13, 0.13, 0.18), Vector3(0, -0.065, -0.06), camisa)
		var p := _perna_e if l < 0 else _perna_d
		p.position = Vector3(l * 0.12, 0.08, -0.08)
		_piloto.add_child(p)
		_parte(p, Vector3(0.14, 0.14, 0.34), Vector3(0, -0.05, -0.17), short)
		_parte(p, Vector3(0.11, 0.11, 0.4), Vector3(0, -0.05, -0.5), pele)
		_parte(p, Vector3(0.12, 0.24, 0.07), Vector3(0, -0.07, -0.72), Color("3fa7e0"))


func _particulas(quantas: int, tam: float, c: Color, vida: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = quantas
	p.lifetime = vida
	p.emitting = false
	p.local_coords = false
	var m := BoxMesh.new()
	m.size = Vector3.ONE * tam
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.material = mat
	p.mesh = m
	p.color = c
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(p)
	return p


func _montar_efeitos() -> void:
	for x: float in [-0.5, 0.5]:
		var f := _particulas(22, 0.035, Color(1.0, 0.75, 0.25), 0.35)
		f.position = Vector3(x, 0.04, 0.55)
		f.direction = Vector3(0, 0.5, 1)
		f.spread = 28.0
		f.initial_velocity_min = 2.0
		f.initial_velocity_max = 5.0
		_faiscas.append(f)
	_poeira = _particulas(26, 0.16, Color(0.85, 0.78, 0.66, 0.45), 0.7)
	_poeira.position = Vector3(0, 0.08, 0.7)
	_poeira.direction = Vector3(0, 1, 0.6)
	_poeira.spread = 45.0
	_poeira.gravity = Vector3(0, 0.6, 0)
	_poeira.initial_velocity_min = 0.6
	_poeira.initial_velocity_max = 1.6


func _alvo() -> Transform3D:
	var f := carrinho.frente()
	return Transform3D(Basis.looking_at(f, carrinho.normal), carrinho.global_position)


## Depois de um reinicio nao se desenha o caminho entre os dois lugares.
func saltar() -> void:
	_ate = _alvo()
	_de = _ate
	_base = _ate.basis
	_quique = 0.0
	for f in _faiscas:
		f.emitting = false


## Chamado depois de cada tick da simulacao.
func registrar() -> void:
	_de = _ate
	_ate = _alvo()
	if _de.origin.distance_to(_ate.origin) > 3.0:
		saltar()


func _process(dt: float) -> void:
	var t := _de.interpolate_with(_ate, Engine.get_physics_interpolation_fraction())
	_base = _base.slerp(t.basis, 1.0 - exp(-22.0 * dt)).orthonormalized()
	global_transform = Transform3D(_base, t.origin)
	var c := carrinho
	var v := c.rapidez()
	_quique = move_toward(_quique, 0.0, 0.6 * dt)
	var treme := clampf(v / 30.0, 0.0, 1.0) * (0.03 if c.piso == &"escada" else 0.006) if c.no_chao() else 0.0
	_corpo.position.y = randf_range(-treme, treme) - _quique * 0.3
	_corpo.rotation.z = -c.inclinacao * 0.05 - c.pecas_perdidas * 0.03
	_eixo.rotation.y = -c.direcao * 0.38
	for i in 4:
		_rodas[i].rotation.x -= v * dt / 0.12
		_rodas[i].visible = i != 3 or c.pecas_perdidas < 2
	if c.estado == Carrinho.Estado.TOMBO:
		_animar_tombo(c.tempo_tombo)
	else:
		_animar_pilotando(dt)
	var correndo: bool = c.estado == Carrinho.Estado.CORRENDO and c.no_chao() and not _fantasma and Ajustes.ler("particulas")
	var forca := maxf(c.derrapagem, absf(c.direcao) * clampf((v - 12.0) / 12.0, 0.0, 0.8))
	for i in 2:
		# As rodas de fora da curva carregam o peso e soltam faisca
		var fora := (c.direcao > 0.0) == (i == 0)
		_faiscas[i].emitting = correndo and forca > 0.4 and v > 9.0 and (fora or c.derrapagem > 0.4)
	_poeira.emitting = correndo and v > 5.0 and (c.piso != &"asfalto" or c.freando > 0.3)


func _animar_pilotando(dt: float) -> void:
	var c := carrinho
	var k := 1.0 - exp(-14.0 * dt)
	_piloto.position = _piloto.position.lerp(Vector3(c.inclinacao * 0.12, 0.26 + _quique, 0.3), k)
	var ar := 0.0 if c.no_chao() else 1.0
	_piloto.rotation = _piloto.rotation.lerp(Vector3.ZERO, k)
	# Abaixado, o piloto deita para tras e some do vento
	_tronco.rotation = _tronco.rotation.lerp(Vector3(lerpf(0.12, 1.12, c.abaixado) - c.freando * 0.1, 0, -c.inclinacao * 0.62), k)
	var bx := lerpf(-0.55, 0.25, c.abaixado) + ar * 1.6
	_braco_e.rotation = _braco_e.rotation.lerp(Vector3(bx, 0.0, 0), k)
	_braco_d.rotation = _braco_d.rotation.lerp(Vector3(bx, 0.0, 0), k)
	_perna_d.rotation = _perna_d.rotation.lerp(Vector3(-0.32 * c.freando + ar * 0.5, -0.75 * c.freando, 0), k)
	_perna_e.rotation = _perna_e.rotation.lerp(Vector3(ar * 0.35, 0, 0), k)


## Voa, rola, senta tonto e corre de volta. Dura o mesmo que Carrinho.TEMPO_TOMBO.
func _animar_tombo(t: float) -> void:
	const VOO := 0.75
	const ROLA := 1.35
	const VOLTA := 1.75
	var z := 0.0
	var y := 0.26
	var gira := Vector3.ZERO
	if t < VOO:
		var x := t / VOO
		z = -4.5 * x
		y = 0.26 + 2.0 * sin(x * PI)
		gira = Vector3(-TAU * x, 0, 1.2 * sin(x * PI))
	elif t < ROLA:
		var x := (t - VOO) / (ROLA - VOO)
		z = -4.5 - 1.8 * (1.0 - (1.0 - x) * (1.0 - x))
		y = 0.26 + 0.25 * absf(sin(x * TAU))
		gira = Vector3(-TAU * x, 0, 0)
	elif t < VOLTA:
		z = -6.3
		y = 0.1
		gira = Vector3(0, sin(t * 16.0) * 0.35, sin(t * 11.0) * 0.12)
	else:
		var x := clampf((t - VOLTA) / (Carrinho.TEMPO_TOMBO - VOLTA), 0.0, 1.0)
		z = lerpf(-6.3, 0.3, x)
		y = 0.6 + 0.1 * absf(sin(t * 20.0))
		gira = Vector3(0, PI, 0)
	var correndo := t >= VOLTA
	var passo := sin(t * 24.0)
	_piloto.position = Vector3(0, y, z)
	_piloto.rotation = gira
	_tronco.rotation = Vector3(-0.2 if correndo else 0.0, 0, 0)
	_braco_e.rotation = Vector3(1.2 + passo * 0.8 if correndo else 1.3 + sin(t * 23.0) * 0.6, 0, 0)
	_braco_d.rotation = Vector3(1.2 - passo * 0.8 if correndo else 1.3 - sin(t * 23.0) * 0.6, 0, 0)
	_perna_e.rotation = Vector3(-1.5 + passo * 0.8 if correndo else sin(t * 19.0) * 0.5, 0, 0)
	_perna_d.rotation = Vector3(-1.5 - passo * 0.8 if correndo else -sin(t * 19.0) * 0.5, 0, 0)

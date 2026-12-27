class_name VisualCarrinho
extends Node3D
## So aparencia. Le o estado do Carrinho, interpola entre ticks e nunca muda a simulacao.

var carrinho: Carrinho
var modelo := "tabua"
var piloto := "zeca"
var cor := Color("e23d3d")
var _fantasma := false
## Quanto o piloto acena e balanca parado. O menu usa.
var pose := 0.0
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
var _raios := PackedFloat32Array()
var _solta := Node3D.new()      # cai na primeira batida forte
var _rabo: Node3D
## Onde o piloto senta.
var _assento := Vector3(0, 0.26, 0.3)
var _faiscas: Array[CPUParticles3D] = []
var _poeira: CPUParticles3D
var _quique := 0.0
var _giro := 0.0


## aparencia: {carro, piloto, cor}. O que faltar fica no padrao.
func _init(c: Carrinho, aparencia := {}) -> void:
	carrinho = c
	modelo = aparencia.get("carro", modelo)
	piloto = aparencia.get("piloto", piloto)
	cor = aparencia.get("cor", cor)
	add_child(_corpo)
	_corpo.add_child(_eixo)
	_corpo.add_child(_solta)
	_eixo.position = Vector3(0, 0, -0.6)
	call("_montar_" + modelo)
	_montar_piloto(CatalogoPilotos.PILOTOS[piloto])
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


func _em(pai: Node3D) -> Malha:
	if not _malhas.has(pai):
		_malhas[pai] = Malha.new()
	return _malhas[pai]


func _parte(pai: Node3D, tam: Vector3, pos: Vector3, c: Color, topo := 1.0, quina := 0.02) -> void:
	_em(pai).bloco(Transform3D(Basis.IDENTITY, pos), tam, c, quina, topo)


func _bola(pai: Node3D, raios: Vector3, pos: Vector3, c: Color, lados := 8, aneis := 6, corte := 1.0, gira := Basis.IDENTITY) -> void:
	_em(pai).bola(Transform3D(gira, pos), raios, c, lados, aneis, corte)


func _cano(pai: Node3D, a: Vector3, b: Vector3, ra: float, rb: float, c: Color, lados := 7) -> void:
	_em(pai).cano(Transform3D.IDENTITY, a, b, ra, rb, c, lados)


# --- Carrinhos ---

func _roda(pai: Node3D, pos: Vector3, raio := 0.12, larga := 0.1, borracha := false) -> void:
	var r := Node3D.new()
	r.position = pos
	pai.add_child(r)
	var m := Malha.new()
	var deitado := Basis(Vector3.BACK, PI / 2)
	var meia := larga * 0.5
	m.cilindro(Transform3D(deitado, Vector3(meia, 0, 0)), raio, raio, larga, Color("2c2d36") if borracha else Color("aeb6c4"), 12)
	m.cilindro(Transform3D(deitado, Vector3(meia + 0.01, 0, 0)), raio * 0.72, raio * 0.72, larga + 0.02, Color("cfd3da") if borracha else Color("6b7080"), 10)
	m.cilindro(Transform3D(deitado, Vector3(meia + 0.018, 0, 0)), raio * 0.4, raio * 0.4, larga + 0.036, Color("e2483d") if borracha else Color("d5dae4"), 8)
	# Bolinhas do rolamento: mostram a roda girando
	for i in 6:
		var a := TAU * i / 6.0
		m.caixa(Transform3D(Basis(Vector3.RIGHT, a), Vector3(0, cos(a) * raio * 0.56 - 0.01, sin(a) * raio * 0.56)), Vector3(larga + 0.034, 0.024, 0.024), Color("f4f7fc"))
	m.instancia(r)
	_rodas.append(r)
	_raios.append(raio)


## Eixo da frente, que gira com a direcao, eixo de tras e as quatro rodas de rolimã.
func _chassi(larga := 0.5) -> void:
	_parte(_eixo, Vector3(larga * 2.0 - 0.02, 0.08, 0.14), Vector3(0, 0.12, 0), cor)
	_em(_eixo).cilindro(Transform3D(Basis.IDENTITY, Vector3(0, 0.12, 0)), 0.05, 0.05, 0.17, Color("d5dae4"), 8)
	_parte(_corpo, Vector3(larga * 2.0 - 0.06, 0.08, 0.13), Vector3(0, 0.11, 0.55), Color("7d5230"))
	for x: float in [-larga, larga]:
		_roda(_eixo, Vector3(x, 0.12, 0))
	for x: float in [-larga, larga]:
		_roda(_corpo, Vector3(x, 0.12, 0.55))
	# Corda de guiar
	for x: float in [-1.0, 1.0]:
		_cano(_eixo, Vector3(x * larga * 0.8, 0.18, 0.02), Vector3(x * 0.12, 0.5, 0.42), 0.012, 0.012, Color("efe3c2"), 4)


func _montar_tabua() -> void:
	_chassi()
	for i in 3:
		_parte(_corpo, Vector3(0.18, 0.06, 1.55), Vector3((i - 1) * 0.185, 0.2, 0.02), [Color("d39a5b"), Color("dba566"), Color("c98f52")][i])
	for z: float in [-0.5, 0.15, 0.62]:
		_parte(_corpo, Vector3(0.58, 0.04, 0.1), Vector3(0, 0.245, z), cor)
		for x: float in [-0.22, 0.22]:
			_em(_corpo).cilindro(Transform3D(Basis.IDENTITY, Vector3(x, 0.285, z)), 0.02, 0.02, 0.012, Color("d5dae4"), 6)
	# Bandeirola atras
	_cano(_solta, Vector3(0.22, 0.24, 0.74), Vector3(0.22, 1.05, 0.8), 0.014, 0.01, Color("efe3c2"), 5)
	_em(_solta).tri(Vector3(0.22, 1.05, 0.8), Vector3(0.22, 0.82, 0.79), Vector3(0.22, 0.92, 1.12), cor)
	_em(_solta).tri(Vector3(0.22, 1.05, 0.8), Vector3(0.22, 0.92, 1.12), Vector3(0.22, 0.82, 0.79), cor)


func _montar_caixote() -> void:
	_chassi()
	_parte(_corpo, Vector3(0.6, 0.06, 1.5), Vector3(0, 0.19, 0.02), Color("c98f52"))
	for i in 3:
		var y := 0.27 + i * 0.13
		var c := cor if i == 1 else Color("d8a868")
		for x: float in [-0.33, 0.33]:
			_parte(_corpo, Vector3(0.035, 0.1, 1.0), Vector3(x, y, 0.22), c)
		_parte(_corpo, Vector3(0.68, 0.1, 0.035), Vector3(0, y, 0.73), c)
		if i < 2:
			_parte(_corpo, Vector3(0.68, 0.1, 0.035), Vector3(0, y, -0.3), c)
	for x: float in [-0.31, 0.31]:
		for z: float in [-0.27, 0.7]:
			_parte(_corpo, Vector3(0.05, 0.42, 0.05), Vector3(x, 0.25, z), Color("a87443"))
	# Fruta que sobrou da feira
	for p: Vector3 in [Vector3(-0.2, 0.32, 0.6), Vector3(0.02, 0.32, 0.62), Vector3(0.2, 0.32, 0.58), Vector3(0.1, 0.44, 0.61)]:
		_bola(_solta, Vector3.ONE * 0.085, p, Color("ff9a2e"), 7, 5)
	_assento = Vector3(0, 0.27, 0.2)


func _montar_porta() -> void:
	_chassi(0.54)
	_parte(_corpo, Vector3(0.82, 0.07, 1.75), Vector3(0, 0.2, 0.02), cor, 1.0, 0.015)
	for x: float in [-0.19, 0.19]:
		for par: Vector2 in [Vector2(-0.42, 0.62), Vector2(0.42, 0.72)]:
			_parte(_corpo, Vector3(0.3, 0.02, par.y), Vector3(x, 0.265, par.x), cor.darkened(0.18), 0.92, 0.008)
	_bola(_solta, Vector3.ONE * 0.05, Vector3(0.34, 0.32, 0.02), Color("ffcf3f"), 8, 6)
	_parte(_solta, Vector3(0.07, 0.015, 0.18), Vector3(0.34, 0.27, 0.02), Color("d9a52c"))
	for z: float in [-0.55, 0.6]:
		_parte(_corpo, Vector3(0.05, 0.09, 0.13), Vector3(-0.41, 0.19, z), Color("8d8f98"))
	_assento = Vector3(0, 0.27, 0.3)


func _montar_carrinho_de_mao() -> void:
	_roda(_eixo, Vector3(0, 0.19, -0.12), 0.19, 0.11, true)
	for x: float in [-1.0, 1.0]:
		_cano(_eixo, Vector3(x * 0.1, 0.19, -0.12), Vector3(x * 0.13, 0.36, 0.08), 0.022, 0.022, Color("8d8f98"))
		_cano(_corpo, Vector3(x * 0.14, 0.34, -0.55), Vector3(x * 0.3, 0.34, 0.6), 0.025, 0.025, Color("8d8f98"))
		_cano(_corpo, Vector3(x * 0.3, 0.34, 0.6), Vector3(x * 0.34, 0.52, 1.0), 0.025, 0.025, Color("8d8f98"))
		_cano(_corpo, Vector3(x * 0.335, 0.5, 0.94), Vector3(x * 0.35, 0.57, 1.12), 0.04, 0.04, Color("2c2d36"))
		_cano(_corpo, Vector3(x * 0.28, 0.34, 0.45), Vector3(x * 0.38, 0.12, 0.55), 0.025, 0.025, Color("8d8f98"))
		_roda(_corpo, Vector3(x * 0.42, 0.12, 0.55))
	_cano(_corpo, Vector3(-0.42, 0.12, 0.55), Vector3(0.42, 0.12, 0.55), 0.03, 0.03, Color("8d8f98"))
	# Cacamba aberta em cima, com a borda dobrada
	var m := _em(_corpo)
	var baixo := [Vector3(-0.24, 0.32, -0.3), Vector3(0.24, 0.32, -0.3), Vector3(0.28, 0.32, 0.5), Vector3(-0.28, 0.32, 0.5)]
	var alto := [Vector3(-0.34, 0.6, -0.62), Vector3(0.34, 0.6, -0.62), Vector3(0.42, 0.56, 0.68), Vector3(-0.42, 0.56, 0.68)]
	m.quad(baixo[0], baixo[1], baixo[2], baixo[3], cor.darkened(0.3))
	m.quad(baixo[3], baixo[2], baixo[1], baixo[0], cor.darkened(0.35))
	for i in 4:
		var j := (i + 1) % 4
		m.quad(baixo[i], baixo[j], alto[j], alto[i], cor)
		m.quad(alto[i], alto[j], baixo[j], baixo[i], cor.darkened(0.25))
		_cano(_corpo, alto[i], alto[j], 0.022, 0.022, cor.lightened(0.25), 5)
	_parte(_solta, Vector3(0.26, 0.16, 0.02), Vector3(0, 0.38, 0.62), Color("fbf6ea"))
	_assento = Vector3(0, 0.36, 0.26)


func _montar_sofa() -> void:
	_chassi(0.52)
	var claro := cor.lightened(0.12)
	_parte(_corpo, Vector3(0.9, 0.09, 1.2), Vector3(0, 0.18, 0.12), Color("7d5230"))
	_parte(_corpo, Vector3(0.62, 0.17, 0.72), Vector3(0, 0.26, 0.12), claro, 0.97, 0.06)
	_parte(_corpo, Vector3(0.9, 0.62, 0.2), Vector3(0, 0.26, 0.58), cor, 0.95, 0.07)
	for x: float in [-0.39, 0.39]:
		_parte(_corpo, Vector3(0.17, 0.36, 0.86), Vector3(x, 0.26, 0.14), cor, 1.0, 0.06)
		_cano(_corpo, Vector3(x, 0.62, -0.28), Vector3(x, 0.62, 0.56), 0.1, 0.1, cor.lightened(0.05), 8)
		_bola(_corpo, Vector3.ONE * 0.035, Vector3(x * 0.5, 0.7, 0.47), cor.darkened(0.3), 6, 4)
	_parte(_solta, Vector3(0.26, 0.24, 0.12), Vector3(-0.24, 0.45, 0.42), Color("ffd84d"), 1.0, 0.05)
	_parte(_corpo, Vector3(0.5, 0.05, 0.4), Vector3(0, 0.19, -0.55), Color("7d5230"))
	_assento = Vector3(0, 0.42, 0.22)


func _montar_tambor() -> void:
	_chassi()
	var m := _em(_corpo)
	# Meio tambor deitado, com bico, asa e escapamentos de lata
	for i in 6:
		var a0 := PI + PI * i / 6.0
		var a1 := PI + PI * (i + 1) / 6.0
		var p := [Vector3(cos(a0) * 0.33, 0.56 + sin(a0) * 0.36, 0.72), Vector3(cos(a1) * 0.33, 0.56 + sin(a1) * 0.36, 0.72)]
		var q := [p[0] - Vector3(0, 0, 1.15), p[1] - Vector3(0, 0, 1.15)]
		var bico := [Vector3(cos(a0) * 0.12, 0.42 + sin(a0) * 0.14, -0.98), Vector3(cos(a1) * 0.12, 0.42 + sin(a1) * 0.14, -0.98)]
		m.quad(q[0], q[1], p[1], p[0], cor.darkened(0.3))
		m.quad(p[0], p[1], q[1], q[0], cor if i % 3 else cor.lightened(0.14))
		m.quad(q[0], q[1], bico[1], bico[0], Color("fbf6ea") if i % 2 else cor)
		m.quad(bico[0], bico[1], q[1], q[0], Color("fbf6ea") if i % 2 else cor)
		m.tri(Vector3(0, 0.5, 0.72), p[1], p[0], cor.darkened(0.1))
		m.tri(Vector3(0, 0.5, 0.72), p[0], p[1], cor.darkened(0.1))
	_bola(_corpo, Vector3(0.13, 0.12, 0.1), Vector3(0, 0.38, -0.98), Color("e2483d"), 8, 5)
	_parte(_corpo, Vector3(0.24, 0.02, 0.62), Vector3(0, 0.5, -0.76), cor, 0.8)
	for x: float in [-0.3, 0.3]:
		_cano(_corpo, Vector3(x, 0.4, 0.62), Vector3(x * 1.1, 0.78, 0.84), 0.022, 0.022, Color("d5dae4"), 5)
		_cano(_corpo, Vector3(x * 1.2, 0.3, 0.35), Vector3(x * 1.25, 0.34, 0.95), 0.05, 0.065, Color("c4cad4"), 8)
	_parte(_solta, Vector3(0.86, 0.04, 0.22), Vector3(0, 0.78, 0.84), Color("ffcf3f"))
	for x: float in [-0.43, 0.43]:
		_parte(_solta, Vector3(0.03, 0.16, 0.26), Vector3(x, 0.72, 0.84), Color("e2483d"))
	_assento = Vector3(0, 0.29, 0.26)


# --- Pilotos ---

## So o rolima, para as fotos da escolha.
func esconder_piloto() -> void:
	_piloto.visible = false


func _montar_piloto(d: Dictionary) -> void:
	var pele: Color = d.pele
	var camisa: Color = d.camisa
	var short: Color = d.short
	var cao: bool = d.cabelo == "cachorro"
	_piloto.position = _assento
	_piloto.scale = d.tam
	_corpo.add_child(_piloto)
	_parte(_piloto, Vector3(0.36, 0.18, 0.3), Vector3.ZERO, short, 1.0, 0.05)
	_piloto.add_child(_tronco)
	_tronco.position = Vector3(0, 0.12, 0.02)
	_parte(_tronco, Vector3(0.33, 0.44, 0.24), Vector3.ZERO, camisa, 1.12, 0.06)
	if d.enfeite == "bigode":
		_bola(_tronco, Vector3(0.19, 0.2, 0.16), Vector3(0, 0.14, -0.06), camisa)
	if d.enfeite == "coleira":
		_parte(_tronco, Vector3(0.2, 0.32, 0.04), Vector3(0, 0.05, -0.115), Color("f6dfb6"), 0.8, 0.02)
	elif d.enfeite == "couro":
		for x: float in [-0.12, 0.12]:
			_parte(_tronco, Vector3(0.12, 0.42, 0.27), Vector3(x, 0.01, 0), d.detalhe, 1.1, 0.03)
	else:
		_parte(_tronco, Vector3(0.365, 0.08, 0.265), Vector3(0, 0.2, 0), d.detalhe, 1.02, 0.02)
	_cano(_tronco, Vector3(0, 0.42, 0), Vector3(0, 0.54, 0), 0.07, 0.07, pele)
	_montar_cabeca(d, pele)
	for l: float in [-1.0, 1.0]:
		var b := _braco_e if l < 0 else _braco_d
		b.position = Vector3(l * 0.21, 0.4, 0)
		_tronco.add_child(b)
		_cano(b, Vector3(0, 0, 0.02), Vector3(-l * 0.01, -0.02, -0.2), 0.075, 0.062, camisa)
		_cano(b, Vector3(-l * 0.01, -0.02, -0.18), Vector3(-l * 0.05, 0.0, -0.44), 0.05, 0.042, pele)
		_bola(b, Vector3(0.058, 0.055, 0.065), Vector3(-l * 0.055, 0.0, -0.48), d.pe if cao else pele, 7, 5)
		var p := _perna_e if l < 0 else _perna_d
		p.position = Vector3(l * 0.11, 0.08, -0.08)
		_piloto.add_child(p)
		_cano(p, Vector3(0, 0, 0.02), Vector3(0, 0.03, -0.3), 0.085, 0.078, short)
		_cano(p, Vector3(0, 0.03, -0.27), Vector3(0, -0.03, -0.62), 0.058, 0.046, pele)
		_parte(p, Vector3(0.11, 0.2, 0.09), Vector3(0, -0.08, -0.7), d.pe, 0.9, 0.03)
		if not cao:
			_parte(p, Vector3(0.12, 0.23, 0.03), Vector3(0, -0.1, -0.645), Color(d.pe).darkened(0.35), 0.95, 0.01)
	if cao:
		_rabo = Node3D.new()
		_rabo.position = Vector3(0, 0.1, 0.16)
		_piloto.add_child(_rabo)
		_cano(_rabo, Vector3.ZERO, Vector3(0, 0.22, 0.14), 0.045, 0.035, pele)
		_cano(_rabo, Vector3(0, 0.22, 0.14), Vector3(0, 0.36, 0.1), 0.035, 0.015, Color("f3dcb8"))


func _montar_cabeca(d: Dictionary, pele: Color) -> void:
	var n := _tronco
	var o := Vector3(0, 0.66, -0.02)
	var cab: Color = d.cor_cabelo
	_bola(n, Vector3(0.165, 0.17, 0.165), o, pele, 10, 7)
	for x: float in [-1.0, 1.0]:
		_bola(n, Vector3(0.038, 0.048, 0.02), o + Vector3(x * 0.062, 0.03, -0.147), Color.WHITE, 7, 5)
		_bola(n, Vector3(0.02, 0.028, 0.014), o + Vector3(x * 0.058, 0.028, -0.166), Color("1d1a24"), 6, 5)
	if d.cabelo == "cachorro":
		_parte(n, Vector3(0.15, 0.11, 0.16), o + Vector3(0, -0.11, -0.2), Color("f3dcb8"), 0.85, 0.03)
		_bola(n, Vector3(0.042, 0.03, 0.03), o + Vector3(0, 0.0, -0.28), Color("1d1a24"), 7, 5)
		_parte(n, Vector3(0.055, 0.02, 0.1), o + Vector3(0.02, -0.13, -0.24), Color("f2708a"), 1.0, 0.006)
		for x: float in [-1.0, 1.0]:
			_bola(n, Vector3(0.05, 0.12, 0.075), o + Vector3(x * 0.165, 0.05, 0.01), cab, 7, 5, 1.0, Basis(Vector3.BACK, x * 0.35))
		_cano(n, Vector3(0, 0.45, 0), Vector3(0, 0.5, 0), 0.1, 0.1, d.detalhe, 9)
		_bola(n, Vector3.ONE * 0.03, Vector3(0, 0.44, -0.11), Color("ffcf3f"), 6, 5)
		return
	_bola(n, Vector3(0.026, 0.024, 0.035), o + Vector3(0, -0.01, -0.17), pele.darkened(0.12), 6, 5)
	for x: float in [-1.0, 1.0]:
		_bola(n, Vector3(0.025, 0.042, 0.032), o + Vector3(x * 0.165, 0.0, 0.0), pele.darkened(0.08), 6, 5)
		_parte(n, Vector3(0.06, 0.016, 0.02), o + Vector3(x * 0.064, 0.09, -0.15), cab if d.cabelo != "coque" else Color("a9a9b4"), 1.0, 0.004)
	_parte(n, Vector3(0.062, 0.034, 0.02), o + Vector3(0, -0.095, -0.146), Color("fff4e6"), 1.7, 0.008)
	match d.cabelo:
		"curto":
			_bola(n, Vector3(0.18, 0.18, 0.18), o + Vector3(0, 0.02, 0.018), cab, 9, 6, 0.5)
		"black":
			_bola(n, Vector3(0.3, 0.27, 0.25), o + Vector3(0, 0.1, 0.08), cab, 10, 7)
		"coque":
			_bola(n, Vector3(0.185, 0.185, 0.18), o + Vector3(0, 0.02, 0.02), cab, 9, 6, 0.55)
			_bola(n, Vector3(0.09, 0.085, 0.09), o + Vector3(0, 0.22, 0.05), cab.darkened(0.06), 8, 6)
		"topete":
			_bola(n, Vector3(0.175, 0.175, 0.175), o + Vector3(0, 0.02, 0.018), cab.darkened(0.45), 9, 6, 0.45)
			for i in 5:
				_em(n).cilindro(Transform3D(Basis(Vector3.RIGHT, 0.35 + i * 0.12), o + Vector3(0, 0.15 - i * 0.02, -0.1 + i * 0.06)), 0.055, 0.0, 0.2, cab, 5)
		"careca":
			for x: float in [-1.0, 1.0]:
				_bola(n, Vector3(0.05, 0.075, 0.1), o + Vector3(x * 0.145, 0.0, 0.05), cab, 6, 5)
	match d.enfeite:
		"bone":
			_bola(n, Vector3(0.188, 0.17, 0.188), o + Vector3(0, 0.055, 0.0), cor, 10, 7, 0.5)
			_parte(n, Vector3(0.25, 0.028, 0.17), o + Vector3(0, 0.06, 0.24), cor.darkened(0.25), 0.9, 0.012)
			_bola(n, Vector3.ONE * 0.022, o + Vector3(0, 0.225, 0), Color.WHITE, 6, 4)
		"laco":
			for x: float in [-1.0, 1.0]:
				_bola(n, Vector3(0.085, 0.055, 0.03), o + Vector3(0.13 + x * 0.07, 0.29, -0.06), cor, 7, 5, 1.0, Basis(Vector3.BACK, x * 0.4))
				_bola(n, Vector3.ONE * 0.026, o + Vector3(x * 0.185, -0.07, 0.0), Color("ffcf3f"), 6, 5)
			_bola(n, Vector3.ONE * 0.034, o + Vector3(0.13, 0.29, -0.07), cor.darkened(0.2), 6, 5)
		"bigode":
			for x: float in [-1.0, 1.0]:
				_bola(n, Vector3(0.07, 0.03, 0.03), o + Vector3(x * 0.052, -0.058, -0.165), Color(d.cor_cabelo), 7, 5, 1.0, Basis(Vector3.BACK, x * -0.35))
			# Chapeu de palha
			_em(n).cilindro(Transform3D(Basis.IDENTITY, o + Vector3(0, 0.085, 0)), 0.33, 0.31, 0.025, Color("e6c56f"), 12)
			_em(n).cilindro(Transform3D(Basis.IDENTITY, o + Vector3(0, 0.105, 0)), 0.185, 0.14, 0.13, Color("efd283"), 10)
			_em(n).cilindro(Transform3D(Basis.IDENTITY, o + Vector3(0, 0.108, 0)), 0.19, 0.18, 0.04, cor, 10)
		"panela":
			_em(n).cilindro(Transform3D(Basis.IDENTITY, o + Vector3(0, 0.06, 0)), 0.2, 0.19, 0.19, Color("c4cad4"), 12)
			_em(n).cilindro(Transform3D(Basis.IDENTITY, o + Vector3(0, 0.055, 0)), 0.21, 0.21, 0.025, Color("e4e8ee"), 12)
			_parte(n, Vector3(0.05, 0.03, 0.26), o + Vector3(0.05, 0.13, 0.3), Color("2c2d36"), 1.0, 0.01)
			_parte(n, Vector3(0.06, 0.08, 0.02), o + Vector3(0.0, 0.1, -0.2), cor, 1.0, 0.006)
		"oculos":
			for x: float in [-1.0, 1.0]:
				_em(n).cilindro(Transform3D(Basis(Vector3.RIGHT, -PI / 2), o + Vector3(x * 0.064, 0.026, -0.158)), 0.058, 0.058, 0.014, Color("b03a5a"), 10)
				_em(n).cilindro(Transform3D(Basis(Vector3.RIGHT, -PI / 2), o + Vector3(x * 0.064, 0.026, -0.172)), 0.046, 0.046, 0.008, Color("e6f4fa"), 10)
				_bola(n, Vector3(0.018, 0.024, 0.01), o + Vector3(x * 0.06, 0.024, -0.182), Color("1d1a24"), 6, 5)
			_parte(n, Vector3(0.06, 0.014, 0.012), o + Vector3(0, 0.024, -0.172), Color("b03a5a"), 1.0, 0.003)
			for x: float in [-1.0, 1.0]:
				_bola(n, Vector3.ONE * 0.024, o + Vector3(x * 0.175, -0.06, 0), Color.WHITE, 6, 5)
		"natacao":
			for x: float in [-1.0, 1.0]:
				_bola(n, Vector3(0.062, 0.046, 0.035), o + Vector3(x * 0.066, 0.03, -0.155), cor, 8, 6)
				_bola(n, Vector3(0.045, 0.032, 0.03), o + Vector3(x * 0.066, 0.03, -0.168), Color("8fe3f2"), 7, 5)
			_em(n).cilindro(Transform3D(Basis.IDENTITY, o + Vector3(0, 0.012, 0.004)), 0.174, 0.174, 0.035, Color("23242c"), 12)
		"couro":
			var couro: Color = d.detalhe
			_bola(n, Vector3(0.2, 0.19, 0.2), o + Vector3(0, 0.06, 0.01), couro.lightened(0.12), 10, 6, 0.5)
			# Aba virada para cima na frente e atras
			for x: float in [-1.0, 1.0]:
				_bola(n, Vector3(0.26, 0.15, 0.03), o + Vector3(0, 0.13, x * 0.17), couro, 10, 6, 1.0, Basis(Vector3.RIGHT, x * 0.3))
			for i in 3:
				_bola(n, Vector3(0.026, 0.026, 0.012), o + Vector3((i - 1) * 0.1, 0.16, -0.21), Color("ffcf3f"), 6, 5)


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
	var treme: float = clampf(v / 30.0, 0.0, 1.0) * {&"escada": 0.03, &"paralelepipedo": 0.012, &"pedras": 0.018, &"madeira": 0.014, &"terra_batida": 0.01}.get(c.piso, 0.006) if c.no_chao() else 0.0
	_corpo.position.y = randf_range(-treme, treme) - _quique * 0.3
	_corpo.rotation.z = -c.inclinacao * 0.05 - c.pecas_perdidas * 0.03
	_eixo.rotation.y = -c.direcao * 0.38
	for i in _rodas.size():
		_rodas[i].rotation.x -= v * dt / _raios[i]
	_rodas[-1].visible = c.pecas_perdidas < 2
	_solta.visible = c.pecas_perdidas < 1
	if _rabo:
		_rabo.rotation.z = sin(Time.get_ticks_msec() * 0.014) * 0.7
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
	var chove := c.pista != null and c.pista.chuva
	var solta: bool = c.piso not in [&"asfalto", &"paralelepipedo", &"pedras", &"madeira", &"calcada"]
	_poeira.emitting = correndo and v > 5.0 and (solta or c.freando > 0.3 or chove)
	_poeira.color = {&"poca": Color(0.8, 0.9, 1.0, 0.6), &"lama": Color(0.4, 0.27, 0.17, 0.7), &"areia": Color(0.95, 0.85, 0.6, 0.6), &"terra_batida": Color(0.75, 0.52, 0.33, 0.45)}.get(c.piso, Color(0.8, 0.9, 1.0, 0.35) if chove else Color(0.85, 0.78, 0.66, 0.45))


func _animar_pilotando(dt: float) -> void:
	var c := carrinho
	var k := 1.0 - exp(-14.0 * dt)
	_piloto.position = _piloto.position.lerp(_assento + Vector3(c.inclinacao * 0.12, _quique, 0), k)
	var ar := 0.0 if c.no_chao() else 1.0
	_piloto.rotation = _piloto.rotation.lerp(Vector3.ZERO, k)
	# Abaixado, o piloto deita para tras e some do vento
	_tronco.rotation = _tronco.rotation.lerp(Vector3(lerpf(0.12, 1.12, c.abaixado) - c.freando * 0.1, 0, -c.inclinacao * 0.62), k)
	var bx := lerpf(-0.55, 0.25, c.abaixado) + ar * 1.6
	_braco_e.rotation = _braco_e.rotation.lerp(Vector3(bx, 0.0, 0), k)
	_braco_d.rotation = _braco_d.rotation.lerp(Vector3(bx, 0.0, 0), k)
	_perna_d.rotation = _perna_d.rotation.lerp(Vector3(-0.32 * c.freando + ar * 0.5, -0.75 * c.freando, 0), k)
	_perna_e.rotation = _perna_e.rotation.lerp(Vector3(ar * 0.35, 0, 0), k)
	if pose > 0.0:
		var t := Time.get_ticks_msec() * 0.001
		_braco_d.rotation = Vector3(2.5, 0, sin(t * 7.0) * 0.35)
		_tronco.rotation.z = sin(t * 2.2) * 0.05


## Voa, rola, senta tonto e corre de volta. Dura o mesmo que Carrinho.TEMPO_TOMBO.
func _animar_tombo(t: float) -> void:
	const VOO := 0.75
	const ROLA := 1.35
	const VOLTA := 1.75
	var z := 0.0
	var y := _assento.y
	var gira := Vector3.ZERO
	if t < VOO:
		var x := t / VOO
		z = -4.5 * x
		y = _assento.y + 2.0 * sin(x * PI)
		gira = Vector3(-TAU * x, 0, 1.2 * sin(x * PI))
	elif t < ROLA:
		var x := (t - VOO) / (ROLA - VOO)
		z = -4.5 - 1.8 * (1.0 - (1.0 - x) * (1.0 - x))
		y = _assento.y + 0.25 * absf(sin(x * TAU))
		gira = Vector3(-TAU * x, 0, 0)
	elif t < VOLTA:
		z = -6.3
		y = 0.1
		gira = Vector3(0, sin(t * 16.0) * 0.35, sin(t * 11.0) * 0.12)
	else:
		var x := clampf((t - VOLTA) / (Carrinho.TEMPO_TOMBO - VOLTA), 0.0, 1.0)
		z = lerpf(-6.3, _assento.z, x)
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

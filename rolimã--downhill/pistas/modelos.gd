class_name Modelos
extends RefCounted
## Tudo o que enfeita as pistas, montado com formas simples. Cada funcao desenha dentro de t:
## chao em y = 0, frente para -Z. Os modelos repetidos ficam guardados e sao so carimbados.

const PNEU := Color("26272f")
const VIDRO := Color("a9dcea")
const MADEIRA := Color("9a6636")
const TELHA := Color("b9552f")
const BRANCO := Color("fbf6ea")

static var _prontos := {}


## Desenha uma vez e carimba nas seguintes. faz recebe (Malha, Transform3D).
static func carimbo(m: Malha, chave: String, t: Transform3D, faz: Callable) -> void:
	if not _prontos.has(chave):
		var nova := Malha.new()
		faz.call(nova, Transform3D.IDENTITY)
		_prontos[chave] = nova
	m.carimbar(_prontos[chave], t)


static func _em(x: float, y: float, z: float, giro := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, giro), Vector3(x, y, z))


# --- Plantas e pedras ---

static func planta(m: Malha, tipo: String, t: Transform3D, e := 1.0) -> void:
	carimbo(m, tipo, t.scaled_local(Vector3.ONE * e), Callable(Modelos, "_" + tipo))


static func _arvore(m: Malha, t: Transform3D) -> void:
	m.cano(t, Vector3(0, -3, 0), Vector3(0.1, 2.2, 0), 0.32, 0.2, Color("7a5230"))
	m.cano(t, Vector3(0.1, 1.6, 0), Vector3(1.0, 2.9, 0.2), 0.12, 0.07, Color("7a5230"), 5)
	m.bola(t * _em(0, 3.5, 0), Vector3(1.7, 1.3, 1.6), Color("4f9a4a"), 8, 5)
	m.bola(t * _em(1.2, 3.2, 0.5, 0.4), Vector3(1.0, 0.8, 1.0), Color("5aa850"), 7, 4)
	m.bola(t * _em(-0.5, 4.4, -0.4, 0.9), Vector3(1.1, 0.8, 1.1), Color("70bd5b"), 7, 4)


static func _ipe(m: Malha, t: Transform3D) -> void:
	m.cano(t, Vector3(0, -3, 0), Vector3(0, 2.4, 0), 0.26, 0.16, Color("5f4433"))
	for i in 3:
		var a := TAU * i / 3.0
		m.cano(t, Vector3(0, 2.0, 0), Vector3(cos(a) * 1.1, 3.3, sin(a) * 1.1), 0.11, 0.06, Color("5f4433"), 5)
		m.bola(t * _em(cos(a) * 1.1, 3.6, sin(a) * 1.1, a), Vector3(1.05, 0.75, 1.05), Color("f7c52b") if i else Color("ffd84d"), 7, 4)
	m.bola(t * _em(0, 4.3, 0), Vector3(1.1, 0.8, 1.1), Color("ffe070"), 7, 4)
	m.cilindro(t * _em(0, 0.02, 0), 1.7, 1.5, 0.03, Color("e8b72c"), 9)


static func _pinheiro(m: Malha, t: Transform3D) -> void:
	m.cano(t, Vector3(0, -4, 0), Vector3(0, 2.0, 0), 0.26, 0.18, Color("6b4a35"))
	for i in 4:
		m.cilindro(t * _em(0, 1.3 + i * 1.15, 0, i * 0.5), 1.75 - i * 0.38, 0.12 if i == 3 else 0.55, 1.6, [Color("2f6f55"), Color("35795c"), Color("3d8765"), Color("4a9872")][i], 7)


## Araucaria: tronco comprido e copa em taca, a cara da serra.
static func _araucaria(m: Malha, t: Transform3D) -> void:
	m.cano(t, Vector3(0, -4, 0), Vector3(0, 6.4, 0), 0.28, 0.16, Color("7b5a45"))
	for i in 7:
		var a := TAU * i / 7.0
		var y := 5.7 + (i % 2) * 0.6
		m.cano(t, Vector3(0, y - 0.7, 0), Vector3(cos(a) * 2.0, y + 0.3, sin(a) * 2.0), 0.08, 0.05, Color("7b5a45"), 4)
		m.bola(t * _em(cos(a) * 2.1, y + 0.45, sin(a) * 2.1), Vector3(0.75, 0.34, 0.75), Color("2f7a55") if i % 2 else Color("3a8a60"), 6, 3)
	m.bola(t * _em(0, 6.9, 0), Vector3(0.9, 0.4, 0.9), Color("4a9b6c"), 6, 3)


static func _coqueiro(m: Malha, t: Transform3D) -> void:
	var antes := Vector3(0, -2, 0)
	for i in 6:
		var p := Vector3(0.05 * i * i, i * 1.05 + 0.6, 0)
		m.cano(t, antes, p, 0.2 - i * 0.015, 0.19 - i * 0.018, Color("a5805a") if i % 2 else Color("8f6d4c"), 6)
		antes = p
	for i in 8:
		var a := TAU * i / 8.0 + 0.2
		var d := Vector3(cos(a), 0, sin(a))
		var l := Vector3(-d.z, 0, d.x)
		var p0 := antes
		var cor := Color("4fae4f") if i % 2 else Color("3f9648")
		for k in 3:
			var u := (k + 1) / 3.0
			var p1 := antes + d * 2.5 * u + Vector3.UP * (0.55 * sin(u * PI * 0.8) - 1.0 * u * u)
			var w0 := 0.34 * (1.0 - k / 3.4) if k else 0.1
			var w1 := 0.34 * (1.0 - (k + 1) / 3.4)
			var q := [t * (p0 + l * w0), t * (p1 + l * w1), t * (p1 - l * w1), t * (p0 - l * w0)]
			m.quad(q[0], q[1], q[2], q[3], cor)
			m.quad(q[3], q[2], q[1], q[0], cor.darkened(0.2))
			p0 = p1
	for i in 3:
		m.bola(t * _em(antes.x + cos(i * 2.1) * 0.22, antes.y - 0.2, sin(i * 2.1) * 0.22), Vector3.ONE * 0.17, Color("6f9a3a"), 5, 4)


static func _bananeira(m: Malha, t: Transform3D) -> void:
	m.cano(t, Vector3(0, -1, 0), Vector3(0, 1.8, 0), 0.2, 0.13, Color("9bb45a"))
	for i in 6:
		var a := TAU * i / 6.0
		var d := Vector3(cos(a), 0, sin(a))
		var l := Vector3(-d.z, 0, d.x) * 0.36
		var a0 := t * (Vector3(0, 1.7, 0))
		var b0 := Vector3(0, 2.5, 0) + d * 1.0
		var c0 := t * (Vector3(0, 1.75, 0) + d * 2.0)
		var cor := Color("63b84e") if i % 2 else Color("7ac75c")
		m.quad(a0, t * (b0 + l), c0, t * (b0 - l), cor)
		m.quad(t * (b0 - l), c0, t * (b0 + l), a0, cor.darkened(0.2))
	m.bola(t * _em(0.35, 1.35, 0), Vector3(0.2, 0.32, 0.2), Color("f0cf3a"), 6, 4)


static func _arbusto(m: Malha, t: Transform3D) -> void:
	m.bola(t * _em(0, 0.35, 0), Vector3(0.8, 0.6, 0.7), Color("5a9e48"), 7, 4)
	m.bola(t * _em(0.55, 0.25, 0.3), Vector3(0.5, 0.42, 0.5), Color("6fb556"), 6, 4)
	for i in 4:
		m.bola(t * _em(cos(i * 1.7) * 0.5, 0.8 - (i % 2) * 0.15, sin(i * 1.7) * 0.4), Vector3.ONE * 0.09, Color("f2608a") if i % 2 else Color("ffd84d"), 4, 3)


static func _pedra(m: Malha, t: Transform3D) -> void:
	m.bola(t * _em(0, 0.2, 0, 0.5), Vector3(0.9, 0.7, 0.75), Color("8d8f98"), 6, 4)
	m.bola(t * _em(0.6, 0.05, 0.4, 1.1), Vector3(0.45, 0.4, 0.5), Color("a0a2aa"), 5, 4)


static func _milho(m: Malha, t: Transform3D) -> void:
	for i in 5:
		var x := (i - 2) * 0.8
		var z := 0.2 * sin(i * 2.3)
		m.cano(t, Vector3(x, -1.5, z), Vector3(x, 1.7, z), 0.05, 0.03, Color("8fae45"), 4)
		for k in 3:
			var a := k * 2.2 + i
			var d := Vector3(cos(a), 0, sin(a)) * 0.55
			var l := Vector3(-d.z, 0, d.x) * 0.2
			var p := Vector3(x, 0.5 + k * 0.4, z)
			m.tri(t * (p + l), t * (p + d + Vector3.UP * 0.35), t * (p - l), Color("86bd48"))
			m.tri(t * (p - l), t * (p + d + Vector3.UP * 0.35), t * (p + l), Color("6fa53c"))
		m.bola(t * _em(x + 0.08, 1.15, z), Vector3(0.08, 0.2, 0.08), Color("f5cb3c"), 5, 4)


# --- Casas ---

static func _janela(m: Malha, t: Transform3D, x: float, y: float, z: float, lado: float, larg := 1.1, alto := 1.0, moldura := BRANCO, acesa: Malha = null) -> void:
	m.caixa(t * _em(x, y - 0.1, z), Vector3(0.14, alto + 0.2, larg + 0.24), moldura)
	(acesa if acesa else m).caixa(t * _em(x + lado * 0.05, y, z), Vector3(0.14, alto, larg), Color("ffd98a") if acesa else VIDRO)
	m.caixa(t * _em(x + lado * 0.08, y, z), Vector3(0.14, alto, 0.07), moldura)
	m.caixa(t * _em(x + lado * 0.12, y - 0.16, z), Vector3(0.3, 0.08, larg + 0.3), moldura.darkened(0.12))


## Casa de bairro. lado: para onde a rua fica, -1 ou 1 em X. luz recebe as janelas acesas da noite.
static func casa(m: Malha, t: Transform3D, tam: Vector3, cor: Color, lado: float, s: RandomNumberGenerator, luz: Malha = null) -> void:
	m.caixa(t * _em(0, -5, 0), tam + Vector3(0, 5, 0), cor)
	var fx := lado * tam.x * 0.5
	var andares := maxi(int(tam.y / 2.9), 1)
	m.caixa(t * _em(fx, 0, 0), Vector3(0.12, 0.75, tam.z + 0.04), cor.darkened(0.28))
	for a in range(1, andares):
		m.caixa(t * _em(fx, a * 2.9 - 0.1, 0), Vector3(0.2, 0.14, tam.z + 0.1), BRANCO)
	# Porta com batente, degrau e toldo
	var pz := tam.z * 0.24
	var porta: Color = [Color("7a4a2c"), Color("2f7f86"), Color("b0463c"), Color("e9e2d2")][s.randi() % 4]
	m.caixa(t * _em(fx, 0, pz), Vector3(0.14, 2.35, 1.3), BRANCO)
	m.caixa(t * _em(fx + lado * 0.05, 0, pz), Vector3(0.14, 2.2, 1.05), porta)
	m.caixa(t * _em(fx + lado * 0.3, -0.4, pz), Vector3(0.7, 0.55, 1.5), Color("c9c0b0"))
	if s.randf() < 0.45:
		var toldo: Color = [Color("e2483d"), Color("2f9e6e"), Color("3f74c9"), Color("f2b32e")][s.randi() % 4]
		for i in 6:
			var z := pz - 1.0 + i * 0.4
			var q := [t * Vector3(fx, 2.95, z), t * Vector3(fx, 2.95, z + 0.4), t * Vector3(fx + lado * 1.1, 2.5, z + 0.4), t * Vector3(fx + lado * 1.1, 2.5, z)]
			var c := toldo if i % 2 else BRANCO
			m.quad(q[0], q[1], q[2], q[3], c)
			m.quad(q[3], q[2], q[1], q[0], c.darkened(0.1))
	for a in andares:
		for k in 2:
			var z := -tam.z * 0.3 if k == 0 else pz
			if a == 0 and k == 1:
				continue
			_janela(m, t, fx, a * 2.9 + 1.25, z, lado, 1.25, 1.05, BRANCO, luz if luz and s.randf() < 0.6 else null)
	if andares > 1 and s.randf() < 0.55:
		# Sacada com grade
		m.caixa(t * _em(fx + lado * 0.45, 2.75, 0), Vector3(0.95, 0.14, tam.z * 0.85), Color("d8d0c0"))
		m.caixa(t * _em(fx + lado * 0.9, 3.65, 0), Vector3(0.07, 0.07, tam.z * 0.85), Color("4a4d58"))
		for i in 9:
			m.caixa(t * _em(fx + lado * 0.9, 2.85, (i / 8.0 - 0.5) * tam.z * 0.83), Vector3(0.05, 0.85, 0.05), Color("4a4d58"))
	var topo := t * _em(0, tam.y, 0)
	var x := s.randf()
	if x < 0.3:
		# Laje com mureta, caixa-d'agua e antena
		m.caixa(topo, Vector3(tam.x + 0.3, 0.2, tam.z + 0.3), Color("b9b2a6"))
		m.caixa(topo * _em(fx * 0.97, 0.2, 0), Vector3(0.14, 0.7, tam.z), cor.darkened(0.12))
		m.cilindro(topo * _em(-fx * 0.4, 0.2, 1.0), 0.55, 0.72, 0.95, Color("2f7fd0"), 9)
		m.cilindro(topo * _em(-fx * 0.4, 1.15, 1.0), 0.76, 0.3, 0.2, Color("4a96e0"), 9)
		m.cano(topo, Vector3(0, 0, -1.5), Vector3(0, 2.0, -1.5), 0.03, 0.03, Color("8d8f98"), 4)
		for i in 4:
			m.caixa(topo * _em(0, 1.3 + i * 0.2, -1.5), Vector3(0.03, 0.03, 1.1 - i * 0.2), Color("b5b8c0"))
	elif x < 0.75:
		m.telhado(topo, Vector3(tam.x + 0.9, 1.5, tam.z + 0.8), TELHA if s.randf() < 0.7 else Color("9c4630"), cor)
	else:
		# Telhado de uma agua so, caindo para a rua
		var a := Vector3(tam.x * 0.5 + 0.4, 0, tam.z * 0.5 + 0.3)
		var c := topo * Vector3(0, 0.4, 0)
		var p := [topo * Vector3(lado * a.x, 0, -a.z), topo * Vector3(lado * a.x, 0, a.z), topo * Vector3(-lado * a.x, 1.3, a.z), topo * Vector3(-lado * a.x, 1.3, -a.z)]
		var q := [topo * Vector3(-lado * a.x, 0, a.z), topo * Vector3(-lado * a.x, 0, -a.z)]
		m._quad_fora(c, p[0], p[1], p[2], p[3], TELHA)
		m._tri_fora(c, p[1], p[2], q[0], cor)
		m._tri_fora(c, p[0], p[3], q[1], cor)
		m._quad_fora(c, p[2], p[3], q[1], q[0], cor)
	if s.randf() < 0.4:
		m.caixa(t * _em(fx + lado * 0.2, tam.y - 1.0, -tam.z * 0.05), Vector3(0.4, 0.5, 0.75), Color("e4e6ea"))


## Boteco: porta larga, letreiro, mesas na calcada.
static func boteco(m: Malha, t: Transform3D, tam: Vector3, cor: Color, lado: float, s: RandomNumberGenerator) -> void:
	m.caixa(t * _em(0, -5, 0), Vector3(tam.x, 8.6, tam.z), cor)
	var fx := lado * tam.x * 0.5
	m.caixa(t * _em(fx, 0, 0), Vector3(0.1, 2.5, tam.z * 0.72), Color("3a2c2c"))
	m.caixa(t * _em(fx + lado * 0.1, 0, 0), Vector3(0.3, 1.0, tam.z * 0.5), Color("d9a05b"))
	m.caixa(t * _em(fx + lado * 0.12, 2.7, 0), Vector3(0.2, 0.75, tam.z * 0.85), Color("e23d3d"))
	for i in 5:
		m.caixa(t * _em(fx + lado * 0.2, 2.88, (i - 2) * tam.z * 0.14), Vector3(0.12, 0.38, 0.5 if i % 2 else 0.8), Color("ffd84d"))
	for z: float in [-tam.z * 0.33, tam.z * 0.33]:
		mesa(m, t * _em(fx + lado * 1.0, 0.05, z), Color("ffd23f") if s.randf() < 0.5 else Color("e23d3d"))
	m.caixa(t * _em(0, 3.6, 0), Vector3(tam.x + 0.3, 0.25, tam.z + 0.3), Color("c9c0b0"))


static func mesa(m: Malha, t: Transform3D, cor: Color) -> void:
	carimbo(m, "mesa" + cor.to_html(), t, func(n: Malha, u: Transform3D) -> void:
		n.cilindro(u * _em(0, 0.62, 0), 0.42, 0.42, 0.05, cor, 9)
		n.cano(u, Vector3.ZERO, Vector3(0, 0.62, 0), 0.05, 0.05, cor.darkened(0.2), 5)
		for l: float in [-0.65, 0.65]:
			n.caixa(u * _em(0, 0.36, l), Vector3(0.36, 0.05, 0.34), cor)
			n.caixa(u * _em(0, 0.4, l * 1.24), Vector3(0.36, 0.4, 0.05), cor)
			for x: float in [-0.15, 0.15]:
				n.caixa(u * _em(x, 0, l), Vector3(0.04, 0.38, 0.28), cor.darkened(0.2))
		n.cilindro(u * _em(0.1, 0.67, 0.05), 0.045, 0.03, 0.24, Color("7a4a1c"), 5))


## Casarao colonial: janelas altas com moldura colorida, cunhais e cimalha.
static func casarao(m: Malha, t: Transform3D, tam: Vector3, cor: Color, lado: float, s: RandomNumberGenerator) -> void:
	m.caixa(t * _em(0, -5, 0), tam + Vector3(0, 5, 0), cor)
	var fx := lado * tam.x * 0.5
	var tinta: Color = [Color("2f5fae"), Color("2f8a5c"), Color("b03a3a"), Color("c98a1c"), Color("6b4a8f")][s.randi() % 5]
	m.caixa(t * _em(fx, 0, 0), Vector3(0.14, 0.9, tam.z + 0.04), tinta.lightened(0.1))
	for z: float in [-tam.z * 0.5 + 0.15, tam.z * 0.5 - 0.15]:
		m.caixa(t * _em(fx, 0, z), Vector3(0.24, tam.y, 0.34), tinta)
	var andares := maxi(int(tam.y / 3.2), 1)
	var n := maxi(int(tam.z / 2.2), 2)
	for a in andares:
		for i in n:
			var z := (i + 0.5) / n * tam.z - tam.z * 0.5
			var porta := a == 0 and i % 2 == 0
			var y := 0.0 if porta else a * 3.2 + 0.95
			var alto := 2.3 if porta else 1.6
			m.caixa(t * _em(fx, y, z), Vector3(0.18, alto + 0.12, 1.24), tinta)
			m.caixa(t * _em(fx + lado * 0.05, y, z), Vector3(0.18, alto, 0.94), tinta.darkened(0.35) if porta else VIDRO)
			m.caixa(t * _em(fx + lado * 0.07, y + alto, z), Vector3(0.22, 0.24, 1.24), tinta, 0.6)
			if not porta:
				m.caixa(t * _em(fx + lado * 0.08, y, z), Vector3(0.18, alto, 0.07), BRANCO)
				m.caixa(t * _em(fx + lado * 0.08, y + alto * 0.5, z), Vector3(0.18, 0.07, 0.94), BRANCO)
				if a > 0:
					m.caixa(t * _em(fx + lado * 0.3, y - 0.14, z), Vector3(0.6, 0.12, 1.4), Color("d8cfbd"))
					m.caixa(t * _em(fx + lado * 0.58, y + 0.65, z), Vector3(0.05, 0.06, 1.4), Color("2f3240"))
					for k in 6:
						m.caixa(t * _em(fx + lado * 0.58, y, z - 0.65 + k * 0.26), Vector3(0.04, 0.68, 0.04), Color("2f3240"))
	m.caixa(t * _em(0, tam.y, 0), Vector3(tam.x + 0.5, 0.28, tam.z + 0.3), BRANCO)
	m.telhado(t * _em(0, tam.y + 0.28, 0), Vector3(tam.x + 0.9, 1.4, tam.z + 0.5), Color("a8583a"), cor)
	if s.randf() < 0.5:
		# Lampiao de parede
		m.caixa(t * _em(fx + lado * 0.35, 2.75, tam.z * 0.5 - 0.5), Vector3(0.7, 0.05, 0.05), Color("2f3240"))
		m.caixa(t * _em(fx + lado * 0.68, 2.4, tam.z * 0.5 - 0.5), Vector3(0.24, 0.36, 0.24), Color("ffe49a"), 0.75)


static func igreja(m: Malha, t: Transform3D, lado: float) -> void:
	var b := t * Transform3D(Basis(Vector3.UP, -lado * PI / 2), Vector3.ZERO)
	var azul := Color("3f74b8")
	m.caixa(b * _em(0, -5, 3), Vector3(7, 12, 11), BRANCO)
	m.telhado(b * _em(0, 7, 3), Vector3(7.8, 2.4, 11.6), TELHA, BRANCO)
	m.caixa(b * _em(0, 7, -2.7), Vector3(4.2, 3.0, 0.5), BRANCO, 0.35)
	m.caixa(b * _em(0, 0, -2.55), Vector3(2.2, 3.8, 0.3), azul)
	m.caixa(b * _em(0, 0, -2.62), Vector3(1.7, 3.4, 0.3), Color("6b4128"))
	m.cilindro(b * Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 5.6, -2.7)), 0.8, 0.8, 0.25, azul, 10)
	for x: float in [-4.0, 4.0]:
		m.caixa(b * _em(x, -5, -1.4), Vector3(2.4, 14.5, 2.6), BRANCO)
		m.caixa(b * _em(x, 9.5, -1.4), Vector3(2.8, 0.3, 3.0), azul)
		m.caixa(b * _em(x, 6.6, -2.7), Vector3(1.0, 1.9, 0.15), azul)
		m.caixa(b * _em(x, 6.7, -2.76), Vector3(0.7, 1.6, 0.15), Color("4a4350"))
		m.bola(b * _em(x, 7.6, -2.6), Vector3(0.28, 0.32, 0.28), Color("d9a52c"), 6, 4)
		m.cilindro(b * _em(x, 9.8, -1.4), 1.35, 0.0, 2.6, azul.lightened(0.1), 8)
	m.caixa(b * _em(0, 9.8, -2.7), Vector3(0.14, 1.4, 0.14), Color("d9a52c"))
	m.caixa(b * _em(0, 10.6, -2.7), Vector3(0.7, 0.14, 0.14), Color("d9a52c"))


static func chale(m: Malha, t: Transform3D, tam: Vector3, cor: Color, lado: float) -> void:
	var fx := lado * tam.x * 0.5
	m.caixa(t * _em(0, -5, 0), Vector3(tam.x + 0.2, 5.8, tam.z + 0.2), Color("8f8a88"))
	m.caixa(t * _em(0, 0.8, 0), Vector3(tam.x, 2.4, tam.z), cor)
	for i in 4:
		m.caixa(t * _em(fx, 1.1 + i * 0.6, 0), Vector3(0.1, 0.08, tam.z), cor.darkened(0.25))
	var b := t * Transform3D(Basis(Vector3.UP, PI / 2), Vector3(0, 3.0, 0))
	m.telhado(b, Vector3(tam.z + 1.4, 4.0, tam.x + 1.4), Color("6b3f34"), cor.lightened(0.12))
	_janela(m, t, fx, 1.6, -tam.z * 0.25, lado, 1.3, 1.1, Color("6b3f34"))
	_janela(m, t, fx, 4.0, 0, lado, 1.0, 1.0, Color("6b3f34"))
	m.caixa(t * _em(fx + lado * 0.06, 0.8, tam.z * 0.25), Vector3(0.14, 2.0, 1.0), Color("5a3a2a"))
	m.caixa(t * _em(-fx * 0.5, 4.0, tam.z * 0.3), Vector3(0.7, 3.6, 0.7), Color("9a7f74"))


static func predio(m: Malha, t: Transform3D, tam: Vector3, cor: Color, lado: float) -> void:
	m.caixa(t * _em(0, -5, 0), tam + Vector3(0, 5, 0), cor)
	var fx := lado * tam.x * 0.5
	var y := 1.2
	while y < tam.y - 1.5:
		m.caixa(t * _em(fx + lado * 0.05, y, 0), Vector3(0.12, 1.3, tam.z * 0.86), Color("6fb6d0"))
		m.caixa(t * _em(fx + lado * 0.5, y - 0.3, 0), Vector3(1.0, 0.16, tam.z * 0.9), BRANCO)
		m.caixa(t * _em(fx + lado * 0.97, y - 0.14, 0), Vector3(0.08, 0.75, tam.z * 0.9), cor.lightened(0.35))
		y += 2.8
	m.caixa(t * _em(0, tam.y, 0), Vector3(tam.x * 0.4, 1.8, tam.z * 0.4), cor.darkened(0.15))


static func celeiro(m: Malha, t: Transform3D, lado: float) -> void:
	var b := t * Transform3D(Basis(Vector3.UP, -lado * PI / 2), Vector3.ZERO)
	var v := Color("b5382f")
	m.caixa(b * _em(0, -5, 0), Vector3(8, 9.2, 10), v)
	m.telhado(b * _em(0, 4.2, 0), Vector3(9, 3.4, 11), Color("5d6470"), v)
	m.caixa(b * _em(0, 0, -5.0), Vector3(3.4, 3.4, 0.2), BRANCO)
	m.caixa(b * _em(0, 0, -5.06), Vector3(3.0, 3.2, 0.2), v.darkened(0.2))
	for x: float in [-1.0, 1.0]:
		m.cano(b, Vector3(-x * 1.4, 0.1, -5.2), Vector3(x * 1.4, 3.1, -5.2), 0.09, 0.09, BRANCO, 4)
	m.caixa(b * _em(0, 4.8, -5.1), Vector3(1.2, 1.2, 0.3), BRANCO)
	m.caixa(b * _em(0, 4.95, -5.16), Vector3(0.9, 0.9, 0.3), Color("4a2a24"))
	m.cilindro(b * _em(6.2, -5, 2), 1.5, 1.5, 12.0, Color("c9ced6"), 10)
	m.bola(b * _em(6.2, 7, 2), Vector3(1.5, 1.2, 1.5), Color("e06a3a"), 10, 6, 0.5)


## Barraca de feira ou de festa, com toldo listrado.
static func barraca(m: Malha, t: Transform3D, cor: Color, lado: float, luz: Malha = null) -> void:
	var b := t * Transform3D(Basis(Vector3.UP, -lado * PI / 2), Vector3.ZERO)
	for x: float in [-1.5, 1.5]:
		for z: float in [-0.9, 0.9]:
			m.caixa(b * _em(x, -2, z), Vector3(0.1, 4.3, 0.1), MADEIRA)
	m.caixa(b * _em(0, 0, -0.7), Vector3(3.0, 0.95, 0.6), MADEIRA.lightened(0.15))
	m.caixa(b * _em(0, 0.2, -1.02), Vector3(2.8, 0.55, 0.05), cor)
	var c := b * Vector3(0, 2.4, 0)
	for i in 8:
		var x0 := -1.8 + i * 0.45
		var k := cor if i % 2 == 0 else BRANCO
		m._quad_fora(c, b * Vector3(x0, 2.9, 0.1), b * Vector3(x0 + 0.45, 2.9, 0.1), b * Vector3(x0 + 0.45, 2.3, -1.4), b * Vector3(x0, 2.3, -1.4), k)
		m._quad_fora(c, b * Vector3(x0, 2.9, 0.1), b * Vector3(x0 + 0.45, 2.9, 0.1), b * Vector3(x0 + 0.45, 2.3, 1.2), b * Vector3(x0, 2.3, 1.2), k)
		m.caixa(b * _em(x0 + 0.22, 2.02, -1.4), Vector3(0.42, 0.3, 0.04), k)
	var frutas := [Color("f2b32e"), Color("d8432f"), Color("6fb23c"), Color("f07a22")]
	for i in 8:
		m.bola(b * _em(-1.25 + i * 0.36, 1.05, -0.7 + (i % 2) * 0.2), Vector3.ONE * 0.15, frutas[i / 2], 5, 4)
	if luz:
		for i in 5:
			luz.bola(b * _em(-1.4 + i * 0.7, 2.0, -1.5), Vector3.ONE * 0.09, Color("fff0b0"), 5, 4)


static func quiosque(m: Malha, t: Transform3D, lado: float) -> void:
	var b := t * Transform3D(Basis(Vector3.UP, -lado * PI / 2), Vector3.ZERO)
	m.cilindro(b * _em(0, -2, 0), 1.7, 1.7, 3.0, Color("e8c98f"), 10)
	m.cilindro(b * _em(0, 1.0, 0), 1.9, 1.9, 0.12, MADEIRA, 10)
	for i in 5:
		var a := TAU * i / 5.0
		m.cano(b, Vector3(cos(a) * 1.55, 1.0, sin(a) * 1.55), Vector3(cos(a) * 1.55, 2.6, sin(a) * 1.55), 0.07, 0.07, MADEIRA, 5)
	m.cilindro(b * _em(0, 2.4, 0), 2.7, 1.5, 0.75, Color("caa35a"), 10)
	m.cilindro(b * _em(0, 3.1, 0), 1.7, 0.0, 1.0, Color("d9b56b"), 10)
	for i in 3:
		m.bola(b * _em(-0.6 + i * 0.5, 1.28, -1.5), Vector3.ONE * 0.17, Color("6f9a3a"), 6, 4)


# --- Rua ---

static func poste(m: Malha, t: Transform3D, lado: float, luz: Malha = null) -> void:
	carimbo(m, "poste%d" % lado, t, func(n: Malha, u: Transform3D) -> void:
		n.cilindro(u * _em(0, -0.5, 0), 0.15, 0.1, 6.7, Color("9a9ca6"), 6)
		n.caixa(u * _em(0, 5.75, 0), Vector3(1.5, 0.12, 0.12), Color("7a5230"))
		for x: float in [-0.6, 0.0, 0.6]:
			n.cilindro(u * _em(x, 5.87, 0), 0.05, 0.03, 0.14, Color("e8ecf2"), 5)
		n.cano(u, Vector3(0, 5.0, 0), Vector3(-lado * 1.2, 5.45, 0), 0.05, 0.04, Color("6d6f78"), 5)
		n.caixa(u * _em(-lado * 1.35, 5.38, 0), Vector3(0.6, 0.14, 0.26), Color("6d6f78"))
		n.cilindro(u * _em(0.25, 4.4, 0.2), 0.2, 0.2, 0.6, Color("70737d"), 7))
	(luz if luz else m).caixa(t * _em(-lado * 1.35, 5.3, 0), Vector3(0.5, 0.09, 0.2), Color("fff0b8"))


## Lampiao antigo, de ferro.
static func lampiao(m: Malha, t: Transform3D, luz: Malha = null) -> void:
	var f := Color("2f3a40")
	m.cilindro(t * _em(0, -0.5, 0), 0.2, 0.1, 0.9, f, 7)
	m.cilindro(t * _em(0, 0.4, 0), 0.06, 0.05, 2.7, f, 6)
	(luz if luz else m).cilindro(t * _em(0, 3.1, 0), 0.13, 0.21, 0.42, Color("ffe49a"), 6)
	m.cilindro(t * _em(0, 3.52, 0), 0.27, 0.03, 0.24, f, 6)


static func orelhao(m: Malha, t: Transform3D) -> void:
	m.cano(t, Vector3(0, -0.4, 0.2), Vector3(0, 2.0, 0.2), 0.05, 0.05, Color("70737d"), 6)
	m.bola(t * Transform3D(Basis(Vector3.RIGHT, 1.25), Vector3(0, 1.7, 0.15)), Vector3(0.55, 0.62, 0.62), Color("2f74d0"), 9, 6, 0.62)
	m.caixa(t * _em(0, 1.25, 0.1), Vector3(0.24, 0.4, 0.14), Color("e4e6ea"))


static func banco(m: Malha, t: Transform3D) -> void:
	for x: float in [-0.6, 0.6]:
		m.caixa(t * _em(x, -0.2, 0), Vector3(0.1, 0.65, 0.42), Color("3a3d48"))
	for i in 3:
		m.caixa(t * _em(0, 0.45, -0.16 + i * 0.16), Vector3(1.6, 0.06, 0.13), MADEIRA)
		m.caixa(t * _em(0, 0.6 + i * 0.16, 0.24), Vector3(1.6, 0.12, 0.05), MADEIRA)


static func _roda(m: Malha, t: Transform3D, r: float, l := 0.22) -> void:
	var d := t * Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(l * 0.5, 0, 0))
	m.cilindro(d, r, r, l, PNEU, 10)
	m.cilindro(d * Transform3D(Basis.IDENTITY, Vector3(0, -0.02, 0)), r * 0.55, r * 0.55, l + 0.04, Color("cfd3da"), 8)


## tipo: sedan, fusca, perua, caminhonete ou caminhao. Todos cabem no mesmo lugar da rua.
static func carro(m: Malha, tipo: String, t: Transform3D, cor: Color) -> void:
	carimbo(m, tipo + cor.to_html(), t, func(n: Malha, u: Transform3D) -> void: _carro(n, tipo, u, cor))


static func _carro(m: Malha, tipo: String, t: Transform3D, cor: Color) -> void:
	var cromo := Color("dfe3ea")
	var frente := -2.0
	var tras := 2.0
	match tipo:
		"fusca":
			m.bola(t * _em(0, 0.55, 0), Vector3(0.78, 0.42, 1.95), cor, 10, 6)
			m.bola(t * _em(0, 0.85, 0.15), Vector3(0.68, 0.72, 1.12), VIDRO, 10, 6, 0.6)
			m.bola(t * _em(0, 0.98, 0.15), Vector3(0.62, 0.62, 0.95), cor, 10, 6, 0.32)
			for x: float in [-0.62, 0.62]:
				for z: float in [-1.2, 1.2]:
					m.bola(t * _em(x, 0.42, z), Vector3(0.26, 0.42, 0.52), cor.darkened(0.12), 8, 5, 0.6)
			for x: float in [-0.5, 0.5]:
				m.bola(t * _em(x, 0.62, -1.62), Vector3(0.15, 0.17, 0.12), Color("fff6cf"), 6, 4)
			m.caixa(t * _em(0, 0.3, -1.95), Vector3(1.5, 0.12, 0.1), cromo)
			m.caixa(t * _em(0, 0.3, 1.95), Vector3(1.5, 0.12, 0.1), cromo)
			tras = 1.85
		"perua":
			m.bloco(t * _em(0, 0.28, 0), Vector3(1.68, 0.7, 4.0), cor, 0.14)
			m.bloco(t * _em(0, 0.95, 0), Vector3(1.64, 0.95, 3.9), BRANCO, 0.2, 0.92)
			m.caixa(t * _em(0, 1.12, 0.1), Vector3(1.66, 0.42, 3.1), VIDRO, 0.97)
			m.caixa(t * _em(0, 1.1, -1.88), Vector3(1.3, 0.48, 0.12), VIDRO)
			m.cilindro(t * Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 0.72, -2.06)), 0.2, 0.2, 0.08, cromo, 8)
			m.caixa(t * _em(0, 0.3, -2.02), Vector3(1.6, 0.14, 0.12), BRANCO)
		"caminhonete":
			m.bloco(t * _em(0, 0.35, 0), Vector3(1.66, 0.5, 4.1), cor, 0.1)
			m.bloco(t * _em(0, 0.85, -0.55), Vector3(1.56, 0.72, 1.35), VIDRO, 0.1, 0.8)
			m.bloco(t * _em(0, 1.5, -0.55), Vector3(1.3, 0.1, 1.1), cor, 0.04)
			for x: float in [-0.78, 0.78]:
				m.caixa(t * _em(x, 0.8, 1.05), Vector3(0.1, 0.38, 1.9), cor.darkened(0.08))
			m.caixa(t * _em(0, 0.8, 2.0), Vector3(1.66, 0.38, 0.1), cor.darkened(0.08))
			for i in 3:
				m.bola(t * _em(-0.4 + i * 0.4, 1.0, 0.7 + (i % 2) * 0.6), Vector3(0.3, 0.32, 0.4), [Color("7ab648"), Color("5a9e3c"), Color("8fc455")][i], 7, 4)
		"caminhao":
			m.bloco(t * _em(0, 0.4, -1.45), Vector3(1.6, 1.4, 1.1), cor, 0.12, 0.94)
			m.caixa(t * _em(0, 1.15, -1.98), Vector3(1.35, 0.5, 0.1), VIDRO)
			m.caixa(t * _em(0, 1.15, -1.5), Vector3(1.64, 0.45, 0.6), VIDRO)
			m.caixa(t * _em(0, 0.55, 0.65), Vector3(1.66, 0.14, 2.9), Color("4a4d58"))
			for i in 8:
				var q := t * _em(-0.55 + (i % 2) * 1.1, 0.69, -0.45 + (i / 2) * 0.72)
				m.cilindro(q, 0.27, 0.27, 0.72, Color("3f8fd0"), 8)
				m.cilindro(q * _em(0, 0.72, 0), 0.13, 0.13, 0.14, Color("2f6fb0"), 6)
		_:
			m.bloco(t * _em(0, 0.3, 0), Vector3(1.66, 0.55, 4.0), cor, 0.12)
			m.bloco(t * _em(0, 0.8, 0.2), Vector3(1.46, 0.62, 2.1), VIDRO, 0.08, 0.78)
			m.bloco(t * _em(0, 1.36, 0.2), Vector3(1.16, 0.09, 1.65), cor, 0.03)
			for z: float in [-0.35, 0.75]:
				m.caixa(t * _em(0, 0.84, z), Vector3(1.42, 0.55, 0.08), cor.darkened(0.1), 0.84)
			m.caixa(t * _em(0, 0.32, -2.0), Vector3(1.6, 0.14, 0.1), cromo)
			m.caixa(t * _em(0, 0.5, -2.01), Vector3(0.7, 0.16, 0.05), Color("2b2d36"))
	if tipo != "fusca":
		for x: float in [-0.58, 0.58]:
			m.caixa(t * _em(x, 0.55, frente - 0.03), Vector3(0.3, 0.2, 0.08), Color("fff6cf"))
	for x: float in [-0.55, 0.55]:
		m.caixa(t * _em(x, 0.55, tras), Vector3(0.28, 0.2, 0.1), Color("e23030"))
	m.caixa(t * _em(0, 0.42, tras + 0.03), Vector3(0.5, 0.18, 0.05), Color("e8eaee"))
	for x: float in [-0.72, 0.72]:
		for z: float in [-1.22, 1.22]:
			_roda(m, t * _em(x, 0.34, z), 0.34)


static func trator(m: Malha, t: Transform3D) -> void:
	var c := Color("2f9e4f")
	m.bloco(t * _em(0, 0.7, -0.8), Vector3(0.8, 0.75, 1.9), c, 0.1)
	m.bloco(t * _em(0, 0.6, 0.8), Vector3(1.1, 0.5, 1.2), c.darkened(0.1), 0.08)
	m.caixa(t * _em(0, 1.1, 1.1), Vector3(0.6, 0.6, 0.15), Color("2b2d36"))
	for x: float in [-0.5, 0.5]:
		for z: float in [0.4, 1.3]:
			m.caixa(t * _em(x, 1.0, z), Vector3(0.07, 1.4, 0.07), Color("2b2d36"))
		_roda(m, t * _em(x * 1.4, 0.75, 0.9), 0.75, 0.35)
		_roda(m, t * _em(x * 1.1, 0.42, -1.3), 0.42, 0.24)
	m.caixa(t * _em(0, 2.4, 0.85), Vector3(1.3, 0.08, 1.3), Color("ffd23f"))
	m.cano(t, Vector3(0.2, 1.4, -1.2), Vector3(0.2, 2.2, -1.2), 0.06, 0.06, Color("4a4d58"), 6)


# --- Obstaculos: [raio da batida, altura] ---

const OBSTACULOS := {
	"pneus": [0.5, 1.2], "cone": [0.3, 0.9], "caixotes": [0.55, 1.2], "barril": [0.42, 1.1], "feno": [0.7, 1.1], "vaso": [0.45, 1.2],
	"lixo": [0.5, 0.9], "cavalete": [0.6, 1.0], "tronco": [0.55, 0.9], "pedra": [0.75, 1.0], "guarda_sol": [0.35, 2.2], "melancias": [0.55, 0.8],
	"moto": [0.6, 1.1], "hidrante": [0.35, 0.9], "fogueira": [0.85, 1.0], "abobora": [0.5, 0.8], "barco": [1.0, 1.0], "leite": [0.35, 0.9],
}


static func obstaculo(m: Malha, tipo: String, t: Transform3D) -> void:
	carimbo(m, "o_" + tipo, t, func(n: Malha, u: Transform3D) -> void: _obstaculo(n, tipo, u))


static func _obstaculo(m: Malha, tipo: String, t: Transform3D) -> void:
	match tipo:
		"pneus":
			for i in 3:
				var c := t * _em(0.05 * (i % 2), 0.36 * i, 0)
				m.cilindro(c, 0.44, 0.52, 0.12, PNEU if i != 1 else BRANCO, 11)
				m.cilindro(c * _em(0, 0.12, 0), 0.52, 0.44, 0.22, PNEU if i != 1 else BRANCO, 11)
			m.cilindro(t * _em(0, 1.02, 0), 0.24, 0.24, 0.08, Color("101116"), 9)
		"cone":
			m.caixa(t, Vector3(0.6, 0.06, 0.6), Color("e2561c"))
			for i in 4:
				m.cilindro(t * _em(0, 0.06 + i * 0.2, 0), 0.22 - i * 0.047, 0.173 - i * 0.047, 0.2, Color("ff7a1a") if i % 2 == 0 else BRANCO, 8)
		"caixotes":
			_caixote(m, t, 0.85)
			_caixote(m, t * _em(0.08, 0.62, 0.05, 0.35), 0.7)
		"barril":
			m.cilindro(t, 0.34, 0.42, 0.5, Color("2f74b8"), 10)
			m.cilindro(t * _em(0, 0.5, 0), 0.42, 0.34, 0.5, Color("2f74b8"), 10)
			for y: float in [0.1, 0.47, 0.84]:
				m.cilindro(t * _em(0, y, 0), 0.43, 0.43, 0.07, Color("d8dde6"), 10)
		"feno":
			var d := t * Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(0.55, 0.62, 0))
			m.cilindro(d, 0.64, 0.64, 1.1, Color("e3bd55"), 11)
			for x: float in [0.25, 0.75]:
				m.cilindro(d * _em(0, x, 0), 0.66, 0.66, 0.06, Color("b98f35"), 11)
			m.cilindro(d * _em(0, -0.01, 0), 0.35, 0.35, 1.12, Color("cfa643"), 9)
		"vaso":
			m.cilindro(t, 0.26, 0.42, 0.55, Color("c2673c"), 9)
			m.cilindro(t * _em(0, 0.55, 0), 0.46, 0.46, 0.1, Color("d67b4c"), 9)
			m.bola(t * _em(0, 0.9, 0), Vector3(0.5, 0.42, 0.5), Color("4f9a4a"), 7, 4)
			for i in 5:
				m.bola(t * _em(cos(i * 1.3) * 0.38, 1.05 + (i % 2) * 0.12, sin(i * 1.3) * 0.38), Vector3.ONE * 0.1, Color("f2608a"), 5, 3)
		"lixo":
			m.bola(t * _em(0, 0.32, 0), Vector3(0.42, 0.4, 0.4), Color("3a3d52"), 7, 5)
			m.bola(t * _em(0.36, 0.24, 0.25), Vector3(0.32, 0.3, 0.32), Color("2d3040"), 7, 5)
			m.cilindro(t * _em(0, 0.68, 0), 0.06, 0.14, 0.16, Color("4a4d66"), 6)
			m.caixa(t * _em(-0.35, 0, 0.3, 0.4), Vector3(0.45, 0.35, 0.4), Color("c49a63"))
		"cavalete":
			for x: float in [-0.5, 0.5]:
				m.cano(t, Vector3(x, 0, -0.25), Vector3(x, 0.95, 0), 0.04, 0.04, BRANCO, 4)
				m.cano(t, Vector3(x, 0, 0.25), Vector3(x, 0.95, 0), 0.04, 0.04, BRANCO, 4)
			for i in 6:
				m.caixa(t * _em(-0.55 + i * 0.22, 0.6, 0), Vector3(0.22, 0.3, 0.1), Color("e2483d") if i % 2 else BRANCO)
			m.bola(t * _em(0, 1.0, 0), Vector3.ONE * 0.1, Color("ffd23f"), 6, 4)
		"tronco":
			m.cano(t, Vector3(-0.6, 0.3, 0), Vector3(0.6, 0.3, 0.1), 0.32, 0.28, Color("7a5230"), 8)
			m.cano(t, Vector3(-0.63, 0.3, 0), Vector3(-0.6, 0.3, 0), 0.24, 0.24, Color("d8ab72"), 8)
			m.cano(t, Vector3(0.1, 0.4, 0), Vector3(0.2, 0.85, 0.1), 0.09, 0.05, Color("7a5230"), 5)
			m.bola(t * _em(0.2, 0.92, 0.1), Vector3(0.2, 0.14, 0.2), Color("63b055"), 5, 3)
		"pedra":
			m.bola(t * _em(0, 0.3, 0, 0.4), Vector3(0.78, 0.66, 0.7), Color("83858f"), 7, 5)
			m.bola(t * _em(0.3, 0.7, 0.1, 1.0), Vector3(0.4, 0.3, 0.42), Color("9b9da6"), 6, 4)
			m.bola(t * _em(-0.2, 0.86, 0), Vector3(0.36, 0.12, 0.3), Color("6f9a55"), 6, 3)
		"guarda_sol":
			m.cano(t, Vector3.ZERO, Vector3(0, 2.1, 0), 0.04, 0.04, BRANCO, 5)
			for i in 10:
				var a := TAU * i / 10.0
				var b := TAU * (i + 1) / 10.0
				var c := Color("e2483d") if i % 2 else Color("ffd84d")
				var p := t * Vector3(0, 2.35, 0)
				var q := t * Vector3(cos(a) * 1.25, 1.85, sin(a) * 1.25)
				var r := t * Vector3(cos(b) * 1.25, 1.85, sin(b) * 1.25)
				m.tri(p, q, r, c)
				m.tri(p, r, q, c.darkened(0.2))
			m.caixa(t * _em(0.0, 0.0, 0.0), Vector3(0.45, 0.32, 0.36), Color("3fa7e0"))
			m.caixa(t * _em(0.0, 0.32, 0.0), Vector3(0.48, 0.08, 0.39), BRANCO)
		"melancias":
			for p: Vector3 in [Vector3(-0.28, 0.25, 0), Vector3(0.28, 0.25, 0.06), Vector3(0, 0.25, 0.42), Vector3(0.02, 0.62, 0.14)]:
				m.bola(t * Transform3D(Basis(Vector3.UP, p.z * 5), p), Vector3(0.3, 0.25, 0.25), Color("3f8a3c"), 8, 5)
				m.bola(t * Transform3D(Basis(Vector3.UP, p.z * 5), p), Vector3(0.306, 0.2, 0.2), Color("8fc455"), 4, 4)
		"moto":
			for z: float in [-0.6, 0.6]:
				_roda(m, t * _em(0, 0.32, z), 0.32, 0.12)
			m.bloco(t * _em(0, 0.45, -0.05), Vector3(0.26, 0.3, 0.7), Color("e2483d"), 0.06)
			m.bloco(t * _em(0, 0.72, 0.35), Vector3(0.26, 0.1, 0.6), Color("2b2d36"), 0.03)
			m.cano(t, Vector3(0, 0.32, -0.6), Vector3(0, 0.98, -0.35), 0.04, 0.04, Color("cfd3da"), 5)
			m.cano(t, Vector3(-0.32, 1.0, -0.32), Vector3(0.32, 1.0, -0.32), 0.03, 0.03, Color("2b2d36"), 5)
			m.bloco(t * _em(0, 0.82, 0.6), Vector3(0.46, 0.44, 0.44), Color("ffcf3f"), 0.05)
		"hidrante":
			m.cilindro(t, 0.24, 0.24, 0.08, Color("a82a24"), 8)
			m.cilindro(t * _em(0, 0.08, 0), 0.17, 0.17, 0.5, Color("e2362c"), 8)
			m.bola(t * _em(0, 0.6, 0), Vector3(0.2, 0.17, 0.2), Color("f04a3c"), 8, 5)
			m.cano(t, Vector3(-0.28, 0.42, 0), Vector3(0.28, 0.42, 0), 0.08, 0.08, Color("ffd23f"), 6)
		"abobora":
			for i in 6:
				var a := TAU * i / 6.0
				m.bola(t * _em(cos(a) * 0.17, 0.3, sin(a) * 0.17), Vector3(0.24, 0.3, 0.24), Color("f07a22") if i % 2 else Color("e06914"), 6, 5)
			m.cano(t, Vector3(0, 0.52, 0), Vector3(0.05, 0.75, 0), 0.06, 0.04, Color("5a8a3a"), 5)
		"barco":
			for i in 5:
				var z0 := -1.3 + i * 0.52
				var w := [0.15, 0.5, 0.62, 0.6, 0.5, 0.4]
				for l: float in [-1.0, 1.0]:
					var q := [t * Vector3(l * w[i], 0.75, z0), t * Vector3(l * w[i + 1], 0.75, z0 + 0.52), t * Vector3(l * w[i + 1] * 0.5, 0.1, z0 + 0.52), t * Vector3(l * w[i] * 0.5, 0.1, z0)]
					m.quad(q[0], q[1], q[2], q[3], Color("2f8fd0"))
					m.quad(q[3], q[2], q[1], q[0], Color("e8dcc4"))
					m.cano(t, Vector3(l * w[i], 0.76, z0), Vector3(l * w[i + 1], 0.76, z0 + 0.52), 0.05, 0.05, Color("ffd23f"), 4)
			m.caixa(t * _em(0, 0.1, 1.28), Vector3(0.7, 0.66, 0.06), Color("2f8fd0"))
			m.caixa(t * _em(0, 0.5, 0.3), Vector3(1.0, 0.06, 0.25), MADEIRA)
		"leite":
			m.cilindro(t, 0.28, 0.28, 0.55, Color("c9ced6"), 9)
			m.cilindro(t * _em(0, 0.55, 0), 0.28, 0.16, 0.15, Color("b5bac4"), 9)
			m.cilindro(t * _em(0, 0.7, 0), 0.2, 0.2, 0.1, Color("e4e8ee"), 9)
		"fogueira":
			for i in 5:
				for k in 2:
					var y := 0.14 + i * 0.22
					var d := 0.62 - i * 0.07
					var b := Transform3D(Basis(Vector3.UP, PI / 2 * (i % 2)), Vector3.ZERO)
					m.cano(t * b, Vector3(-d, y, d * (k * 2 - 1) * 0.8), Vector3(d, y, d * (k * 2 - 1) * 0.8), 0.1, 0.1, Color("7a4a2c") if i % 2 else Color("5f3a22"), 6)


static func _caixote(m: Malha, t: Transform3D, e: float) -> void:
	for i in 3:
		m.caixa(t * _em(0, 0.04 + i * 0.2 * e, 0), Vector3(e, 0.15 * e, e * 0.75), Color("d8a868") if i % 2 == 0 else Color("c9965a"))
	for x: float in [-0.5, 0.5]:
		for z: float in [-0.375, 0.375]:
			m.caixa(t * _em(x * e, 0, z * e), Vector3(0.09, 0.66 * e, 0.09), Color("a87443"))
	for i in 5:
		m.bola(t * _em((-0.32 + (i % 3) * 0.3) * e, 0.66 * e, (-0.18 + (i / 3) * 0.3) * e), Vector3.ONE * 0.15 * e, Color("f07a22") if i % 2 else Color("ffb02e"), 6, 4)


# --- Bichos, de frente para -Z ---

static func bicho(m: Malha, tipo: String, cor: Color) -> void:
	var t := Transform3D.IDENTITY
	match tipo:
		"galinha":
			m.bola(t * _em(0, 0.32, 0.03), Vector3(0.18, 0.18, 0.25), cor, 7, 5)
			m.cano(t, Vector3(0, 0.38, -0.14), Vector3(0, 0.6, -0.2), 0.09, 0.07, cor, 6)
			m.bola(t * _em(0, 0.64, -0.21), Vector3(0.09, 0.09, 0.1), cor, 6, 4)
			m.caixa(t * _em(0, 0.7, -0.2), Vector3(0.03, 0.09, 0.14), Color("e2362c"))
			m.cano(t, Vector3(0, 0.63, -0.28), Vector3(0, 0.61, -0.4), 0.035, 0.0, Color("f2a52e"), 4)
			for x: float in [-0.08, 0.08]:
				m.cano(t, Vector3(x, 0, 0), Vector3(x, 0.2, 0.02), 0.02, 0.02, Color("f2a52e"), 4)
				m.bola(t * _em(x * 2.0, 0.34, 0.05), Vector3(0.05, 0.12, 0.17), cor.darkened(0.15), 5, 4)
				m.bola(t * _em(x * 0.95, 0.67, -0.26), Vector3.ONE * 0.02, Color("17151c"), 4, 3)
			m.caixa(t * Transform3D(Basis(Vector3.RIGHT, 0.6), Vector3(0, 0.36, 0.24)), Vector3(0.05, 0.28, 0.14), cor.darkened(0.25))
		"vaca", "capivara":
			var vaca := tipo == "vaca"
			var e := 1.0 if vaca else 0.55
			var u := t.scaled(Vector3.ONE * e)
			m.bola(u * _em(0, 0.95, 0), Vector3(0.42, 0.42, 0.85), cor, 9, 6)
			m.bola(u * _em(0, 1.2 if vaca else 1.1, -0.95), Vector3(0.24, 0.26, 0.36), cor, 7, 5)
			m.bloco(u * _em(0, 0.95 if vaca else 0.9, -1.25), Vector3(0.32, 0.26, 0.2), Color("f0b8a8") if vaca else cor.darkened(0.25), 0.06)
			for x: float in [-0.24, 0.24]:
				for z: float in [-0.5, 0.5]:
					m.cano(u, Vector3(x, 0, z), Vector3(x, 0.75, z), 0.09, 0.12, cor.darkened(0.1), 6)
				m.bola(u * _em(x, 1.42 if vaca else 1.36, -0.85), Vector3(0.12, 0.07, 0.06) if vaca else Vector3(0.07, 0.07, 0.05), cor.darkened(0.3), 5, 4)
				m.bola(u * _em(x * 0.85, 1.28 if vaca else 1.2, -1.14), Vector3.ONE * 0.045, Color("17151c"), 5, 4)
				if vaca:
					m.cano(u, Vector3(x * 0.6, 1.42, -0.9), Vector3(x * 1.1, 1.64, -0.95), 0.05, 0.01, Color("e8dcc4"), 5)
			if vaca:
				for p: Vector3 in [Vector3(0.24, 1.1, 0.25), Vector3(-0.26, 1.05, -0.25), Vector3(-0.1, 1.24, 0.4)]:
					m.bola(u * Transform3D(Basis.IDENTITY, p), Vector3(0.22, 0.2, 0.3), Color("3a3238"), 6, 4)
				m.cano(u, Vector3(0, 1.1, 0.84), Vector3(0, 0.5, 0.95), 0.03, 0.03, cor.darkened(0.2), 4)
		"caranguejo":
			m.bola(t * _em(0, 0.18, 0), Vector3(0.3, 0.14, 0.22), cor, 8, 5)
			for x: float in [-1.0, 1.0]:
				for i in 3:
					m.cano(t, Vector3(x * 0.22, 0.18, -0.1 + i * 0.1), Vector3(x * 0.5, 0.0, -0.16 + i * 0.16), 0.03, 0.02, cor.darkened(0.15), 4)
				m.cano(t, Vector3(x * 0.2, 0.2, -0.14), Vector3(x * 0.36, 0.26, -0.34), 0.04, 0.05, cor, 5)
				m.bola(t * _em(x * 0.36, 0.3, -0.42), Vector3(0.1, 0.08, 0.13), cor.lightened(0.15), 6, 4)
				m.cano(t, Vector3(x * 0.08, 0.28, -0.14), Vector3(x * 0.09, 0.42, -0.17), 0.02, 0.02, cor, 4)
				m.bola(t * _em(x * 0.09, 0.44, -0.17), Vector3.ONE * 0.05, BRANCO, 5, 4)
		"gato", _:
			var gato := tipo == "gato"
			var u := t.scaled(Vector3.ONE * (0.72 if gato else 1.0))
			m.bola(u * _em(0, 0.42, 0.02), Vector3(0.15, 0.16, 0.38), cor, 8, 5)
			m.bola(u * _em(0, 0.42, -0.2), Vector3(0.17, 0.18, 0.2), cor, 7, 5)
			m.cano(u, Vector3(0, 0.48, -0.28), Vector3(0, 0.62, -0.42), 0.1, 0.09, cor, 6)
			m.bola(u * _em(0, 0.67, -0.46), Vector3(0.15, 0.15, 0.16), cor.lightened(0.08), 8, 5)
			if not gato:
				m.bloco(u * _em(0, 0.56, -0.65), Vector3(0.13, 0.12, 0.2), cor.lightened(0.2), 0.03)
				m.bola(u * _em(0, 0.68, -0.75), Vector3(0.045, 0.035, 0.03), Color("17151c"), 5, 4)
			for x: float in [-1.0, 1.0]:
				if gato:
					m.cano(u, Vector3(x * 0.08, 0.76, -0.44), Vector3(x * 0.1, 0.92, -0.44), 0.05, 0.0, cor.darkened(0.2), 4)
				else:
					m.bola(u * _em(x * 0.15, 0.68, -0.42), Vector3(0.04, 0.12, 0.08), cor.darkened(0.35), 5, 4)
				m.bola(u * _em(x * 0.07, 0.72, -0.6), Vector3.ONE * 0.026, Color("17151c"), 4, 3)
				for z: float in [-0.22, 0.26]:
					m.cano(u, Vector3(x * 0.09, 0.0, z - 0.02), Vector3(x * 0.09, 0.38, z), 0.035, 0.06, cor.darkened(0.08), 5)
			m.cano(u, Vector3(0, 0.5, 0.34), Vector3(0, 0.82, 0.5), 0.045, 0.025, cor, 5)

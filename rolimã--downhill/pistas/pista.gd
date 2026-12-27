class_name Pista
extends Node3D
## Base de qualquer pista: traca a rua, as calcadas, as muretas e o terreno em volta.
## Uma pista nova herda daqui, descreve o tracado em _descrever() e enfeita em _enfeitar().

const CALCADA := 2.6
const PEDACO := 40  # metros por malha, para o motor descartar o que esta fora da tela

var tracado: Tracado
## Solidos soltos na rua: {pos, raio}. Servem para o raspao e para os bots desviarem.
var obstaculos: Array[Dictionary] = []
var metro_largada := 12.0
var metro_chegada := 100.0

var cor_rua := Color("5b5d6b")
var cor_rua_2 := Color("63667a")
var cor_calcada := Color("c9b79c")
var cor_mureta := Color("e8dcc4")
var cor_mato := Color("7fb04a")


func _init() -> void:
	_descrever()
	_construir_rua()
	_construir_terreno()
	_enfeitar()


func _descrever() -> void:
	pass


func _enfeitar() -> void:
	pass


func _construir_rua() -> void:
	var total := tracado.pontos.size()
	var ini := 0
	while ini < total - 1:
		var fim := mini(ini + PEDACO, total - 1)
		var rua := Malha.new()
		var calcada := Malha.new()
		var mureta := Malha.new()
		var barreira := Malha.new()
		for i in range(ini, fim):
			var a := tracado.transformar(i)
			var b := tracado.transformar(i + 1)
			a.origin = tracado.pontos[i]
			b.origin = tracado.pontos[i + 1]
			var la := tracado.larguras[i] * 0.5
			var lb := tracado.larguras[i + 1] * 0.5
			var cor := cor_rua if (i / 6) % 2 == 0 else cor_rua_2
			rua.quad(a * Vector3(-la, 0, 0), b * Vector3(-lb, 0, 0), b * Vector3(0, 0, 0), a * Vector3(0, 0, 0), cor)
			rua.quad(a * Vector3(0, 0, 0), b * Vector3(0, 0, 0), b * Vector3(lb, 0, 0), a * Vector3(la, 0, 0), cor)
			# Faixa tracejada no meio: ajuda a sentir a velocidade
			if i % 8 < 3:
				rua.quad(a * Vector3(-0.09, 0.015, 0), b * Vector3(-0.09, 0.015, 0), b * Vector3(0.09, 0.015, 0), a * Vector3(0.09, 0.015, 0), Color("f3d36b"))
			for l: float in [-1.0, 1.0]:
				var a0 := a * Vector3(l * la, 0, 0)
				var b0 := b * Vector3(l * lb, 0, 0)
				var a1 := a * Vector3(l * (la + 0.25), 0.12, 0)
				var b1 := b * Vector3(l * (lb + 0.25), 0.12, 0)
				var a2 := a * Vector3(l * (la + CALCADA), 0.14, 0)
				var b2 := b * Vector3(l * (lb + CALCADA), 0.14, 0)
				var guia := Color("f4efe4") if (i / 2) % 2 == 0 else _cor_guia(i, l)
				_faixa(calcada, a0, b0, b1, a1, guia, l)
				_faixa(calcada, a1, b1, b2, a2, cor_calcada if (i / 3) % 2 == 0 else cor_calcada.darkened(0.06), l)
				var alto := Vector3.UP * 0.75
				var fora_a := a.basis.x * l * 0.3
				var fora_b := b.basis.x * l * 0.3
				var cm := cor_mureta if (i / 4) % 2 == 0 else cor_mureta.darkened(0.08)
				_faixa(mureta, a2, b2, b2 + alto, a2 + alto, cm, l)
				_faixa(mureta, a2 + alto, b2 + alto, b2 + alto + fora_b, a2 + alto + fora_a, cm.lightened(0.2), l)
				_faixa(mureta, a2 + alto + fora_a, b2 + alto + fora_b, b2 + fora_b - Vector3.UP * 3, a2 + fora_a - Vector3.UP * 3, cm.darkened(0.15), l)
				_faixa(barreira, a2 - Vector3.UP, b2 - Vector3.UP, b2 + Vector3.UP * 5, a2 + Vector3.UP * 5, Color.WHITE, l)
		rua.instancia(self, false)
		rua.colisao(self, Carrinho.CAMADA_CHAO, &"asfalto")
		calcada.instancia(self, false)
		calcada.colisao(self, Carrinho.CAMADA_CHAO, &"calcada")
		mureta.instancia(self)
		barreira.colisao(self, Carrinho.CAMADA_PAREDE)
		ini = fim


## Guia vermelha por fora das curvas, para a curva ser vista de longe.
func _cor_guia(i: int, lado: float) -> Color:
	var k := tracado.curvatura_em(i + 6)
	return Color("d8432f") if absf(k) > 0.015 and signf(k) != lado else Color("d6cdb9")


func _faixa(m: Malha, a: Vector3, b: Vector3, c: Vector3, d: Vector3, cor: Color, lado: float) -> void:
	if lado > 0.0:
		m.quad(a, b, c, d, cor)
	else:
		m.quad(d, c, b, a, cor)


## Terreno em grade: perto da rua acompanha a altura dela, longe mistura as alturas vizinhas.
func _construir_terreno() -> void:
	const CELULA := 7.0
	const MARGEM := 70.0
	var amostras := PackedVector3Array()
	var caixa := AABB(tracado.pontos[0], Vector3.ZERO)
	for i in range(0, tracado.pontos.size(), 7):
		amostras.append(tracado.pontos[i])
		caixa = caixa.expand(tracado.pontos[i])
	caixa = caixa.grow(MARGEM)
	var nx := int(caixa.size.x / CELULA) + 1
	var nz := int(caixa.size.z / CELULA) + 1
	var alturas := PackedFloat32Array()
	alturas.resize((nx + 1) * (nz + 1))
	var ruido := FastNoiseLite.new()
	ruido.frequency = 0.02
	for iz in nz + 1:
		for ix in nx + 1:
			var x := caixa.position.x + ix * CELULA
			var z := caixa.position.z + iz * CELULA
			var soma := 0.0
			var pesos := 0.0
			var menor := INF
			for p in amostras:
				var d := (p.x - x) * (p.x - x) + (p.z - z) * (p.z - z) + 1.0
				var w := 1.0 / (d * d * d)
				soma += p.y * w
				pesos += w
				menor = minf(menor, d)
			var longe := clampf((sqrt(menor) - 14.0) / 45.0, 0.0, 1.0)
			alturas[iz * (nx + 1) + ix] = soma / pesos - 1.5 + ruido.get_noise_2d(x, z) * 22.0 * longe
	var bloco := 12
	for bz in range(0, nz, bloco):
		for bx in range(0, nx, bloco):
			var m := Malha.new()
			for iz in range(bz, mini(bz + bloco, nz)):
				for ix in range(bx, mini(bx + bloco, nx)):
					var p: Array[Vector3] = []
					for o: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
						p.append(Vector3(caixa.position.x + (ix + o.x) * CELULA, alturas[(iz + o.y) * (nx + 1) + ix + o.x], caixa.position.z + (iz + o.y) * CELULA))
					var tom := 0.10 * ruido.get_noise_2d(ix * 90.0, iz * 90.0)
					var cor := cor_mato.lightened(tom) if tom > 0.0 else cor_mato.darkened(-tom)
					m.tri(p[0], p[1], p[2], cor)
					m.tri(p[0], p[2], p[3], cor.darkened(0.03))
			m.instancia(self, false)


func obstaculo(s: float, desvio: float, raio: float, altura: float) -> Transform3D:
	var t := tracado.transformar(s)
	t.origin += t.basis.x * desvio
	obstaculos.append({"pos": t.origin, "raio": raio, "s": s, "desvio": desvio})
	var forma := CylinderShape3D.new()
	forma.radius = raio
	forma.height = altura + 2.0
	var corpo := StaticBody3D.new()
	corpo.collision_layer = Carrinho.CAMADA_PAREDE
	corpo.collision_mask = 0
	var cs := CollisionShape3D.new()
	cs.shape = forma
	corpo.add_child(cs)
	corpo.position = t.origin + Vector3.UP * altura * 0.5
	add_child(corpo)
	return t


## Rampa de madeira apoiada na rua, com a ponta alta no fim.
func rampa(s: float, desvio: float, largura: float, m: float, altura: float) -> void:
	var a := tracado.transformar(s)
	var b := tracado.transformar(s + m)
	var x0 := desvio - largura * 0.5
	var x1 := desvio + largura * 0.5
	var topo := Malha.new()
	var up := Vector3.UP * altura
	var partes := 6
	for i in partes:
		var t0 := float(i) / partes
		var t1 := float(i + 1) / partes
		var h0 := up * t0 * t0
		var h1 := up * t1 * t1
		topo.quad((a * Vector3(x0, 0.02, 0)).lerp(b * Vector3(x0, 0.02, 0), t0) + h0, (a * Vector3(x0, 0.02, 0)).lerp(b * Vector3(x0, 0.02, 0), t1) + h1,
			(a * Vector3(x1, 0.02, 0)).lerp(b * Vector3(x1, 0.02, 0), t1) + h1, (a * Vector3(x1, 0.02, 0)).lerp(b * Vector3(x1, 0.02, 0), t0) + h0,
			Color("d98a3d") if i % 2 == 0 else Color("f0b04f"))
	topo.colisao(self, Carrinho.CAMADA_CHAO, &"asfalto")
	var c := b * Vector3(x0, 0, 0)
	var d := b * Vector3(x1, 0, 0)
	topo.quad(d, d + up, c + up, c, Color("8a4f24"))
	topo.tri(a * Vector3(x0, 0, 0), c, c + up, Color("9c5b2b"))
	topo.tri(a * Vector3(x1, 0, 0), d + up, d, Color("9c5b2b"))
	topo.instancia(self)

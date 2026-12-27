class_name Pista
extends Node3D
## Base de qualquer pista: traca a rua, as calcadas, as muretas, os atalhos e o terreno.
## Uma pista nova herda daqui, descreve o tracado em _descrever() e enfeita em _enfeitar().

const CALCADA := 2.6
const PEDACO := 40  # metros por malha, para o motor descartar o que esta fora da tela

var tracado: Tracado
var atalhos: Array[Atalho] = []
## Tudo o que esta na rua: {pos, raio, s: metro na linha, desvio, atalho: Atalho ou null}.
var obstaculos: Array[Dictionary] = []  # solidos
var buracos: Array[Dictionary] = []
var bichos: Array[Dictionary] = []  # tambem {vai: segundos por travessia, fase, no}
## Tempo da corrida. Os bichos dependem so dele, e por isso sao iguais para todos.
var relogio := 0.0
var metro_largada := 12.0
var metro_chegada := 100.0

var cor_rua := Color("5b5d6b")
var cor_rua_2 := Color("63667a")
var cor_calcada := Color("c9b79c")
var cor_mureta := Color("e8dcc4")
var cor_mato := Color("7fb04a")
var paredes := [Color("e8734a"), Color("f2c14e"), Color("5fb3b3"), Color("d95d72"), Color("8cc26f"), Color("6f8fd9"), Color("f1e3c6")]


func _init() -> void:
	_descrever()
	_construir_rua()
	for a in atalhos:
		_construir_atalho(a)
	_construir_terreno()
	_enfeitar()


func _descrever() -> void:
	pass


func _enfeitar() -> void:
	pass


func abrir_atalho(nome: String, entra: float, sai: float, largura: float, piso: StringName) -> Atalho:
	var a := Atalho.new()
	a.nome = nome
	a.entra = entra
	a.sai = sai
	a.piso = piso
	a.linha = Tracado.de_ligacao(tracado.ponto_em(entra), tracado.rumo_em(entra), tracado.ponto_em(sai), tracado.rumo_em(sai), largura)
	var p := a.linha.pontos
	var n := p.size()
	# Onde o atalho ainda esta em cima da rua, ele copia a altura dela
	var de := 0
	var ate := n - 1
	for i in range(1, n):
		var q := _na_rua(p[i], entra + i)
		if absf(q.y) > tracado.largura_em(q.x) * 0.5 + CALCADA:
			de = i
			break
		p[i].y = altura_rua(q)
	for i in range(n - 2, 0, -1):
		var q := _na_rua(p[i], sai - (n - 1 - i))
		if absf(q.y) > tracado.largura_em(q.x) * 0.5 + CALCADA:
			ate = i
			break
		p[i].y = altura_rua(q)
	a.solto_de = de
	a.solto_ate = ate
	var m := float(ate - de + 2)
	var ya := p[de - 1].y
	var yb := p[ate + 1].y
	for i in range(de, ate + 1):
		var u := (i - de + 1) / m
		p[i].y = lerpf(ya, yb, lerpf(u, u * u * (3.0 - 2.0 * u), 0.45))
	a.linha.pontos = p
	atalhos.append(a)
	return a


func _na_rua(p: Vector3, perto: float) -> Vector2:
	var melhor := 0
	var menor := INF
	for i in range(maxi(int(perto) - 60, 0), mini(int(perto) + 60, tracado.pontos.size())):
		var q := tracado.pontos[i]
		var d := (q.x - p.x) * (q.x - p.x) + (q.z - p.z) * (q.z - p.z)
		if d < menor:
			menor = d
			melhor = i
	var r := tracado.rumos[melhor]
	var v := p - tracado.pontos[melhor]
	return Vector2(melhor, v.x * cos(r) - v.z * sin(r))


func altura_rua(q: Vector2) -> float:
	var t := tracado.transformar(q.x)
	var fora := absf(q.y) > tracado.largura_em(q.x) * 0.5
	return (t * Vector3(q.y, 0.13 if fora else 0.0, 0)).y


## A mureta da rua some onde passa um atalho.
func _aberto(p: Vector3, s: int) -> bool:
	for a in atalhos:
		if s < a.entra - 5 or s > a.sai + 5:
			continue
		for i in a.linha.pontos.size():
			var q := a.linha.pontos[i]
			if absf(q.y - p.y) < 3.0 and Vector2(q.x - p.x, q.z - p.z).length() < a.linha.larguras[i] * 0.5 + 0.35:
				return true
	return false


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
				if _aberto((a2 + b2) * 0.5, i):
					continue
				_murar(mureta, barreira, a2, b2, a.basis.x * l, b.basis.x * l, cor_mureta if (i / 4) % 2 == 0 else cor_mureta.darkened(0.08), 0.75, l)
		_guardar(rua, Carrinho.CAMADA_CHAO, &"asfalto")
		_guardar(calcada, Carrinho.CAMADA_CHAO, &"calcada")
		mureta.instancia(self)
		barreira.colisao(self, Carrinho.CAMADA_PAREDE)
		ini = fim


func _guardar(m: Malha, camada: int, piso: StringName) -> void:
	if m.vazia():
		return
	m.instancia(self, false)
	m.colisao(self, camada, piso)


func _murar(mureta: Malha, barreira: Malha, a: Vector3, b: Vector3, fora_a: Vector3, fora_b: Vector3, cor: Color, altura: float, l: float) -> void:
	var alto := Vector3.UP * altura
	fora_a *= 0.3
	fora_b *= 0.3
	_faixa(mureta, a, b, b + alto, a + alto, cor, l)
	_faixa(mureta, a + alto, b + alto, b + alto + fora_b, a + alto + fora_a, cor.lightened(0.2), l)
	_faixa(mureta, a + alto + fora_a, b + alto + fora_b, b + fora_b - Vector3.UP * 3, a + fora_a - Vector3.UP * 3, cor.darkened(0.15), l)
	_faixa(barreira, a - Vector3.UP, b - Vector3.UP, b + Vector3.UP * 5, a + Vector3.UP * 5, Color.WHITE, l)


## Guia vermelha por fora das curvas, para a curva ser vista de longe.
func _cor_guia(i: int, lado: float) -> Color:
	var k := tracado.curvatura_em(i + 6)
	return Color("d8432f") if absf(k) > 0.015 and signf(k) != lado else Color("d6cdb9")


func _faixa(m: Malha, a: Vector3, b: Vector3, c: Vector3, d: Vector3, cor: Color, lado: float) -> void:
	if lado > 0.0:
		m.quad(a, b, c, d, cor)
	else:
		m.quad(d, c, b, a, cor)


func _construir_atalho(a: Atalho) -> void:
	var t := a.linha
	var liso := Malha.new()
	var visto := Malha.new()
	var mureta := Malha.new()
	var barreira := Malha.new()
	var claro := Color("b9a184") if a.piso == &"terra" else Color("d9d2c4")
	var escuro := claro.darkened(0.1)
	var muro := Color("c98a5e") if a.piso == &"terra" else Color("9fc3d6")
	for i in range(maxi(a.solto_de - 4, 0), mini(a.solto_ate + 4, t.pontos.size() - 1)):
		var x := t.transformar(i)
		var y := t.transformar(i + 1)
		x.origin = t.pontos[i]
		y.origin = t.pontos[i + 1]
		var m := t.larguras[i] * 0.5
		var solto := i >= a.solto_de - 1 and i <= a.solto_ate
		var desce := Vector3.ZERO if solto else Vector3.DOWN * 0.04
		var p0 := x * Vector3(-m, 0, 0) + desce
		var p1 := y * Vector3(-m, 0, 0) + desce
		var p2 := y * Vector3(m, 0, 0) + desce
		var p3 := x * Vector3(m, 0, 0) + desce
		liso.quad(p0, p1, p2, p3, claro)
		if a.piso == &"escada" and solto:
			# Degraus so na aparencia: a colisao e uma rampa lisa, para o carrinho nao engasgar
			for k in 2:
				var q0 := p0.lerp(p1, k * 0.5)
				var q1 := p0.lerp(p1, k * 0.5 + 0.5)
				var q2 := p3.lerp(p2, k * 0.5 + 0.5)
				var q3 := p3.lerp(p2, k * 0.5)
				var meio := (q0.y + q1.y) * 0.5
				var baixo := q1.y - (q0.y - q1.y) * 0.5
				visto.quad(Vector3(q0.x, meio, q0.z), Vector3(q1.x, meio, q1.z), Vector3(q2.x, meio, q2.z), Vector3(q3.x, meio, q3.z), claro if (i + k) % 2 == 0 else escuro)
				visto.quad(Vector3(q1.x, meio, q1.z), Vector3(q1.x, baixo, q1.z), Vector3(q2.x, baixo, q2.z), Vector3(q2.x, meio, q2.z), Color("a89c88"))
		else:
			visto.quad(p0, p1, p2, p3, claro if (i / 2) % 2 == 0 else escuro)
		if not solto:
			continue
		for l: float in [-1.0, 1.0]:
			var e0 := x * Vector3(l * m, 0, 0)
			var e1 := y * Vector3(l * m, 0, 0)
			var q := _na_rua((e0 + e1) * 0.5, a.entra + i if i < t.pontos.size() / 2 else a.sai - (t.pontos.size() - i))
			if absf(q.y) < tracado.largura_em(q.x) * 0.5 + CALCADA - 0.1:
				continue
			_murar(mureta, barreira, e0, e1, x.basis.x * l, y.basis.x * l, muro if (i / 3) % 2 == 0 else muro.darkened(0.07), 1.0, l)
	liso.colisao(self, Carrinho.CAMADA_CHAO, a.piso)
	visto.instancia(self, false)
	mureta.instancia(self)
	barreira.colisao(self, Carrinho.CAMADA_PAREDE)
	_placa(a)


## Arco colorido e setas no chao: quem presta atencao ve a entrada a tempo.
func _placa(a: Atalho) -> void:
	var m := Malha.new()
	var t := a.linha.transformar(a.solto_de + 1)
	var l := a.linha.larguras[0] * 0.5 + 0.2
	var cor := Color("ff7a1a")
	for x: float in [-l, l]:
		m.caixa(t.translated_local(Vector3(x, 0, 0)), Vector3(0.22, 3.4, 0.22), cor)
	m.caixa(t.translated_local(Vector3(0, 3.3, 0)), Vector3(l * 2 + 0.6, 0.5, 0.2), cor)
	for i in 5:
		m.caixa(t.translated_local(Vector3(-l + 0.35 + i * (l * 2 - 0.7) / 4.0, 2.9, 0)), Vector3(0.3, 0.42, 0.04), [Color("ffd23f"), Color("3fa7e0"), Color("e23d5b")][i % 3], 0.2)
	for i in 3:
		var s := maxf(a.solto_de - 4.0 - i * 3.5, 1.0)
		var b := a.linha.transformar(s)
		b.origin = a.linha.pontos[int(s)] + Vector3.UP * 0.035
		m.tri(b * Vector3(-0.7, 0, 0.6), b * Vector3(0, 0, -0.7), b * Vector3(0.7, 0, 0.6), cor)
	m.instancia(self, false)


## Terreno em grade: perto da rua acompanha a altura dela, longe mistura as alturas vizinhas.
func _construir_terreno() -> void:
	const CELULA := 7.0
	const BALDE := 70.0
	var baldes := {}
	var caixa := AABB(tracado.pontos[0], Vector3.ZERO)
	var linhas: Array[Tracado] = [tracado]
	for a in atalhos:
		linhas.append(a.linha)
	for t in linhas:
		for i in range(0, t.pontos.size(), 6):
			var p := t.pontos[i]
			caixa = caixa.expand(p)
			var k := Vector2i(floori(p.x / BALDE), floori(p.z / BALDE))
			for dx in [-1, 0, 1]:
				for dz in [-1, 0, 1]:
					var kk := k + Vector2i(dx, dz)
					if not baldes.has(kk):
						baldes[kk] = PackedVector3Array()
					baldes[kk].append(p)
	caixa = caixa.grow(BALDE)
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
			for p: Vector3 in baldes.get(Vector2i(floori(x / BALDE), floori(z / BALDE)), PackedVector3Array()):
				var d := (p.x - x) * (p.x - x) + (p.z - z) * (p.z - z) + 1.0
				var w := 1.0 / (d * d * d)
				soma += p.y * w
				pesos += w
				menor = minf(menor, d)
			if pesos == 0.0:
				alturas[iz * (nx + 1) + ix] = NAN
				continue
			var longe := clampf((sqrt(menor) - 14.0) / 45.0, 0.0, 1.0)
			alturas[iz * (nx + 1) + ix] = soma / pesos - 1.7 + ruido.get_noise_2d(x, z) * 22.0 * longe
	var bloco := 14
	for bz in range(0, nz, bloco):
		for bx in range(0, nx, bloco):
			var m := Malha.new()
			for iz in range(bz, mini(bz + bloco, nz)):
				for ix in range(bx, mini(bx + bloco, nx)):
					var p: Array[Vector3] = []
					var falta := false
					for o: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
						var h := alturas[(iz + o.y) * (nx + 1) + ix + o.x]
						falta = falta or is_nan(h)
						p.append(Vector3(caixa.position.x + (ix + o.x) * CELULA, h, caixa.position.z + (iz + o.y) * CELULA))
					if falta:
						continue
					var tom := 0.10 * ruido.get_noise_2d(ix * 90.0, iz * 90.0)
					var cor := cor_mato.lightened(tom) if tom > 0.0 else cor_mato.darkened(-tom)
					m.tri(p[0], p[1], p[2], cor)
					m.tri(p[0], p[2], p[3], cor.darkened(0.03))
			if not m.vazia():
				m.instancia(self, false)


# --- Pecas para montar uma pista ---

func _onde(s: float, desvio: float, atalho: Atalho) -> Transform3D:
	var t := (atalho.linha if atalho else tracado).transformar(s)
	t.origin += t.basis.x * desvio
	return t


func obstaculo(s: float, desvio: float, raio: float, altura: float, atalho: Atalho = null) -> Transform3D:
	var t := _onde(s, desvio, atalho)
	obstaculos.append({"pos": t.origin, "raio": raio, "s": s, "desvio": desvio, "atalho": atalho})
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


func pneus(s: float, desvio: float, atalho: Atalho = null) -> void:
	var t := obstaculo(s, desvio, 0.5, 1.2, atalho)
	var m := Malha.new()
	for i in 3:
		m.cilindro(t.translated_local(Vector3(0, 0.38 * i, 0)), 0.5, 0.5, 0.33, Color("2c2d36") if i != 1 else Color("f4f1e8"), 10)
	m.instancia(self)


## Carro parado junto da guia.
func carro(s: float, lado: float, cor: Color, perua := false) -> void:
	var desvio := lado * (tracado.largura_em(s) * 0.5 - 1.05)
	for d: float in [-1.25, 0.0, 1.25]:
		obstaculo(s + d, desvio, 0.85, 1.6)
	var t := _onde(s, desvio, null)
	var m := Malha.new()
	var vidro := Color("9fd3e6")
	m.caixa(t.translated_local(Vector3(0, 0.3, 0)), Vector3(1.65, 0.62, 3.9), cor, 0.96)
	if perua:
		m.caixa(t.translated_local(Vector3(0, 0.92, 0.05)), Vector3(1.6, 0.85, 3.7), Color("f4efe4"), 0.9)
		m.caixa(t.translated_local(Vector3(0, 1.05, 0.05)), Vector3(1.64, 0.42, 3.0), vidro, 0.96)
		m.caixa(t.translated_local(Vector3(0, 1.05, 1.86)), Vector3(1.2, 0.45, 0.1), vidro)
	else:
		m.caixa(t.translated_local(Vector3(0, 0.92, 0.2)), Vector3(1.5, 0.6, 2.1), vidro, 0.78)
		m.caixa(t.translated_local(Vector3(0, 1.5, 0.2)), Vector3(1.2, 0.07, 1.65), cor)
	for x: float in [-0.55, 0.55]:
		m.caixa(t.translated_local(Vector3(x, 0.55, 1.93)), Vector3(0.3, 0.2, 0.08), Color("e23030"))
		m.caixa(t.translated_local(Vector3(x, 0.55, -1.93)), Vector3(0.3, 0.2, 0.08), Color("fff2b0"))
	for x: float in [-0.75, 0.75]:
		for z: float in [-1.2, 1.2]:
			m.cilindro(t * Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(x + 0.12, 0.34, z)), 0.34, 0.34, 0.24, Color("23242c"), 9)
	m.instancia(self)


func buraco(s: float, desvio: float, raio := 0.75, atalho: Atalho = null) -> void:
	var t := _onde(s, desvio, atalho)
	buracos.append({"pos": t.origin, "raio": raio, "s": s, "desvio": desvio, "atalho": atalho})
	var m := Malha.new()
	for i in 9:
		var a := TAU * i / 9.0
		var b := TAU * (i + 1) / 9.0
		var ra := raio * (1.0 + 0.16 * sin(i * 2.7))
		var rb := raio * (1.0 + 0.16 * sin((i + 1) % 9 * 2.7))
		var pa := Vector3(cos(a), 0, sin(a))
		var pb := Vector3(cos(b), 0, sin(b))
		m.tri(t * Vector3(0, 0.03, 0), t * (pa * ra * 0.8 + Vector3.UP * 0.03), t * (pb * rb * 0.8 + Vector3.UP * 0.03), Color("23202a"))
		m.quad(t * (pa * ra * 0.8 + Vector3.UP * 0.03), t * (pa * ra * 1.15 + Vector3.UP * 0.025), t * (pb * rb * 1.15 + Vector3.UP * 0.025), t * (pb * rb * 0.8 + Vector3.UP * 0.03), Color("e0a23c"))
	m.instancia(self, false)


## Cachorro que atravessa a rua de um lado para o outro.
func cachorro(s: float, vai: float, fase: float, cor: Color) -> void:
	var no := Node3D.new()
	add_child(no)
	var m := Malha.new()
	m.caixa(Transform3D(Basis.IDENTITY, Vector3(0, 0.28, 0)), Vector3(0.28, 0.3, 0.72), cor)
	m.caixa(Transform3D(Basis.IDENTITY, Vector3(0, 0.5, -0.46)), Vector3(0.26, 0.27, 0.28), cor.lightened(0.1))
	m.caixa(Transform3D(Basis.IDENTITY, Vector3(0, 0.52, -0.66)), Vector3(0.14, 0.13, 0.18), Color("3a2a20"))
	for x: float in [-0.1, 0.1]:
		m.caixa(Transform3D(Basis.IDENTITY, Vector3(x, 0.76, -0.42)), Vector3(0.08, 0.13, 0.06), cor.darkened(0.3), 0.5)
		for z: float in [-0.27, 0.27]:
			m.caixa(Transform3D(Basis.IDENTITY, Vector3(x, 0, z)), Vector3(0.08, 0.3, 0.09), cor.darkened(0.15))
	m.caixa(Transform3D(Basis(Vector3.RIGHT, 0.7), Vector3(0, 0.5, 0.36)), Vector3(0.07, 0.3, 0.07), cor)
	m.instancia(no)
	bichos.append({"s": s, "raio": 0.4, "desvio": 0.0, "atalho": null, "vai": vai, "fase": fase, "no": no})


func lugar_bicho(b: Dictionary, t: float) -> Vector3:
	var x := _passeio(b, t).x
	return _onde(b.s, x, b.atalho).origin


## (desvio, sentido). Anda, para um pouco na calcada e volta.
func _passeio(b: Dictionary, t: float) -> Vector2:
	var meia := tracado.largura_em(b.s) * 0.5 + 1.3
	var x := fposmod(t / b.vai + b.fase, 2.0)
	var ida := x < 1.0
	var u := clampf(fposmod(x, 1.0) * 1.35, 0.0, 1.0)
	return Vector2(lerpf(-meia, meia, u if ida else 1.0 - u), (1.0 if ida else -1.0) * (1.0 if u < 1.0 else 0.0))


func _process(_dt: float) -> void:
	for b in bichos:
		var q := _passeio(b, relogio)
		var t := _onde(b.s, q.x, null)
		if q.y != 0.0:
			b.no.basis = Basis(Vector3.UP, tracado.rumo_em(b.s) - q.y * PI / 2)
			t.origin.y += absf(sin(relogio * 11.0)) * 0.12
		b.no.position = t.origin


func portico(s: float, cor: Color) -> void:
	var t := tracado.transformar(s)
	var l := tracado.largura_em(s) * 0.5 + 1.0
	var m := Malha.new()
	for x: float in [-l, l]:
		m.caixa(t.translated_local(Vector3(x, 0, 0)), Vector3(0.35, 5.0, 0.35), cor.darkened(0.2))
	m.caixa(t.translated_local(Vector3(0, 4.2, 0)), Vector3(l * 2, 0.9, 0.3), cor)
	for i in int(l * 2):
		if i % 2 == 0:
			m.caixa(t.translated_local(Vector3(-l + 0.5 + i, 4.2, 0.17)), Vector3(1.0, 0.45, 0.06), Color("fff8e7"))
	m.instancia(self)


## Casas, arvores e postes dos dois lados, em uma ou mais fileiras.
func vizinhanca(semente: int, fileiras := 1) -> void:
	var sorte := RandomNumberGenerator.new()
	sorte.seed = semente
	var m := Malha.new()
	var fios := Malha.new()
	var s := 6.0
	var quantas := 0
	var ocupado: Array[Vector3] = []  # x, z, raio
	var ultimo := {}
	while s < tracado.comprimento - 10.0:
		for l: float in [-1.0, 1.0]:
			for f in fileiras:
				var tam := Vector3(sorte.randf_range(5, 8), sorte.randf_range(3.2, 7.5) + f * 2.0, sorte.randf_range(6, 9))
				var onde := s + sorte.randf_range(-3, 3)
				var t := tracado.transformar(onde)
				var reto := Transform3D(Basis(Vector3.UP, tracado.rumo_em(onde)), t.origin)
				reto.origin += reto.basis.x * l * (tracado.largura_em(s) * 0.5 + CALCADA + 1.5 + tam.x * 0.5 + f * 13.0)
				if not _livre(reto.origin, tam.x * 0.5 + 2.2, ocupado):
					continue
				ocupado.append(Vector3(reto.origin.x, reto.origin.z, tam.x * 0.5))
				if sorte.randf() < 0.7:
					_casa(m, reto, tam, paredes[sorte.randi() % paredes.size()], l, sorte)
				else:
					_arvore(m, reto, sorte.randf_range(0.8, 1.4))
		if quantas % 3 == 0:
			var l2 := 1.0 if (quantas / 3) % 2 == 0 else -1.0
			var tp := tracado.transformar(s + 6.0)
			var p := Transform3D(Basis(Vector3.UP, tracado.rumo_em(s)), tp.origin + tp.basis.x * l2 * (tracado.largura_em(s) * 0.5 + CALCADA - 0.35))
			if not _aberto(p.origin, int(s + 6.0)):
				_poste(m, p, l2)
				var ponta := p * Vector3(-l2 * 0.5, 5.9, 0)
				if ultimo.has("p") and ultimo.p.distance_to(ponta) < 50.0:
					_fio(fios, ultimo.p, ponta)
				ultimo.p = ponta
		quantas += 1
		s += 9.5
		if quantas % 5 == 0:
			_soltar(m, fios)
			m = Malha.new()
			fios = Malha.new()
	_soltar(m, fios)


func _soltar(m: Malha, fios: Malha) -> void:
	if not m.vazia():
		m.instancia(self)
	if not fios.vazia():
		fios.instancia(self, false)


func _fio(m: Malha, a: Vector3, b: Vector3) -> void:
	var antes := a
	for i in range(1, 7):
		var u := i / 6.0
		var p := a.lerp(b, u) + Vector3.DOWN * 4.0 * u * (1.0 - u)
		var e := Vector3.UP * 0.04
		m.quad(antes, antes + e, p + e, p, Color("33343d"))
		m.quad(p, p + e, antes + e, antes, Color("33343d"))
		antes = p


## Nenhuma casa em cima da rua, de um atalho ou de outra casa.
func _livre(p: Vector3, folga: float, ocupado: Array[Vector3] = []) -> bool:
	for i in range(0, tracado.pontos.size(), 3):
		var q := tracado.pontos[i]
		if Vector2(q.x - p.x, q.z - p.z).length() < folga + tracado.larguras[i] * 0.5 + 1.0:
			return false
	for a in atalhos:
		for i in range(0, a.linha.pontos.size(), 2):
			var q := a.linha.pontos[i]
			if Vector2(q.x - p.x, q.z - p.z).length() < folga + a.linha.larguras[i] * 0.5:
				return false
	for o in ocupado:
		if Vector2(o.x - p.x, o.y - p.z).length() < folga + o.z - 1.8:
			return false
	return true


func _casa(m: Malha, t: Transform3D, tam: Vector3, cor: Color, lado: float, sorte: RandomNumberGenerator) -> void:
	m.caixa(t.translated_local(Vector3(0, -5, 0)), tam + Vector3(0, 5, 0), cor)
	var frente := -lado * (tam.x * 0.5)
	if sorte.randf() < 0.35:
		# Laje com caixa-d'agua
		m.caixa(t.translated_local(Vector3(0, tam.y, 0)), Vector3(tam.x + 0.4, 0.25, tam.z + 0.4), Color("b9b2a6"))
		m.cilindro(t.translated_local(Vector3(0.6, tam.y + 0.25, 1.0)), 0.6, 0.75, 1.0, Color("2f7fd0"), 9)
	else:
		m.caixa(t.translated_local(Vector3(0, tam.y, 0)), Vector3(tam.x + 0.6, 1.5, tam.z + 0.6), Color("b5512f"), 0.35)
	m.caixa(t.translated_local(Vector3(frente, 0, 1.2)), Vector3(0.16, 2.3, 1.1), Color("5a3a2a"))
	m.caixa(t.translated_local(Vector3(frente, 0, 0)), Vector3(0.1, 0.7, tam.z), cor.darkened(0.25))
	var y := 1.2
	while y < tam.y - 1.0:
		m.caixa(t.translated_local(Vector3(frente, y, -1.3)), Vector3(0.16, 1.1, 1.3), Color("bfe3ef"))
		y += 2.8


func _arvore(m: Malha, t: Transform3D, e: float) -> void:
	m.cilindro(t.translated_local(Vector3(0, -3, 0)), 0.3 * e, 0.2 * e, 3.0 + 2.4 * e, Color("7a5230"), 6)
	m.cilindro(t.translated_local(Vector3(0, 2.0 * e, 0)), 1.0 * e, 2.0 * e, 1.3 * e, Color("4f9a4a"), 7)
	m.cilindro(t.translated_local(Vector3(0, 3.3 * e, 0)), 2.0 * e, 0.7 * e, 1.8 * e, Color("63b055"), 7)


func _poste(m: Malha, t: Transform3D, lado: float) -> void:
	m.cilindro(t.translated_local(Vector3(0, -0.5, 0)), 0.13, 0.09, 6.5, Color("8d8f98"), 6)
	m.caixa(t.translated_local(Vector3(-lado * 0.7, 5.8, 0)), Vector3(1.4, 0.12, 0.18), Color("6d6f78"))


## Varal atravessado acima de um atalho, com roupas.
func varal(a: Atalho, s: float) -> void:
	var t := a.linha.transformar(s)
	var l := a.linha.largura_em(s) * 0.5 + 0.3
	var m := Malha.new()
	for x: float in [-l, l]:
		m.caixa(t.translated_local(Vector3(x, 0, 0)), Vector3(0.1, 3.0, 0.1), Color("7a5230"))
	m.caixa(t.translated_local(Vector3(0, 2.9, 0)), Vector3(l * 2, 0.03, 0.03), Color("eeeeee"))
	var cores := [Color("ffffff"), Color("e23d5b"), Color("3fa7e0"), Color("ffd23f")]
	for i in int(l * 2 / 0.7):
		m.caixa(t.translated_local(Vector3(-l + 0.5 + i * 0.7, 2.15, 0)), Vector3(0.5, 0.75, 0.04), cores[i % 4])
	m.instancia(self)


## Bandeirinhas de um lado ao outro da rua.
func bandeirinhas(s: float) -> void:
	var t := tracado.transformar(s)
	var l := tracado.largura_em(s) * 0.5 + CALCADA
	var m := Malha.new()
	var cores := [Color("ffd23f"), Color("3fa7e0"), Color("e23d5b"), Color("4fbf67")]
	for i in int(l * 2 / 0.55):
		var x := -l + i * 0.55
		var y := 5.2 - 1.0 * (1.0 - (x / l) * (x / l))
		var a := t * Vector3(x, y, 0)
		var b := t * Vector3(x + 0.45, y, 0)
		var c := t * Vector3(x + 0.22, y - 0.55, 0)
		m.tri(a, b, c, cores[i % 4])
		m.tri(a, c, b, cores[i % 4])
	m.instancia(self, false)

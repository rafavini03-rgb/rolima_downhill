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
var bichos: Array[Dictionary] = []  # tambem {tipo, sobra, vai: segundos por travessia, fase, no}
## Pedacos de chao diferente: {s, m, desvio, largura, piso, atalho}. Poca, lama, areia.
var manchas: Array[Dictionary] = []
## Tempo da corrida. Os bichos dependem so dele, e por isso sao iguais para todos.
var relogio := 0.0
var metro_largada := 12.0
var metro_chegada := 100.0

## Molha a pista: as rodas seguram menos e aparecem pocas.
var chuva := false
## A noite as lampadas e janelas ficam acesas.
var noite := false
var piso_rua: StringName = &"asfalto"
## liso, pedras ou terra. So aparencia.
var desenho_rua := "liso"
var cor_faixa := Color("f3d36b")
## mureta, metal ou cerca.
var borda := "mureta"
var fios_na_rua := true

var cor_rua := Color("5b5d6b")
var cor_rua_2 := Color("63667a")
var cor_calcada := Color("c9b79c")
var cor_mureta := Color("e8dcc4")
var cor_mato := Color("7fb04a")
var paredes := [Color("e8734a"), Color("f2c14e"), Color("5fb3b3"), Color("d95d72"), Color("8cc26f"), Color("6f8fd9"), Color("f1e3c6")]


func _init(com_chuva := false) -> void:
	chuva = com_chuva
	_descrever()
	_construir_rua()
	for a in atalhos:
		_construir_atalho(a)
	_construir_terreno()
	_enfeitar()
	if chuva:
		_empocar()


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
		var visto := Malha.new()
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
			_desenhar_rua(visto, a, b, la, lb, i)
			# Faixa tracejada no meio: ajuda a sentir a velocidade
			if cor_faixa.a > 0.0 and i % 8 < 3:
				visto.quad(a * Vector3(-0.09, 0.015, 0), b * Vector3(-0.09, 0.015, 0), b * Vector3(0.09, 0.015, 0), a * Vector3(0.09, 0.015, 0), cor_faixa)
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
				_murar(mureta, barreira, a2, b2, a.basis.x * l, b.basis.x * l, cor_mureta if (i / 4) % 2 == 0 else cor_mureta.darkened(0.08), 0.75, l, borda)
		rua.colisao(self, Carrinho.CAMADA_CHAO, piso_rua)
		calcada.colisao(self, Carrinho.CAMADA_CHAO, &"calcada")
		if desenho_rua == "liso":
			visto.juntar(rua)
		visto.juntar(calcada)
		visto.instancia(self, false)
		mureta.instancia(self)
		barreira.colisao(self, Carrinho.CAMADA_PAREDE)
		ini = fim


## Pedras do calcamento ou sulcos da terra. O asfalto e a propria rua.
func _desenhar_rua(m: Malha, a: Transform3D, b: Transform3D, la: float, lb: float, i: int) -> void:
	if desenho_rua == "liso":
		return
	var n := 8 if desenho_rua == "pedras" else 6
	var claro := cor_rua if (i / 6) % 2 == 0 else cor_rua_2
	for meio in 2:
		if desenho_rua != "pedras" and meio == 1:
			break
		var p := a if meio == 0 else a.interpolate_with(b, 0.5)
		var q := b if desenho_rua != "pedras" else (a.interpolate_with(b, 0.5) if meio == 0 else b)
		for k in n:
			var x0 := -la + 2.0 * la * k / n
			var x1 := -la + 2.0 * la * (k + 1) / n
			var y0 := x0 * lb / la
			var y1 := x1 * lb / la
			var tom := sin(k * 12.9898 + (i * 2 + meio) * 78.233) * 43758.5453
			tom -= floorf(tom)
			var cor := claro.lightened(tom * 0.16) if tom > 0.4 else claro.darkened(0.12 * (1.0 - tom))
			if desenho_rua == "terra":
				# Trilhos mais claros onde as rodas passam
				cor = claro.lightened(0.1 + tom * 0.04) if k == 1 or k == 4 else claro.darkened(tom * 0.07)
			m.quad(p * Vector3(x0, 0, 0), q * Vector3(y0, 0, 0), q * Vector3(y1, 0, 0), p * Vector3(x1, 0, 0), cor)


func _murar(mureta: Malha, barreira: Malha, a: Vector3, b: Vector3, fora_a: Vector3, fora_b: Vector3, cor: Color, altura: float, l: float, tipo := "mureta") -> void:
	_faixa(barreira, a - Vector3.UP, b - Vector3.UP, b + Vector3.UP * 5, a + Vector3.UP * 5, Color.WHITE, l)
	if tipo != "mureta":
		_cercar(mureta, a, b, fora_a, fora_b, l, tipo)
		return
	var alto := Vector3.UP * altura
	fora_a *= 0.3
	fora_b *= 0.3
	_faixa(mureta, a, b, b + alto, a + alto, cor, l)
	_faixa(mureta, a + alto, b + alto, b + alto + fora_b, a + alto + fora_a, cor.lightened(0.2), l)
	_faixa(mureta, a + alto + fora_a, b + alto + fora_b, b + fora_b - Vector3.UP * 3, a + fora_a - Vector3.UP * 3, cor.darkened(0.15), l)


## Guard-rail de metal ou cerca de madeira, com o barranco por fora.
func _cercar(m: Malha, a: Vector3, b: Vector3, fora_a: Vector3, fora_b: Vector3, l: float, tipo: String) -> void:
	_faixa(m, a, b, b + fora_b * 0.8 - Vector3.UP * 3, a + fora_a * 0.8 - Vector3.UP * 3, cor_mato.darkened(0.15), l)
	var par := int(floorf(absf(a.x * 3.0 + a.z * 5.0))) % 2 == 0
	if tipo == "metal":
		var y0 := Vector3.UP * 0.42
		var y1 := Vector3.UP * 0.6
		var y2 := Vector3.UP * 0.78
		var d0 := fora_a * 0.07
		var d1 := fora_b * 0.07
		var c := Color("c4cad4")
		_faixa(m, a + y0, b + y0, b + y1 + d1, a + y1 + d0, c, l)
		_faixa(m, a + y1 + d0, b + y1 + d1, b + y2, a + y2, c.lightened(0.25), l)
		_faixa(m, a + y2 + d0, b + y2 + d1, b + y0 + d1, a + y0 + d0, c.darkened(0.3), l)
		if par:
			m.caixa(Transform3D(Basis.IDENTITY, a + d0 * 1.5 - Vector3.UP * 0.3), Vector3(0.1, 1.0, 0.1), c.darkened(0.35))
			m.caixa(Transform3D(Basis.IDENTITY, a + Vector3.UP * 0.55), Vector3(0.09, 0.1, 0.09), Color("ff8a2a"))
	else:
		var c := Color("b98a58") if borda == "cerca" else Color("f1ebdd")
		for y: float in [0.35, 0.75]:
			var u := Vector3.UP * y
			var g := Vector3.UP * 0.13
			_faixa(m, a + u, b + u, b + u + g, a + u + g, c, l)
			_faixa(m, a + u + g + fora_a * 0.05, b + u + g + fora_b * 0.05, b + u + fora_b * 0.05, a + u + fora_a * 0.05, c.darkened(0.2), l)
		if par:
			m.caixa(Transform3D(Basis.IDENTITY, a + fora_a * 0.06 - Vector3.UP * 0.4), Vector3(0.14, 1.45, 0.14), c.darkened(0.12))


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
	var cores: Array = {&"terra": [Color("b9a184"), Color("c98a5e")], &"areia": [Color("ecd49c"), Color("d9b77a")], &"madeira": [Color("b98a58"), Color("8f6238")],
		&"pedras": [Color("a59c94"), Color("e6cfa4")]}.get(a.piso, [Color("b3a797"), Color("9fc3d6")])
	var claro: Color = cores[0]
	var escuro := claro.darkened(0.16 if a.piso == &"madeira" else 0.1)
	var muro: Color = cores[1]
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
				visto.quad(Vector3(q1.x, meio, q1.z), Vector3(q1.x, baixo, q1.z), Vector3(q2.x, baixo, q2.z), Vector3(q2.x, meio, q2.z), Color("857a6b"))
		else:
			visto.quad(p0, p1, p2, p3, claro if (i if a.piso == &"madeira" else i / 2) % 2 == 0 else escuro)
		if not solto:
			continue
		for l: float in [-1.0, 1.0]:
			var e0 := x * Vector3(l * m, 0, 0)
			var e1 := y * Vector3(l * m, 0, 0)
			var q := _na_rua((e0 + e1) * 0.5, a.entra + i if i < t.pontos.size() / 2 else a.sai - (t.pontos.size() - i))
			if absf(q.y) < tracado.largura_em(q.x) * 0.5 + CALCADA - 0.1:
				continue
			_murar(mureta, barreira, e0, e1, x.basis.x * l, y.basis.x * l, muro if (i / 3) % 2 == 0 else muro.darkened(0.07), 1.0, l, "cerca" if a.piso in [&"madeira", &"areia"] else "mureta")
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
## Altura do mato: a da rua mais perto, com morros por cima. A pista pode mudar.
func _altura_mato(_x: float, _z: float, rua: float, morro: float) -> float:
	return rua + morro


func _cor_do_mato(_p: Vector3) -> Color:
	return cor_mato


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
			alturas[iz * (nx + 1) + ix] = _altura_mato(x, z, soma / pesos - 1.7, ruido.get_noise_2d(x, z) * 22.0 * longe)
	_mato = {"alturas": alturas, "nx": nx, "nz": nz, "canto": caixa.position, "celula": CELULA}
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
					var base := _cor_do_mato(p[0])
					var cor := base.lightened(tom) if tom > 0.0 else base.darkened(-tom)
					m.tri(p[0], p[1], p[2], cor)
					m.tri(p[0], p[2], p[3], cor.darkened(0.03))
			if not m.vazia():
				m.instancia(self, false)


var _mato := {}


## Desce t ate o mato, para bicho, moita e milho nao ficarem no ar longe da rua.
func no_mato(t: Transform3D) -> Transform3D:
	var x: float = (t.origin.x - _mato.canto.x) / _mato.celula
	var z: float = (t.origin.z - _mato.canto.z) / _mato.celula
	var ix := clampi(int(x), 0, _mato.nx - 1)
	var iz := clampi(int(z), 0, _mato.nz - 1)
	var h: PackedFloat32Array = _mato.alturas
	var n: int = _mato.nx + 1
	var y := lerpf(lerpf(h[iz * n + ix], h[iz * n + ix + 1], x - ix), lerpf(h[(iz + 1) * n + ix], h[(iz + 1) * n + ix + 1], x - ix), z - iz)
	if not is_nan(y):
		t.origin.y = y - 0.05
	return t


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


## Obstaculo com modelo pronto. Os tipos estao em Modelos.OBSTACULOS.
func objeto(tipo: String, s: float, desvio: float, atalho: Atalho = null, giro := 0.0) -> void:
	var d: Array = Modelos.OBSTACULOS[tipo]
	var t := obstaculo(s, desvio, d[0], d[1], atalho)
	var m := Malha.new()
	Modelos.obstaculo(m, tipo, t * Transform3D(Basis(Vector3.UP, giro), Vector3.ZERO))
	m.instancia(self)


## Varios de uma vez: [[tipo, metro, desvio], ...].
func objetos(lista: Array, atalho: Atalho = null) -> void:
	for o: Array in lista:
		var s: float = o[1] if atalho == null else o[1] * atalho.linha.comprimento
		objeto(o[0], s, o[2], atalho, s * 1.7)


func pneus(s: float, desvio: float, atalho: Atalho = null) -> void:
	objeto("pneus", s, desvio, atalho)


## Carro parado junto da guia.
func carro(s: float, lado: float, cor: Color, tipo := "sedan") -> void:
	var desvio := lado * (tracado.largura_em(s) * 0.5 - 1.05)
	for d: float in [-1.25, 0.0, 1.25]:
		obstaculo(s + d, desvio, 0.85, 1.6)
	var m := Malha.new()
	Modelos.carro(m, tipo, _onde(s, desvio, null), cor)
	m.instancia(self)


## Mancha oval no chao, que muda o piso para quem passa por cima.
func mancha(s: float, desvio: float, largura: float, m: float, piso: StringName, atalho: Atalho = null) -> void:
	manchas.append({"s": s, "m": m, "desvio": desvio, "largura": largura, "piso": piso, "atalho": atalho})
	var cores: Array = {&"poca": [Color("6f9fc4"), Color("a9d3e8")], &"lama": [Color("5f3f28"), Color("7a5334")], &"areia": [Color("ecd49c"), Color("f6e3b4")]}[piso]
	var v := Malha.new()
	var n := maxi(int(m), 4)
	for camada in 2:
		var e := 1.0 if camada == 0 else 0.68
		var h := 0.022 + camada * 0.012
		for i in n:
			var p: Array[Vector3] = []
			for par: Vector2 in [Vector2(i, -1), Vector2(i + 1, -1), Vector2(i + 1, 1), Vector2(i, 1)]:
				var u := par.x / n * 2.0 - 1.0
				var torto := 1.0 + 0.16 * sin(par.x * 2.3 + par.y * 1.7 + s)
				var t := _onde(s + u * m * 0.5 * e, desvio + par.y * largura * 0.5 * e * sqrt(maxf(1.0 - u * u, 0.0)) * torto, atalho)
				p.append(t.origin + t.basis.y * h)
			v.quad(p[0], p[1], p[2], p[3], cores[camada])
	v.instancia(self, false)


func _empocar() -> void:
	var sorte := RandomNumberGenerator.new()
	sorte.seed = 77
	var s := 60.0
	while s < metro_chegada - 20.0:
		var meia := tracado.largura_em(s) * 0.5 - 1.2
		mancha(s, sorte.randf_range(-meia, meia), sorte.randf_range(1.8, 3.0), sorte.randf_range(3.0, 6.0), &"poca")
		s += sorte.randf_range(45.0, 95.0)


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


const BICHOS := {
	"cachorro": {"raio": 0.55, "sobra": 0.72}, "gato": {"raio": 0.4, "sobra": 0.8}, "galinha": {"raio": 0.35, "sobra": 0.86},
	"vaca": {"raio": 1.0, "sobra": 0.45}, "capivara": {"raio": 0.6, "sobra": 0.65}, "caranguejo": {"raio": 0.4, "sobra": 0.86},
}


func cachorro(s: float, vai: float, fase: float, cor: Color) -> void:
	bicho("cachorro", s, vai, fase, cor)


## Bicho que atravessa a rua de um lado para o outro.
func bicho(tipo: String, s: float, vai: float, fase: float, cor: Color) -> void:
	var no := Node3D.new()
	add_child(no)
	var m := Malha.new()
	Modelos.bicho(m, tipo, cor)
	m.instancia(no)
	bichos.append({"tipo": tipo, "s": s, "raio": BICHOS[tipo].raio, "sobra": BICHOS[tipo].sobra, "desvio": 0.0, "atalho": null, "vai": vai, "fase": fase, "no": no})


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
			# Caranguejo anda de lado
			b.no.basis = Basis(Vector3.UP, tracado.rumo_em(b.s) - (0.0 if b.tipo == "caranguejo" else q.y * PI / 2))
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


## Enche os dois lados da rua, em uma ou mais fileiras. O que entra em cada lugar vem de _lote().
func vizinhanca(semente: int, fileiras := 1) -> void:
	var sorte := RandomNumberGenerator.new()
	sorte.seed = semente
	var m := Malha.new()
	var fios := Malha.new()
	var luz := Malha.new()
	luz.acesa = true
	var s := 6.0
	var quantas := 0
	var ocupado: Array[Vector3] = []  # x, z, raio
	for v in reservados:
		ocupado.append(v)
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
				# A frente de tudo olha para a rua, que fica no lado -l
				_lote(m, luz if noite else null, reto, tam, -l, f, sorte)
		if quantas % 3 == 0:
			var l2 := 1.0 if (quantas / 3) % 2 == 0 else -1.0
			var tp := tracado.transformar(s + 6.0)
			var p := Transform3D(Basis(Vector3.UP, tracado.rumo_em(s)), tp.origin + tp.basis.x * l2 * (tracado.largura_em(s) * 0.5 + CALCADA - 0.35))
			if not _aberto(p.origin, int(s + 6.0)):
				_beira(m, luz if noite else null, p, l2, sorte)
				var ponta := p * Vector3(-l2 * 0.5, 5.9, 0)
				if fios_na_rua and ultimo.has("p") and ultimo.p.distance_to(ponta) < 50.0:
					_fio(fios, ultimo.p, ponta)
				ultimo.p = ponta
		quantas += 1
		s += 9.5
		if quantas % 5 == 0:
			_soltar(m, fios, luz)
			m = Malha.new()
			fios = Malha.new()
			luz = Malha.new()
			luz.acesa = true
	_soltar(m, fios, luz)


## Lugares que as casas nao podem ocupar: x, z, raio.
var reservados: Array[Vector3] = []


## Uma construcao grande em lugar escolhido, fora da rua. faz recebe (Malha, Transform3D, lado da rua).
func marco(s: float, lado: float, longe: float, raio: float, faz: Callable) -> void:
	var t := tracado.transformar(s)
	var r := Transform3D(Basis(Vector3.UP, tracado.rumo_em(s)), t.origin)
	r.origin += r.basis.x * lado * (tracado.largura_em(s) * 0.5 + CALCADA + longe)
	if not _livre(r.origin, raio, reservados):
		push_warning("marco sem lugar no metro %d" % s)
		return
	reservados.append(Vector3(r.origin.x, r.origin.z, raio))
	var m := Malha.new()
	faz.call(m, r, -lado)
	m.instancia(self)


## O que vai em cada terreno ao lado da rua. rua: -1 ou 1, o lado de X em que ela esta.
func _lote(m: Malha, luz: Malha, t: Transform3D, tam: Vector3, rua: float, _fileira: int, s: RandomNumberGenerator) -> void:
	var x := s.randf()
	if x < 0.66:
		Modelos.casa(m, t, tam, paredes[s.randi() % paredes.size()], rua, s, luz)
	elif x < 0.72:
		Modelos.boteco(m, t, tam, paredes[s.randi() % paredes.size()], rua, s)
	else:
		Modelos.planta(m, ["arvore", "ipe", "bananeira"][s.randi() % 3], no_mato(t), s.randf_range(0.8, 1.3))


## O que se repete na beira da calcada.
func _beira(m: Malha, luz: Malha, t: Transform3D, lado: float, _s: RandomNumberGenerator) -> void:
	Modelos.poste(m, t, lado, luz)


func _soltar(m: Malha, fios: Malha, luz: Malha) -> void:
	if not luz.vazia():
		luz.instancia(self, false)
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
	m.acesa = noite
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

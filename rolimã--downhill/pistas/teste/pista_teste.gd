class_name PistaTeste
extends Pista
## Pista de teste da fisica: um exemplo de cada situacao, em cerca de um minuto.

## Por onde o piloto automatico passa para desviar dos pneus e pegar a rampa.
const LINHA := [
	{"de": 100.0, "ate": 126.0, "desvio": 0.4},
	{"de": 380.0, "ate": 402.0, "desvio": 1.6},
	{"de": 530.0, "ate": 543.0, "desvio": -0.6},
	{"de": 545.0, "ate": 559.0, "desvio": 0.6},
	{"de": 561.0, "ate": 575.0, "desvio": -0.6},
]


func _descrever() -> void:
	tracado = Tracado.new([
		{"m": 70, "desce": 13, "largura": 9},                 # embalo
		{"m": 55, "curva": 50, "desce": 13},                  # curva aberta
		{"m": 30, "desce": 14},
		{"m": 40, "curva": -62, "desce": 12},                 # S
		{"m": 14, "desce": 12},
		{"m": 40, "curva": 62, "desce": 12},
		{"m": 75, "desce": 15, "largura": 8},                 # reta com lombadas
		{"m": 32, "curva": -125, "desce": 8, "largura": 10},  # cotovelo
		{"m": 60, "desce": 17},                               # descida forte e rampa
		{"m": 60, "desce": 11, "largura": 9},
		{"m": 48, "curva": 80, "desce": 12},                  # curva longa
		{"m": 60, "desce": 14, "largura": 6},                 # trecho estreito com pneus
		{"m": 26, "curva": 70, "desce": 9, "largura": 8},     # curva fechada
		{"m": 26, "curva": -70, "desce": 9},
		{"m": 90, "desce": 18, "largura": 9},                 # descida final, para velocidade maxima
		{"m": 60, "curva": -35, "desce": 14, "largura": 9},
		{"m": 50, "desce": 6, "largura": 10},
		{"m": 45, "desce": 0, "largura": 12},
	], [
		{"s": 268, "m": 3.0, "h": 0.16},                      # lombadas
		{"s": 292, "m": 3.0, "h": 0.16},
		{"s": 470, "m": 4.0, "h": -0.22},                     # valeta
		{"s": 735, "m": 14.0, "h": 0.9},                      # morrinho que tira do chao
	])
	metro_chegada = 850.0


func _enfeitar() -> void:
	rampa(395, 1.6, 3.4, 6.0, 0.95)
	for p: Vector2 in [Vector2(120, -2.2), Vector2(222, 2.0), Vector2(425, -2.4), Vector2(540, 1.5), Vector2(556, -1.5), Vector2(572, 1.5), Vector2(700, -2.2), Vector2(800, 2.6)]:
		_pneus(p.x, p.y)
	_portico(metro_largada + 2.0, Color("2f9e6e"))
	_portico(metro_chegada, Color("e8b02e"))
	var sorte := RandomNumberGenerator.new()
	sorte.seed = 32
	var paredes := [Color("e8734a"), Color("f2c14e"), Color("5fb3b3"), Color("d95d72"), Color("8cc26f"), Color("6f8fd9"), Color("f1e3c6")]
	var m := Malha.new()
	var s := 6.0
	var quantas := 0
	while s < tracado.comprimento - 10.0:
		for l: float in [-1.0, 1.0]:
			var fora := tracado.largura_em(s) * 0.5 + CALCADA
			var tam := Vector3(sorte.randf_range(5, 8), sorte.randf_range(3.2, 7.5), sorte.randf_range(6, 9))
			var t := tracado.transformar(s + sorte.randf_range(-3, 3))
			var reto := Transform3D(Basis(Vector3.UP, tracado.rumo_em(s)), t.origin)
			reto.origin += reto.basis.x * l * (fora + 1.5 + tam.x * 0.5)
			if not _livre(reto.origin, tam.x * 0.5 + 2.2):
				continue
			if sorte.randf() < 0.62:
				_casa(m, reto, tam, paredes[sorte.randi() % paredes.size()], l)
			else:
				_arvore(m, reto, sorte.randf_range(0.8, 1.4))
		if quantas % 3 == 0:
			var l2 := 1.0 if (quantas / 3) % 2 == 0 else -1.0
			var tp := tracado.transformar(s + 6.0)
			_poste(m, Transform3D(Basis(Vector3.UP, tracado.rumo_em(s)), tp.origin + tp.basis.x * l2 * (tracado.largura_em(s) * 0.5 + CALCADA - 0.35)), l2)
		quantas += 1
		s += 11.0
		if quantas % 5 == 0:
			m.instancia(self)
			m = Malha.new()
	if not m.vazia():
		m.instancia(self)


## Nenhuma casa em cima de outro trecho da rua.
func _livre(p: Vector3, folga: float) -> bool:
	for i in range(0, tracado.pontos.size(), 3):
		var q := tracado.pontos[i]
		if Vector2(q.x - p.x, q.z - p.z).length() < folga + tracado.larguras[i] * 0.5 + 1.0:
			return false
	return true


func _casa(m: Malha, t: Transform3D, tam: Vector3, cor: Color, lado: float) -> void:
	var base := t.translated_local(Vector3(0, -4, 0))
	m.caixa(base, tam + Vector3(0, 4, 0), cor)
	m.caixa(t.translated_local(Vector3(0, tam.y, 0)), Vector3(tam.x + 0.6, 1.5, tam.z + 0.6), Color("b5512f"), 0.35)
	var frente := -lado * (tam.x * 0.5)
	m.caixa(t.translated_local(Vector3(frente, 0, 1.2)), Vector3(0.16, 2.3, 1.1), Color("5a3a2a"))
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


func _pneus(s: float, desvio: float) -> void:
	var t := obstaculo(s, desvio, 0.5, 1.2)
	var m := Malha.new()
	for i in 3:
		m.cilindro(t.translated_local(Vector3(0, 0.38 * i, 0)), 0.5, 0.5, 0.33, Color("2c2d36") if i != 1 else Color("f4f1e8"), 10)
	m.instancia(self)


func _portico(s: float, cor: Color) -> void:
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

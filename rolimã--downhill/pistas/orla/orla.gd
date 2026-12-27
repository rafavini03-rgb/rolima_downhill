class_name Orla
extends Pista
## Orla: comeca no alto do morro e termina na beira do mar. A areia freia.

func _descrever() -> void:
	cor_rua = Color("5f6272")
	cor_rua_2 = Color("686c7e")
	cor_calcada = Color("d9c9a6")
	cor_mureta = Color("fbf6ea")
	cor_mato = Color("8fbf5a")
	paredes = [Color("ff8a5c"), Color("ffd05c"), Color("5cc8c0"), Color("ff7f9e"), Color("a5d86a"), Color("7fa8f0"), Color("fbf3e0")]
	tracado = Tracado.de_trechos([
		{"m": 60, "desce": 14, "largura": 9.5},
		{"m": 30, "curva": -60, "desce": 12, "largura": 9},
		{"m": 40, "desce": 15, "largura": 7.5},
		{"m": 44, "curva": 125, "desce": 9, "largura": 10},
		{"m": 40, "desce": 15, "largura": 8},
		{"m": 34, "curva": -65, "desce": 12},
		{"m": 60, "curva": 15, "desce": 17, "largura": 8.5},
		# Volta do escadao
		{"m": 26, "curva": 64, "desce": 11, "largura": 9},
		{"m": 40, "desce": 14, "largura": 8},
		{"m": 48, "curva": -128, "desce": 9, "largura": 10},
		{"m": 40, "desce": 14, "largura": 8},
		{"m": 26, "curva": 64, "desce": 11, "largura": 9},
		{"m": 65, "curva": -15, "desce": 18, "largura": 9},
		{"m": 30, "curva": 60, "desce": 11},
		{"m": 30, "curva": -60, "desce": 11},
		{"m": 50, "desce": 14, "largura": 6.5},
		# Volta da passarela
		{"m": 26, "curva": -66, "desce": 10, "largura": 9.5},
		{"m": 34, "desce": 12, "largura": 8.5},
		{"m": 44, "curva": 132, "desce": 8, "largura": 10},
		{"m": 34, "desce": 12, "largura": 8.5},
		{"m": 26, "curva": -66, "desce": 10},
		{"m": 70, "desce": 15, "largura": 9},
		# Avenida da praia, com o mar a direita
		{"m": 50, "curva": -80, "desce": 10, "largura": 11},
		{"m": 60, "curva": 15, "desce": 9, "largura": 10},
		{"m": 26, "curva": -58, "desce": 9, "largura": 10},
		{"m": 32, "desce": 10, "largura": 9},
		{"m": 44, "curva": 116, "desce": 8, "largura": 10},
		{"m": 32, "desce": 10, "largura": 9},
		{"m": 26, "curva": -58, "desce": 9, "largura": 10},
		{"m": 90, "curva": -20, "desce": 9, "largura": 11},
		{"m": 60, "desce": 4, "largura": 12},
		{"m": 50, "desce": 0, "largura": 14},
	], [
		{"s": 115, "m": 3.0, "h": 0.15},
		{"s": 275, "m": 15.0, "h": 0.85},
		{"s": 520, "m": 16.0, "h": 0.9},
		{"s": 640, "m": 4.0, "h": -0.2},
		{"s": 850, "m": 14.0, "h": 0.7},
		{"s": 1050, "m": 3.0, "h": 0.15},
	])
	metro_chegada = tracado.comprimento - 100.0
	abrir_atalho("Escadão do Morro", 293, 507, 3.6, &"escada")
	abrir_atalho("Passarela", 672, 853, 3.4, &"madeira")
	abrir_atalho("Pé na Areia", 1000, 1172, 4.2, &"areia")


func _enfeitar() -> void:
	portico(metro_largada + 3.0, Color("ff7a4a"))
	portico(metro_chegada, Color("e8b02e"))
	for s: float in [50, 160, 330, 560]:
		bandeirinhas(s)
	rampa(545, -2.0, 3.2, 6.0, 0.9)
	rampa(885, 2.0, 3.2, 6.0, 0.8)
	carro(100, 1, Color("ffd05c"), "fusca")
	carro(205, -1, Color("3f74c9"), "perua")
	carro(355, 1, Color("e2483d"), "fusca")
	carro(440, -1, Color("4fa36b"), "caminhonete")
	carro(620, 1, Color("d9d5cc"), "fusca")
	carro(740, -1, Color("e06a3a"), "perua")
	carro(980, -1, Color("3f74c9"))
	carro(1160, -1, Color("c23b3b"), "fusca")
	carro(1220, -1, Color("ffd05c"), "caminhonete")
	objetos([["lixo", 75, -2.4], ["moto", 150, 2.6], ["caixotes", 240, 2.0], ["vaso", 420, 2.8], ["cone", 575, -2.0], ["cone", 582, 2.0], ["moto", 660, -1.4], ["barril", 770, 3.0],
		["guarda_sol", 965, 3.6], ["guarda_sol", 1010, -3.2], ["barco", 1050, 0.6], ["guarda_sol", 1100, 3.2], ["hidrante", 1130, -3.4], ["guarda_sol", 1185, 2.6], ["barco", 1240, -0.6]])
	objetos([["vaso", 0.45, -1.0], ["lixo", 0.68, 1.0]], atalhos[0])
	objetos([["guarda_sol", 0.5, 1.2]], atalhos[2])
	# Areia que o vento trouxe para a avenida
	for a: Array in [[948, 2.6, 3.4, 9.0], [995, -2.2, 3.2, 8.0], [1032, 2.4, 3.6, 10.0], [1080, -1.6, 4.0, 9.0], [1118, 1.4, 3.4, 8.0], [1172, -2.4, 3.8, 10.0], [1208, 2.2, 3.6, 9.0], [1262, 0.8, 4.2, 9.0]]:
		mancha(a[0], a[1], a[2], a[3], &"areia")
	for b: Vector2 in [Vector2(132, 1.0), Vector2(225, -1.6), Vector2(300, 1.8), Vector2(400, -1.4), Vector2(600, -1.4), Vector2(700, 1.6), Vector2(805, -1.8), Vector2(870, -1.8)]:
		buraco(b.x, b.y)
	bicho("cachorro", 250, 3.4, 0.2, Color("d99a4e"))
	bicho("gato", 590, 3.2, 0.7, Color("e6e0d6"))
	for i in 5:
		bicho("caranguejo", 975.0 + i * 62.0, 4.0 + i * 0.3, i * 0.37, Color("e2563a"))
	_mar()
	vizinhanca(2024, 2)


var _costa := Transform3D.IDENTITY


## A costa e uma linha reta que passa no meio do fim da pista. X aponta para o mar.
func _achar_costa() -> void:
	var a := tracado.ponto_em(920)
	var b := tracado.ponto_em(tracado.comprimento - 30.0)
	var vai := Vector3(b.x - a.x, 0, b.z - a.z).normalized()
	_costa = Transform3D(Basis(vai.cross(Vector3.UP), Vector3.UP, -vai), Vector3(a.x, b.y - 1.2, a.z))


## Quantos metros o lugar esta para o lado do mar.
func _para_o_mar(x: float, z: float) -> float:
	if _costa == Transform3D.IDENTITY:
		_achar_costa()
	return (_costa.affine_inverse() * Vector3(x, 0, z)).x


func _altura_mato(x: float, z: float, rua: float, morro: float) -> float:
	var w := _para_o_mar(x, z)
	return lerpf(rua + morro * (1.0 - smoothstep(-20.0, 10.0, w)), _costa.origin.y - 2.0, smoothstep(18.0, 66.0, w))


func _cor_do_mato(p: Vector3) -> Color:
	return Color("ecd49c") if _para_o_mar(p.x, p.z) > -40.0 else cor_mato


## O mar comeca depois da areia e vai ate sumir na neblina.
func _mar() -> void:
	var m := Malha.new()
	for i in 11:
		var de := 60.0 if i == 0 else 24.0 + i * 38.0
		var ate := 62.0 + i * 38.0
		var cor := Color("3aa9c2").lerp(Color("236fa8"), i / 10.0)
		m.quad(_costa * Vector3(de, 0, 500), _costa * Vector3(de, 0, -900), _costa * Vector3(ate, 0, -900), _costa * Vector3(ate, 0, 500), cor)
		m.quad(_costa * Vector3(ate, 0, 500), _costa * Vector3(ate, 0, -900), _costa * Vector3(de, 0, -900), _costa * Vector3(de, 0, 500), cor)
		if i < 4:
			# Ondinhas brancas
			for k in 40:
				var p := _costa * Transform3D(Basis.IDENTITY, Vector3(66.0 + i * 13.0, 0.08, 300.0 - k * 26.0 + i * 9.0))
				m.quad(p * Vector3(0, 0, 0), p * Vector3(1.0, 0, -1), p * Vector3(1.0, 0, -13), p * Vector3(0, 0, -14), Color.WHITE)
				m.quad(p * Vector3(0, 0, -14), p * Vector3(1.0, 0, -13), p * Vector3(1.0, 0, -1), p * Vector3(0, 0, 0), Color.WHITE)
	m.instancia(self, false)


func _lote(m: Malha, luz: Malha, t: Transform3D, tam: Vector3, rua: float, fileira: int, s: RandomNumberGenerator) -> void:
	var baixo := t.origin.y < tracado.ponto_em(930).y + 2.0
	if not baixo:
		super(m, luz, t, tam, rua, fileira, s)
		return
	# rua < 0 quer dizer que o lote esta a direita: e a praia
	if rua < 0.0:
		var x := s.randf()
		if fileira == 0 and x < 0.2:
			Modelos.quiosque(m, t, rua)
		else:
			for i in 2:
				var p := t * Transform3D(Basis(Vector3.UP, s.randf() * TAU), Vector3(s.randf_range(-2, 2), 0, i * 4.0 - 2.0))
				p = no_mato(p)
				if s.randf() < 0.6:
					Modelos.planta(m, "coqueiro", p, s.randf_range(0.9, 1.3))
				else:
					Modelos.obstaculo(m, "guarda_sol" if s.randf() < 0.8 else "barco", p)
	elif s.randf() < 0.75:
		tam.y = s.randf_range(9, 20) + fileira * 6.0
		Modelos.predio(m, t, tam, paredes[s.randi() % paredes.size()], rua)
	else:
		Modelos.planta(m, "coqueiro", t, 1.2)


func _beira(m: Malha, luz: Malha, t: Transform3D, lado: float, s: RandomNumberGenerator) -> void:
	if t.origin.y < tracado.ponto_em(930).y + 2.0:
		Modelos.planta(m, "coqueiro", no_mato(t), s.randf_range(0.85, 1.1))
	else:
		super(m, luz, t, lado, s)

class_name Centro
extends Pista
## Centro Historico: paralelepipedo, casaroes, esquinas retas, igreja e becos.

func _descrever() -> void:
	piso_rua = &"paralelepipedo"
	desenho_rua = "pedras"
	cor_faixa = Color.TRANSPARENT
	cor_rua = Color("8b8580")
	cor_rua_2 = Color("938c84")
	cor_calcada = Color("cfc1a8")
	cor_mureta = Color("f3ead6")
	cor_mato = Color("88a65a")
	fios_na_rua = false
	paredes = [Color("f2c14e"), Color("ef8a62"), Color("7fc0c4"), Color("f0a6b4"), Color("a8d08d"), Color("fbf3e0"), Color("8fa9e0"), Color("e8735a")]
	tracado = Tracado.de_trechos([
		{"m": 60, "desce": 11, "largura": 10},
		{"m": 24, "curva": 80, "desce": 9, "largura": 11},
		{"m": 48, "desce": 13, "largura": 8},
		{"m": 24, "curva": -80, "desce": 9, "largura": 11},
		{"m": 55, "curva": 15, "desce": 14, "largura": 8},
		# Volta do quarteirao. O beco passa reto.
		{"m": 24, "curva": -85, "desce": 9, "largura": 11},
		{"m": 42, "desce": 12, "largura": 8},
		{"m": 24, "curva": 85, "desce": 9, "largura": 11},
		{"m": 50, "desce": 13, "largura": 8},
		{"m": 24, "curva": 85, "desce": 9, "largura": 11},
		{"m": 42, "desce": 12, "largura": 8},
		{"m": 24, "curva": -85, "desce": 9, "largura": 11},
		{"m": 60, "curva": -20, "desce": 16, "largura": 8.5},
		{"m": 60, "desce": 7, "largura": 15},                    # largo da matriz
		{"m": 30, "curva": 95, "desce": 9, "largura": 10},
		{"m": 60, "curva": 20, "desce": 15, "largura": 7},
		{"m": 34, "curva": -120, "desce": 8, "largura": 10},
		{"m": 60, "desce": 15, "largura": 8},
		{"m": 26, "curva": 45, "desce": 11},
		{"m": 26, "curva": -45, "desce": 11},
		# Escadaria do Rosario
		{"m": 26, "curva": 70, "desce": 10, "largura": 9},
		{"m": 40, "desce": 13, "largura": 8},
		{"m": 44, "curva": -140, "desce": 9, "largura": 10},
		{"m": 40, "desce": 13, "largura": 8},
		{"m": 26, "curva": 70, "desce": 10, "largura": 9},
		{"m": 75, "curva": 25, "desce": 17, "largura": 8.5},
		{"m": 24, "curva": -80, "desce": 9, "largura": 11},
		{"m": 40, "desce": 14, "largura": 6.5},
		{"m": 24, "curva": 80, "desce": 9, "largura": 11},
		{"m": 95, "desce": 15, "largura": 10},
		{"m": 60, "desce": 5, "largura": 12},
		{"m": 50, "desce": 0, "largura": 14},
	], [
		{"s": 110, "m": 4.0, "h": -0.2},
		{"s": 190, "m": 3.0, "h": 0.15},
		{"s": 470, "m": 14.0, "h": 0.7},
		{"s": 700, "m": 4.0, "h": -0.2},
		{"s": 770, "m": 3.0, "h": 0.15},
		{"s": 1040, "m": 15.0, "h": 0.85},
		{"s": 1210, "m": 3.0, "h": 0.15},
	])
	metro_chegada = tracado.comprimento - 100.0
	abrir_atalho("Beco do Mercado", 203, 449, 3.4, &"pedras")
	abrir_atalho("Escadaria do Rosário", 818, 985, 3.8, &"escada")


func _enfeitar() -> void:
	portico(metro_largada + 3.0, Color("b03a3a"))
	portico(metro_chegada, Color("e8b02e"))
	for s: float in [45, 180, 505, 540, 650, 1050, 1200]:
		bandeirinhas(s)
	rampa(485, -1.8, 3.2, 6.0, 0.9)
	marco(545, -1, 12.0, 8.0, func(m: Malha, t: Transform3D, l: float) -> void: Modelos.igreja(m, t, l))
	carro(105, -1, Color("3f74c9"), "fusca")
	carro(270, 1, Color("d9d5cc"), "fusca")
	carro(350, -1, Color("4fa36b"), "perua")
	carro(620, 1, Color("c23b3b"), "fusca")
	carro(735, -1, Color("e2a02d"), "caminhonete")
	carro(880, 1, Color("8a5bb5"), "fusca")
	carro(1075, 1, Color("d9d5cc"))
	carro(1255, -1, Color("3f74c9"), "perua")
	# Feira no largo
	objetos([["caixotes", 515, 5.0], ["melancias", 522, 4.6], ["melancias", 540, -4.8], ["caixotes", 546, -5.2], ["caixotes", 558, 4.6]])
	objetos([["vaso", 80, 2.6], ["caixotes", 165, 2.0], ["barril", 230, -2.8], ["vaso", 318, 2.0], ["vaso", 325, -1.8], ["cavalete", 420, 1.6], ["barril", 670, -2.8],
		["lixo", 716, 2.0], ["vaso", 790, -2.0], ["vaso", 1152, 2.0], ["caixotes", 1180, -2.6], ["barril", 1235, 2.6]])
	objetos([["caixotes", 0.3, 0.9], ["barril", 0.5, -0.9], ["melancias", 0.7, 0.8]], atalhos[0])
	objetos([["vaso", 0.6, -1.2]], atalhos[1])
	varal(atalhos[0], atalhos[0].linha.comprimento * 0.4)
	varal(atalhos[0], atalhos[0].linha.comprimento * 0.62)
	for b: Vector2 in [Vector2(135, -1.2), Vector2(255, 1.0), Vector2(385, -1.4), Vector2(600, 1.2), Vector2(690, -1.0), Vector2(905, -1.4), Vector2(1025, 1.6), Vector2(1220, 0.6)]:
		buraco(b.x, b.y)
	bicho("gato", 215, 3.4, 0.4, Color("e6a24e"))
	bicho("cachorro", 590, 3.6, 0.9, Color("6b4a35"))
	bicho("gato", 760, 3.0, 0.1, Color("4a4550"))
	bicho("cachorro", 1100, 3.4, 0.7, Color("d99a4e"))
	vizinhanca(1500, 2)


func _lote(m: Malha, luz: Malha, t: Transform3D, tam: Vector3, rua: float, fileira: int, s: RandomNumberGenerator) -> void:
	if s.randf() < 0.9:
		tam.y = [3.6, 6.8, 6.8, 10.0][s.randi() % (3 if fileira == 0 else 4)]
		tam.z += 0.8
		Modelos.casarao(m, t, tam, paredes[s.randi() % paredes.size()], rua, s)
	else:
		Modelos.planta(m, "ipe" if s.randf() < 0.6 else "arvore", no_mato(t), s.randf_range(0.9, 1.2))


func _beira(m: Malha, luz: Malha, t: Transform3D, _lado: float, _s: RandomNumberGenerator) -> void:
	Modelos.lampiao(m, t, luz)

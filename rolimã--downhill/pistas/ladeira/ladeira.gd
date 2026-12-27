class_name Ladeira
extends Pista
## Ladeira do Bairro: casas coladas, carros parados, buracos, cachorros e tres atalhos.

func _descrever() -> void:
	tracado = Tracado.de_trechos([
		{"m": 60, "desce": 12, "largura": 10},
		{"m": 40, "curva": 35, "desce": 13, "largura": 9},
		{"m": 45, "curva": -55, "desce": 13},
		{"m": 35, "curva": 35, "desce": 12},
		# Volta grande para a esquerda. A escadaria corta reto.
		{"m": 26, "curva": -62, "desce": 11, "largura": 9},
		{"m": 38, "desce": 13, "largura": 8},
		{"m": 46, "curva": 124, "desce": 9, "largura": 9.5},
		{"m": 38, "desce": 13, "largura": 8},
		{"m": 26, "curva": -62, "desce": 11, "largura": 9},
		{"m": 70, "curva": 20, "desce": 15, "largura": 9},      # rampa
		{"m": 24, "curva": 80, "desce": 9, "largura": 9},       # esquina fechada
		{"m": 40, "desce": 14, "largura": 7},
		{"m": 34, "curva": -115, "desce": 8, "largura": 10},    # cotovelo
		{"m": 55, "curva": 25, "desce": 14, "largura": 8},
		# Volta para a direita. O quintal corta por dentro.
		{"m": 24, "curva": 55, "desce": 11, "largura": 8.5},
		{"m": 34, "desce": 13},
		{"m": 40, "curva": -110, "desce": 9, "largura": 9.5},
		{"m": 34, "desce": 13, "largura": 8},
		{"m": 24, "curva": 55, "desce": 11},
		{"m": 60, "curva": -30, "desce": 15, "largura": 6.5},   # rua estreita
		{"m": 28, "curva": 70, "desce": 11, "largura": 8.5},    # S rapido
		{"m": 28, "curva": -70, "desce": 11},
		{"m": 28, "curva": 60, "desce": 11},
		{"m": 80, "curva": -25, "desce": 17, "largura": 9},     # descida forte
		{"m": 50, "curva": -40, "desce": 13, "largura": 8},
		{"m": 40, "curva": 75, "desce": 9, "largura": 9},
		{"m": 50, "curva": -35, "desce": 15, "largura": 8.5},
		# Ultima volta, com a viela
		{"m": 26, "curva": -52, "desce": 10, "largura": 9.5},
		{"m": 30, "desce": 12, "largura": 9},
		{"m": 40, "curva": 104, "desce": 9, "largura": 10},
		{"m": 30, "desce": 12, "largura": 9},
		{"m": 26, "curva": -52, "desce": 10},
		{"m": 95, "curva": 18, "desce": 16, "largura": 10},
		{"m": 60, "desce": 5, "largura": 12},
		{"m": 50, "desce": 0, "largura": 13},
	], [
		{"s": 118, "m": 3.0, "h": 0.15},
		{"s": 392, "m": 14.0, "h": 0.7},
		{"s": 520, "m": 4.0, "h": -0.22},
		{"s": 588, "m": 3.0, "h": 0.15},
		{"s": 806, "m": 4.0, "h": -0.22},
		{"s": 1080, "m": 3.0, "h": 0.15},
		{"s": 925, "m": 16.0, "h": 0.9},
		{"s": 1290, "m": 4.0, "h": -0.2},
	])
	metro_chegada = 1345.0
	abrir_atalho("Escadaria", 176, 358, 3.6, &"escada")
	abrir_atalho("Quintal da Dona Cida", 573, 737, 3.4, &"terra")
	abrir_atalho("Viela", 1093, 1253, 3.2, &"asfalto")


func _enfeitar() -> void:
	portico(metro_largada + 3.0, Color("2f9e6e"))
	portico(metro_chegada, Color("e8b02e"))
	for s: float in [40, 95, 150, 440, 540, 850, 1000, 1290, 1325]:
		bandeirinhas(s)
	rampa(405, -2.0, 3.2, 6.0, 0.9)

	carro(76, 1, Color("3f74c9"), "fusca")
	carro(132, -1, Color("e2a02d"))
	carro(212, 1, Color("d9d5cc"), "perua")
	carro(300, -1, Color("c23b3b"), "fusca")
	carro(425, 1, Color("4fa36b"), "caminhao")
	carro(484, -1, Color("8a5bb5"))
	carro(560, 1, Color("e06a3a"), "perua")
	carro(654, -1, Color("3f74c9"))
	carro(722, 1, Color("d9d5cc"), "caminhonete")
	carro(885, -1, Color("e2a02d"), "fusca")
	carro(1010, 1, Color("4fa36b"), "perua")
	carro(1150, 1, Color("c23b3b"))
	carro(1205, -1, Color("3f74c9"), "caminhonete")
	carro(1310, 1, Color("8a5bb5"), "fusca")

	for b: Vector2 in [Vector2(108, -1.8), Vector2(160, 1.6), Vector2(225, -1.2), Vector2(318, 1.4), Vector2(380, 2.0), Vector2(462, 0.6), Vector2(550, -1.4), Vector2(700, 0.8), Vector2(775, -0.8), Vector2(792, 1.2), Vector2(905, 1.5), Vector2(970, -1.8), Vector2(1060, 1.0), Vector2(1135, -1.0), Vector2(1225, 1.2), Vector2(1275, -2.0)]:
		buraco(b.x, b.y)
	cachorro(255, 3.4, 0.2, Color("c98d4e"))
	cachorro(570, 3.0, 0.9, Color("6b4a35"))
	cachorro(865, 3.8, 0.5, Color("e6ddcc"))
	cachorro(1265, 3.2, 1.3, Color("c98d4e"))

	bicho("gato", 660, 3.6, 0.4, Color("4a4550"))
	objetos([["lixo", 500, 2.2], ["cavalete", 784, 2.2], ["pneus", 836, -2.4], ["caixotes", 1000, -2.4], ["moto", 1172, -2.8]])

	var escada := atalhos[0]
	objetos([["vaso", 0.5, -1.0], ["vaso", 0.7, 1.0]], escada)
	var quintal := atalhos[1]
	varal(quintal, quintal.linha.comprimento * 0.35)
	varal(quintal, quintal.linha.comprimento * 0.6)
	objetos([["barril", 0.45, 0.9]], quintal)
	buraco(quintal.linha.comprimento * 0.62, -0.6, 0.6, quintal)
	var viela := atalhos[2]
	objetos([["lixo", 0.42, 0.8], ["caixotes", 0.62, -0.8]], viela)
	vizinhanca(32, 2)

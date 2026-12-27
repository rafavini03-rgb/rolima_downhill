class_name Serra
extends Pista
## Serra: neblina, cotovelos com guard-rail, araucarias e tres picadas no mato.

func _descrever() -> void:
	cor_rua = Color("545a66")
	cor_rua_2 = Color("5d6472")
	cor_calcada = Color("8f9a63")
	cor_mato = Color("4f8a56")
	borda = "metal"
	fios_na_rua = false
	tracado = Tracado.de_trechos([
		{"m": 60, "desce": 12, "largura": 9.5},
		{"m": 40, "curva": 70, "desce": 10, "largura": 9},
		{"m": 45, "desce": 13, "largura": 8.5},
		{"m": 56, "curva": -140, "desce": 8, "largura": 10},    # cotovelo da trilha
		{"m": 60, "desce": 14, "largura": 8.5},
		{"m": 50, "curva": 140, "desce": 8, "largura": 10},
		{"m": 55, "desce": 14, "largura": 8.5},
		{"m": 60, "curva": -70, "desce": 12},
		{"m": 50, "desce": 16},                                 # mirante, com rampa
		{"m": 30, "curva": 55, "desce": 11, "largura": 8.5},
		{"m": 36, "curva": -110, "desce": 9, "largura": 9.5},
		{"m": 30, "curva": 55, "desce": 11},
		{"m": 75, "curva": 20, "desce": 17, "largura": 8.5},    # descida forte
		{"m": 26, "curva": -62, "desce": 10, "largura": 9},     # volta da ponte
		{"m": 38, "desce": 12, "largura": 8},
		{"m": 46, "curva": 124, "desce": 8, "largura": 9.5},
		{"m": 38, "desce": 12, "largura": 8},
		{"m": 26, "curva": -62, "desce": 10},
		{"m": 60, "curva": -25, "desce": 15, "largura": 7},     # garganta estreita
		{"m": 34, "curva": 75, "desce": 10, "largura": 9},      # volta da picada
		{"m": 42, "desce": 13, "largura": 8.5},
		{"m": 52, "curva": -150, "desce": 8, "largura": 10},
		{"m": 42, "desce": 13, "largura": 8.5},
		{"m": 34, "curva": 75, "desce": 10},
		{"m": 80, "curva": 30, "desce": 17, "largura": 8.5},
		{"m": 45, "curva": -60, "desce": 12},
		{"m": 45, "curva": 60, "desce": 12},
		{"m": 90, "desce": 15, "largura": 10},
		{"m": 60, "desce": 5, "largura": 12},
		{"m": 50, "desce": 0, "largura": 13},
	], [
		{"s": 335, "m": 4.0, "h": -0.2},
		{"s": 452, "m": 16.0, "h": 0.9},
		{"s": 610, "m": 14.0, "h": 0.7},
		{"s": 1130, "m": 14.0, "h": 0.8},
		{"s": 1290, "m": 3.0, "h": 0.15},
	])
	metro_chegada = tracado.comprimento - 100.0
	abrir_atalho("Trilha da Onça", 114, 236, 3.6, &"terra")
	abrir_atalho("Ponte de Corda", 655, 838, 3.4, &"madeira")
	abrir_atalho("Picada do Tropeiro", 898, 1108, 3.4, &"terra")


func _enfeitar() -> void:
	portico(metro_largada + 3.0, Color("3a7a9e"))
	portico(metro_chegada, Color("e8b02e"))
	rampa(425, 1.8, 3.2, 6.0, 0.9)
	carro(92, 1, Color("8a5bb5"), "perua")
	carro(290, -1, Color("e2a02d"), "caminhao")
	carro(380, 1, Color("3f74c9"), "fusca")
	carro(530, -1, Color("c23b3b"), "caminhonete")
	carro(690, 1, Color("d9d5cc"), "fusca")
	carro(870, -1, Color("4fa36b"))
	carro(1060, 1, Color("e06a3a"), "caminhao")
	carro(1200, -1, Color("3f74c9"), "perua")
	objetos([["pedra", 130, -2.8], ["pedra", 262, 2.4], ["tronco", 352, 1.8], ["pedra", 415, -2.6], ["tronco", 560, -1.8], ["cone", 640, 2.6], ["cone", 646, 2.0],
		["pedra", 742, 2.8], ["tronco", 860, 1.2], ["pedra", 985, -2.8], ["cone", 1120, -2.4], ["cone", 1127, -1.8], ["pedra", 1165, 2.4], ["tronco", 1245, -2.0]])
	objetos([["pedra", 0.5, -0.9]], atalhos[0])
	objetos([["tronco", 0.42, 0.7], ["pedra", 0.66, -0.9]], atalhos[2])
	for b: Vector2 in [Vector2(165, 1.6), Vector2(315, -1.4), Vector2(500, 1.2), Vector2(625, -1.8), Vector2(810, 1.4), Vector2(1015, 1.0), Vector2(1090, -1.6), Vector2(1270, 1.8)]:
		buraco(b.x, b.y)
	bicho("capivara", 345, 5.0, 0.3, Color("8a5f3c"))
	bicho("capivara", 880, 4.6, 1.1, Color("7a5234"))
	bicho("cachorro", 1225, 3.6, 0.6, Color("e6ddcc"))
	marco(470, 1, 5.0, 4.0, func(m: Malha, t: Transform3D, l: float) -> void: Modelos.chale(m, t, Vector3(6, 0, 7), Color("e8dcc4"), l))
	vizinhanca(11, 3)


func _lote(m: Malha, _luz: Malha, t: Transform3D, tam: Vector3, rua: float, fileira: int, s: RandomNumberGenerator) -> void:
	if fileira == 0 and s.randf() < 0.13:
		Modelos.chale(m, t, Vector3(tam.x, 0, tam.z), [Color("e8dcc4"), Color("d9a679"), Color("a8c4b8")][s.randi() % 3], rua)
		return
	for i in 3:
		var p := t * Transform3D(Basis(Vector3.UP, s.randf() * TAU), Vector3(s.randf_range(-2.4, 2.4), s.randf_range(-0.6, 0.1), (i - 1) * 3.0))
		var x := s.randf()
		Modelos.planta(m, "araucaria" if x < 0.35 else ("pinheiro" if x < 0.8 else ("pedra" if x < 0.9 else "arbusto")), no_mato(p), s.randf_range(0.85, 1.35))


## Setas de curva fechada e marcos de quilometro, no lugar dos postes.
func _beira(m: Malha, _luz: Malha, t: Transform3D, lado: float, _s: RandomNumberGenerator) -> void:
	m.caixa(t * Transform3D(Basis.IDENTITY, Vector3(0, -0.4, 0)), Vector3(0.09, 2.0, 0.09), Color("70737d"))
	m.caixa(t * Transform3D(Basis.IDENTITY, Vector3(0, 1.3, 0.04)), Vector3(0.95, 0.75, 0.06), Color("ffcf3f"))
	for i in 2:
		var x := -0.28 + i * 0.36
		for y: float in [-1.0, 1.0]:
			m.cano(t, Vector3(x * -lado, 1.68 + y * 0.24, 0.12), Vector3((x + 0.2) * -lado, 1.68, 0.12), 0.05, 0.05, Color("23242c"), 4)

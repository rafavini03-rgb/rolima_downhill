class_name Fazenda
extends Pista
## Fazenda: estrada de terra, lama, porteiras, vacas e galinhas.

func _descrever() -> void:
	piso_rua = &"terra_batida"
	desenho_rua = "terra"
	cor_faixa = Color.TRANSPARENT
	cor_rua = Color("b5794a")
	cor_rua_2 = Color("ad7244")
	cor_calcada = Color("9aae52")
	cor_mato = Color("8dbb4a")
	borda = "cerca"
	fios_na_rua = false
	tracado = Tracado.de_trechos([
		{"m": 65, "desce": 13, "largura": 10},
		{"m": 60, "curva": 60, "desce": 13, "largura": 9.5},
		{"m": 60, "curva": -75, "desce": 13},
		{"m": 50, "desce": 16, "largura": 8.5},
		# Volta do milharal
		{"m": 30, "curva": 66, "desce": 11, "largura": 9.5},
		{"m": 50, "desce": 13, "largura": 9},
		{"m": 60, "curva": -132, "desce": 9, "largura": 11},
		{"m": 50, "desce": 13, "largura": 9},
		{"m": 30, "curva": 66, "desce": 11, "largura": 9.5},
		{"m": 85, "curva": 30, "desce": 17, "largura": 9},
		{"m": 36, "curva": -100, "desce": 9, "largura": 10.5},
		{"m": 45, "desce": 14, "largura": 8},
		{"m": 40, "curva": 85, "desce": 10, "largura": 10},
		{"m": 60, "desce": 16, "largura": 7},
		# Volta do celeiro
		{"m": 28, "curva": -64, "desce": 11, "largura": 9.5},
		{"m": 42, "desce": 13, "largura": 9},
		{"m": 52, "curva": 128, "desce": 9, "largura": 11},
		{"m": 42, "desce": 13, "largura": 9},
		{"m": 28, "curva": -64, "desce": 11},
		{"m": 34, "curva": -50, "desce": 13, "largura": 8.5},
		{"m": 34, "curva": 70, "desce": 12},
		{"m": 34, "curva": -60, "desce": 12},
		{"m": 80, "curva": 25, "desce": 18, "largura": 9},
		{"m": 44, "curva": 70, "desce": 10, "largura": 10},
		{"m": 44, "curva": -55, "desce": 13, "largura": 9},
		{"m": 90, "desce": 15, "largura": 10},
		{"m": 60, "desce": 5, "largura": 12},
		{"m": 50, "desce": 0, "largura": 14},
	], [
		{"s": 95, "m": 12.0, "h": 0.5},
		{"s": 215, "m": 16.0, "h": 0.9},
		{"s": 480, "m": 14.0, "h": 0.7},
		{"s": 520, "m": 14.0, "h": 0.7},
		{"s": 655, "m": 4.0, "h": -0.22},
		{"s": 725, "m": 14.0, "h": 0.8},
		{"s": 1085, "m": 18.0, "h": 1.0},
		{"s": 1260, "m": 12.0, "h": 0.5},
	])
	metro_chegada = tracado.comprimento - 100.0
	abrir_atalho("Milharal", 225, 463, 3.6, &"terra")
	abrir_atalho("Celeiro", 737, 906, 3.6, &"madeira")


func _enfeitar() -> void:
	portico(metro_largada + 3.0, Color("a8562f"))
	portico(metro_chegada, Color("e8b02e"))
	for s: float in [190, 700, 1050]:
		_porteira(s)
	rampa(500, 1.8, 3.4, 6.0, 0.95)
	rampa(1105, -1.8, 3.4, 6.0, 0.95)
	marco(330, 1, 9.0, 7.5, func(m: Malha, t: Transform3D, l: float) -> void: Modelos.celeiro(m, t, l))
	marco(860, -1, 9.0, 7.5, func(m: Malha, t: Transform3D, l: float) -> void: Modelos.celeiro(m, t, l))
	marco(610, 1, 3.5, 2.0, func(m: Malha, t: Transform3D, _l: float) -> void: Modelos.trator(m, t))
	carro(145, 1, Color("d9d5cc"), "caminhonete")
	carro(400, -1, Color("3f74c9"), "caminhonete")
	carro(815, 1, Color("c23b3b"), "caminhonete")
	carro(1190, -1, Color("4fa36b"), "caminhonete")
	objetos([["feno", 82, -2.6], ["feno", 160, -2.2], ["leite", 204, 2.4], ["abobora", 250, -2.8], ["feno", 298, 2.6], ["feno", 372, -3.0], ["abobora", 440, 2.2], ["feno", 545, -3.6], ["leite", 582, 3.0],
		["tronco", 630, -1.8], ["feno", 690, -1.6], ["abobora", 780, 2.6], ["feno", 905, 2.8], ["abobora", 948, -2.0], ["tronco", 1000, 1.8], ["feno", 1065, -2.4], ["feno", 1145, 2.6], ["leite", 1215, 2.4], ["feno", 1240, -2.6]])
	objetos([["abobora", 0.42, 0.9], ["feno", 0.62, -0.9]], atalhos[0])
	objetos([["feno", 0.5, 0.9], ["leite", 0.66, -1.0]], atalhos[1])
	for a: Array in [[118, 0.8, 3.6, 8.0], [268, 1.4, 3.8, 9.0], [345, -0.8, 4.4, 8.0], [420, 0.4, 3.4, 7.0], [592, -1.6, 4.0, 8.0], [668, 1.6, 3.2, 8.0], [838, -1.6, 4.2, 9.0], [985, -1.4, 3.4, 8.0], [1032, 0.8, 3.6, 7.0], [1168, -0.6, 4.4, 9.0]]:
		mancha(a[0], a[1], a[2], a[3], &"lama")
	for i in 6:
		bicho("galinha", 175.0 + i * 185.0, 3.0 + i * 0.25, i * 0.41, [Color("fbf6ea"), Color("b5582f"), Color("e8b45a")][i % 3])
		bicho("galinha", 179.0 + i * 185.0, 3.3 + i * 0.2, i * 0.41 + 0.15, [Color("e8b45a"), Color("fbf6ea"), Color("b5582f")][i % 3])
	bicho("vaca", 310, 9.0, 0.3, Color("fbf6ea"))
	bicho("vaca", 925, 8.0, 1.2, Color("c98a5a"))
	vizinhanca(404, 2)


func _porteira(s: float) -> void:
	var t := tracado.transformar(s)
	var l := tracado.largura_em(s) * 0.5 + 0.6
	var m := Malha.new()
	for x: float in [-l, l]:
		m.caixa(t.translated_local(Vector3(x, 0, 0)), Vector3(0.3, 4.2, 0.3), Color("7a4a2c"))
		# Folhas abertas para fora
		for i in 4:
			m.caixa(t.translated_local(Vector3(x, 0.35 + i * 0.35, -1.3)), Vector3(0.08, 0.14, 2.4), Color("b98a58"))
	m.cano(t, Vector3(-l - 0.5, 4.2, 0), Vector3(l + 0.5, 4.2, 0), 0.2, 0.18, Color("8f5f34"), 7)
	m.caixa(t.translated_local(Vector3(0, 3.2, 0)), Vector3(2.6, 0.75, 0.12), Color("e8c98f"))
	m.bola(t.translated_local(Vector3(0, 3.58, 0.08)), Vector3(0.26, 0.2, 0.05), Color("7a4a2c"), 7, 5)
	m.instancia(self)


func _lote(m: Malha, _luz: Malha, t: Transform3D, tam: Vector3, rua: float, fileira: int, s: RandomNumberGenerator) -> void:
	var x := s.randf()
	if x < 0.42:
		for i in 4:
			for k in 2:
				Modelos.planta(m, "milho", no_mato(t * Transform3D(Basis.IDENTITY, Vector3(k * 4.2 - 2.1, 0, i * 1.6 - 2.4))), 1.0)
	elif x < 0.5 and fileira == 0:
		Modelos.casa(m, t, Vector3(tam.x, 3.4, tam.z), [Color("fbf6ea"), Color("f2c14e"), Color("8fc7d6")][s.randi() % 3], rua, s)
	elif x < 0.62:
		var b := Malha.new()
		Modelos.bicho(b, "vaca", Color("fbf6ea") if s.randf() < 0.5 else Color("c98a5a"))
		m.carimbar(b, no_mato(t) * Transform3D(Basis(Vector3.UP, s.randf() * TAU), Vector3.ZERO))
	else:
		Modelos.planta(m, ["arvore", "arbusto", "bananeira", "arvore"][s.randi() % 4], no_mato(t), s.randf_range(0.9, 1.5))


func _beira(m: Malha, _luz: Malha, t: Transform3D, _lado: float, s: RandomNumberGenerator) -> void:
	Modelos.planta(m, "arbusto" if s.randf() < 0.6 else "pedra", t.translated_local(Vector3(0, 0, 0)), 0.6)

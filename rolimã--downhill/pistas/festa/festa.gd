class_name Festa
extends Pista
## Festa Junina: noite de arraial, bandeirinhas acesas, barracas, baloes e fogueira.

func _descrever() -> void:
	noite = true
	cor_rua = Color("6b6580")
	cor_rua_2 = Color("746e8a")
	cor_calcada = Color("b08d78")
	cor_mureta = Color("caa27a")
	cor_mato = Color("4a7a56")
	cor_faixa = Color("ffd98a")
	paredes = [Color("d9643f"), Color("d9a83f"), Color("4a9a9a"), Color("b84a62"), Color("6fa858"), Color("5a74bd")]
	tracado = Tracado.de_trechos([
		{"m": 60, "desce": 12, "largura": 10},
		{"m": 45, "curva": -50, "desce": 13, "largura": 9},
		{"m": 45, "curva": 60, "desce": 13},
		# Volta do arraial
		{"m": 28, "curva": 64, "desce": 11, "largura": 9.5},
		{"m": 46, "desce": 12, "largura": 9},
		{"m": 52, "curva": -128, "desce": 8, "largura": 11},
		{"m": 46, "desce": 12, "largura": 9},
		{"m": 28, "curva": 64, "desce": 11},
		{"m": 70, "curva": -25, "desce": 17, "largura": 8.5},
		{"m": 30, "curva": -85, "desce": 9, "largura": 10},
		{"m": 50, "desce": 14, "largura": 7.5},
		{"m": 34, "curva": 110, "desce": 8, "largura": 10},
		{"m": 60, "desce": 8, "largura": 14},                    # patio da fogueira
		{"m": 60, "curva": -30, "desce": 16, "largura": 8.5},
		# Volta do forro
		{"m": 26, "curva": -66, "desce": 11, "largura": 9.5},
		{"m": 38, "desce": 13, "largura": 8.5},
		{"m": 46, "curva": 132, "desce": 9, "largura": 10},
		{"m": 38, "desce": 13, "largura": 8.5},
		{"m": 26, "curva": -66, "desce": 11},
		{"m": 30, "curva": 60, "desce": 12, "largura": 8.5},
		{"m": 32, "curva": -75, "desce": 11},
		{"m": 30, "curva": 60, "desce": 12},
		{"m": 80, "curva": 20, "desce": 18, "largura": 9},
		{"m": 40, "curva": 60, "desce": 10, "largura": 10},
		{"m": 50, "curva": -40, "desce": 14, "largura": 8.5},
		{"m": 95, "desce": 15, "largura": 10},
		{"m": 60, "desce": 5, "largura": 12},
		{"m": 50, "desce": 0, "largura": 14},
	], [
		{"s": 80, "m": 3.0, "h": 0.15},
		{"s": 400, "m": 16.0, "h": 0.9},
		{"s": 470, "m": 4.0, "h": -0.2},
		{"s": 655, "m": 14.0, "h": 0.8},
		{"s": 975, "m": 3.0, "h": 0.15},
		{"s": 1075, "m": 16.0, "h": 0.9},
		{"s": 1230, "m": 4.0, "h": -0.2},
	])
	metro_chegada = tracado.comprimento - 100.0
	abrir_atalho("Túnel da Quadrilha", 143, 357, 3.6, &"terra")
	abrir_atalho("Beco do Forró", 676, 858, 3.4, &"asfalto")


func _enfeitar() -> void:
	portico(metro_largada + 3.0, Color("d8432f"))
	portico(metro_chegada, Color("e8b02e"))
	var s := 30.0
	while s < metro_chegada:
		bandeirinhas(s)
		s += 24.0
	rampa(425, 1.8, 3.2, 6.0, 0.9)
	carro(110, -1, Color("3f74c9"), "fusca")
	carro(260, 1, Color("d9d5cc"), "perua")
	carro(385, -1, Color("c23b3b"), "caminhonete")
	carro(505, 1, Color("4fa36b"), "fusca")
	carro(745, -1, Color("e2a02d"), "perua")
	carro(1010, 1, Color("8a5bb5"), "fusca")
	carro(1150, -1, Color("3f74c9"), "caminhonete")
	objetos([["feno", 70, 2.8], ["caixotes", 130, 2.4], ["feno", 205, -2.6], ["barril", 285, 3.0], ["melancias", 330, -2.4], ["feno", 462, 3.8], ["barril", 488, -2.0],
		["fogueira", 578, 0.0], ["feno", 556, 4.4], ["feno", 600, -4.4], ["caixotes", 640, 2.2], ["barril", 710, 2.4], ["feno", 800, 2.8], ["melancias", 880, 2.2], ["feno", 925, -2.2],
		["caixotes", 1040, -2.6], ["barril", 1105, 2.6], ["feno", 1175, 2.4], ["feno", 1215, -2.4]])
	objetos([["feno", 0.45, 0.9], ["barril", 0.63, -1.0]], atalhos[0])
	objetos([["caixotes", 0.42, -0.8], ["melancias", 0.64, 0.8]], atalhos[1])
	for b: Vector2 in [Vector2(95, 1.4), Vector2(230, 1.0), Vector2(430, -2.0), Vector2(530, 1.2), Vector2(620, -1.4), Vector2(770, -1.2), Vector2(905, 0.8), Vector2(1060, 1.6), Vector2(1200, 0.8)]:
		buraco(b.x, b.y)
	bicho("cachorro", 170, 3.4, 0.3, Color("d99a4e"))
	bicho("galinha", 520, 3.0, 0.8, Color("fbf6ea"))
	bicho("cachorro", 840, 3.2, 0.1, Color("6b4a35"))
	bicho("galinha", 1130, 3.2, 0.5, Color("b5582f"))
	_fogo(578)
	_arcos_quadrilha()
	_baloes()
	marco(590, 1, 6.0, 2.5, func(m: Malha, t: Transform3D, _l: float) -> void: _mastro(m, t))
	vizinhanca(24, 2)


func _fogo(s: float) -> void:
	var t := tracado.transformar(s)
	var p := CPUParticles3D.new()
	p.amount = 34
	p.lifetime = 0.9
	p.position = t.origin + Vector3.UP * 0.9
	p.direction = Vector3.UP
	p.spread = 14.0
	p.gravity = Vector3(0, 3.0, 0)
	p.initial_velocity_min = 0.8
	p.initial_velocity_max = 2.2
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.45
	var c := Curve.new()
	c.add_point(Vector2(0, 1))
	c.add_point(Vector2(1, 0.1))
	p.scale_amount_curve = c
	var cores := Gradient.new()
	cores.set_color(0, Color("ffe27a"))
	cores.set_color(1, Color("e2361c"))
	p.color_ramp = cores
	var b := BoxMesh.new()
	b.size = Vector3.ONE * 0.4
	b.material = Malha.material_aceso()
	p.mesh = b
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(p)
	var l := OmniLight3D.new()
	l.position = t.origin + Vector3.UP * 2.0
	l.light_color = Color("ff9a4a")
	l.light_energy = 2.2
	l.omni_range = 17.0
	add_child(l)


## Arcos de flores do tunel da quadrilha.
func _arcos_quadrilha() -> void:
	var a := atalhos[0]
	var m := Malha.new()
	m.acesa = true
	var cores := [Color("ff6a8a"), Color("ffd84d"), Color("6fd0ff"), Color("8fe07a")]
	for i in 7:
		var t := a.linha.transformar(lerpf(a.solto_de + 6.0, a.solto_ate - 6.0, i / 6.0))
		for k in 9:
			var g := PI * k / 8.0
			m.bola(t.translated_local(Vector3(cos(g) * 1.95, 0.4 + sin(g) * 2.9, 0)), Vector3.ONE * 0.16, cores[(k + i) % 4], 5, 4)
	m.instancia(self, false)


## Baloes de papel no ceu. Sao so desenho: soltar balao de verdade e crime e causa incendio.
func _baloes() -> void:
	var s := RandomNumberGenerator.new()
	s.seed = 6
	var m := Malha.new()
	m.acesa = true
	for i in 16:
		var t := tracado.transformar(60.0 + i * 75.0)
		var p := Transform3D(Basis(Vector3.UP, s.randf() * TAU), t.origin + Vector3(s.randf_range(-45, 45), s.randf_range(22, 42), s.randf_range(-20, 20))).scaled_local(Vector3.ONE * s.randf_range(1.0, 1.8))
		var c: Color = [Color("ff8a4a"), Color("ffd05c"), Color("ff6a7a"), Color("7fd0f0")][i % 4]
		m.cilindro(p, 0.35, 1.0, 0.9, c, 6)
		m.cilindro(p.translated_local(Vector3(0, 0.9, 0)), 1.0, 0.0, 0.9, c.lightened(0.25), 6)
		m.cilindro(p.translated_local(Vector3(0, -0.2, 0)), 0.2, 0.25, 0.2, Color("fff6cf"), 6)
	m.instancia(self, false)


func _mastro(m: Malha, t: Transform3D) -> void:
	m.cano(t, Vector3(0, -1, 0), Vector3(0, 7.5, 0), 0.12, 0.08, Color("e8dcc4"), 7)
	for i in 10:
		m.cano(t, Vector3(0, i * 0.75, 0), Vector3(0, i * 0.75 + 0.36, 0), 0.135, 0.13, Color("e2483d"), 7)
	m.caixa(t * Transform3D(Basis(Vector3.BACK, PI / 4), Vector3(0, 7.4, 0)), Vector3(0.9, 0.9, 0.08), Color("ffd84d"))


func _lote(m: Malha, luz: Malha, t: Transform3D, tam: Vector3, rua: float, fileira: int, s: RandomNumberGenerator) -> void:
	var x := s.randf()
	if fileira == 0 and x < 0.45:
		for z: float in [-2.1, 2.1]:
			var frente := t.translated_local(Vector3(rua * (tam.x * 0.5 - 0.6), -0.1, z))
			Modelos.barraca(m, frente, [Color("d8432f"), Color("2f7fd0"), Color("3fa05a"), Color("e8a02e")][s.randi() % 4], rua, luz)
	elif x < 0.85:
		Modelos.casa(m, t, tam, paredes[s.randi() % paredes.size()], rua, s, luz)
	else:
		Modelos.planta(m, "arvore", no_mato(t), s.randf_range(0.9, 1.3))

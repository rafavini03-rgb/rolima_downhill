extends SceneTree
## Confere o tracado: trechos que se cruzam e portas dos atalhos. Grava uma planta vista de cima.
## godot --headless --path . --script res://testes/mapa.gd -- serra --pasta=C:/tmp

func _init() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	var id := "ladeira"
	for a in OS.get_cmdline_user_args():
		if CatalogoPistas.PISTAS.has(a):
			id = a
	var antes := Time.get_ticks_msec()
	var pista := CatalogoPistas.criar(id)
	print("%s montada em %d ms" % [id, Time.get_ticks_msec() - antes])
	var p := pista.tracado.pontos
	var falhas := 0
	for i in range(0, p.size(), 4):
		for j in range(i + 60, p.size(), 4):
			var d := Vector2(p[i].x - p[j].x, p[i].z - p[j].z).length()
			if d < (pista.tracado.larguras[i] + pista.tracado.larguras[j]) * 0.5 + 6.5:
				print("PERTO: metros %d e %d a %.1f m" % [i, j, d])
				falhas += 1
	var caixa := AABB(p[0], Vector3.ZERO)
	for q in p:
		caixa = caixa.expand(q)
	caixa = caixa.grow(12)
	var e := 900.0 / maxf(caixa.size.x, caixa.size.z)
	var img := Image.create(int(caixa.size.x * e), int(caixa.size.z * e), false, Image.FORMAT_RGB8)
	img.fill(Color("7fb04a"))
	var ponto := func(q: Vector3, r: float, c: Color) -> void:
		var x := Vector2(q.x - caixa.position.x, q.z - caixa.position.z) * e
		img.fill_rect(Rect2i(int(x.x - r * e), int(x.y - r * e), int(r * 2 * e) + 1, int(r * 2 * e) + 1), c)
	for i in p.size():
		ponto.call(p[i], pista.tracado.larguras[i] * 0.4, Color.RED if i % 100 == 0 else Color("44464f"))
	for o in pista.manchas:
		ponto.call(pista._onde(o.s, o.desvio, o.atalho).origin, o.largura * 0.5, Color("6fb0ff"))
	for a in pista.atalhos:
		for q in a.linha.pontos:
			ponto.call(q, 1.2, Color.ORANGE)
		print("%s: %d m, fora da rua de %d a %d, economiza %d m" % [a.nome, a.linha.comprimento, a.solto_de, a.solto_ate, a.economia()])
		# Fora das duas portas, o atalho nao pode encostar em nenhum trecho da rua
		for i in range(a.solto_de + 9, a.solto_ate - 8):
			for k in range(0, p.size(), 2):
				var q := a.linha.pontos[i]
				var folga := Vector2(p[k].x - q.x, p[k].z - q.z).length() - (pista.tracado.larguras[k] + a.linha.larguras[i]) * 0.5
				if folga < 2.0:
					print("CRUZA: %s, metro %d, a %.1f m da rua no metro %d" % [a.nome, i, folga, k])
					falhas += 1
					break
	for o in pista.obstaculos:
		ponto.call(o.pos, o.raio, Color.BLACK)
	for o in pista.buracos:
		ponto.call(o.pos, o.raio, Color.YELLOW)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--pasta="):
			img.save_png(a.trim_prefix("--pasta=") + "/planta_%s.png" % id)
	print("comprimento %d m, desce %d m. RESULTADO falhas=%d" % [pista.tracado.comprimento, p[0].y - p[-1].y, falhas])
	quit(falhas)

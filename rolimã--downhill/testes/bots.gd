extends SceneTree
## Corrida so de bots em uma dificuldade. Mede tempos, tombos, atalhos e vacuo.
## godot --headless --fixed-fps 60 --path . --script res://testes/bots.gd -- medio [serra] [--chuva] --dados=C:/tmp/vazia

func _init() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	var d := "medio"
	var id := "ladeira"
	for a in OS.get_cmdline_user_args():
		if PilotoAuto.DIFICULDADES.has(a):
			d = a
		if CatalogoPistas.PISTAS.has(a):
			id = a
	var chuva := OS.get_cmdline_user_args().has("--chuva")
	seed(11)
	var falhas := 0
	var tempos: Array[float] = []
	for volta in 2:
		var r := Corrida.new(CatalogoPistas.criar(id, chuva))
		root.add_child(r)
		var m := ModoBots.new()
		m.corrida = r
		m.dificuldade = d
		m.montar()
		var n := {"tombos": 0, "atalhos": 0, "vacuo": 0.0, "encontroes": 0}
		for p in r.pilotos:
			p.carrinho.tombou.connect(func() -> void:
				n.tombos += 1
				print("   %s tombou no metro %d%s" % [p.nome, p.carrinho.metro, " de " + p.carrinho.atalho.nome if p.carrinho.atalho else ""]))
		var em := {}
		while r.relogio < 170.0 and r.pilotos.any(func(p: Dictionary) -> bool: return p.fim < 0.0):
			await physics_frame
			for p in r.pilotos:
				n.vacuo += p.carrinho.vacuo / 60.0
				if p.carrinho.atalho != em.get(p.nome):
					em[p.nome] = p.carrinho.atalho
					if p.carrinho.atalho:
						n.atalhos += 1
		var texto := ""
		for p in r.ordem():
			texto += " %s %.1f" % [p.nome, p.fim]
			tempos.append(p.fim)
			if p.fim < 0.0:
				falhas += 1
				print("FALHA: %s parou no metro %d, a %.1f m/s" % [p.nome, p.carrinho.metro, p.carrinho.rapidez()])
		print(d, " ", id, texto, " ", n)
		r.queue_free()
		await process_frame
	tempos.sort()
	print("%s: melhor %.1f, meio %.1f, pior %.1f. RESULTADO falhas=%d" % [d, tempos[0], tempos[tempos.size() / 2], tempos[-1], falhas])
	quit(falhas)

extends SceneTree
## Desce a pista de teste sem tela e mede a fisica.
## godot --headless --fixed-fps 60 --path . --script res://testes/descida.gd
## Depois de um -- da para passar a ousadia, e rodar varias ao mesmo tempo: -- 0.7

func _init() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	var falhas := 0
	var pedidas := Array(OS.get_cmdline_user_args()).map(func(a: String) -> float: return a.to_float())
	for ousadia: float in (pedidas if pedidas else [0.7, 0.92, 1.1]):
		var r := Corrida.new(PistaTeste.new())
		root.add_child(r)
		var auto: Array = [null]
		var ler := func() -> Comando:
			var c: Comando = auto[0].ler()
			c.empurrar = r.relogio > -0.02
			return c
		# O carrinho so existe depois de entrar, e o piloto precisa dele
		var vazio := Comando.new()
		var p := r.entrar(load("res://carrinho/tabua.tres"), func() -> Comando: return vazio if auto[0] == null else ler.call(), Color.RED)
		var k: Carrinho = p.carrinho
		auto[0] = PilotoAuto.new(k)
		auto[0].ousadia = ousadia
		auto[0].desvios = PistaTeste.LINHA
		var n := {"bateu": 0, "tombou": 0, "raspou": 0, "pousou": 0}
		k.bateu.connect(func(f: float, _q: Vector3) -> void:
			n.bateu += 1
			print("   batida %.1f no metro %d" % [f, k.progresso]))
		k.tombou.connect(func() -> void: n.tombou += 1)
		k.raspou.connect(func() -> void: n.raspou += 1)
		k.pousou.connect(func(f: float) -> void:
			n.pousou += 1
			print("   pouso %.1f no metro %d" % [f, k.progresso]))
		var maxima := 0.0
		var marcas := ""
		var prox := 50
		var no_ar := 0.0
		while p.fim < 0.0 and r.relogio < 150.0:
			await physics_frame
			maxima = maxf(maxima, k.rapidez())
			if not k.no_chao():
				no_ar += 1.0 / 60.0
			if k.progresso > prox:
				marcas += " %d:%d" % [prox, k.rapidez() * 3.6]
				prox += 50
		print("ousadia %.2f tempo %.2f max %.0f km/h ar %.1fs chinelo %.0f%% pecas %d %s" % [ousadia, p.fim, maxima * 3.6, no_ar, 100 - k.desgaste * 100, k.pecas_perdidas, n])
		print("   km/h por metro:", marcas)
		if p.fim < 0.0:
			falhas += 1
		r.reiniciar()
		if k.progresso != r.pista.metro_largada or k.rapidez() > 0.0 or k.desgaste > 0.0:
			falhas += 1
			print("FALHA: reinicio")
		r.queue_free()
		await process_frame
	print("RESULTADO falhas=", falhas)
	quit(falhas)

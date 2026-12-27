extends SceneTree
## Desce uma pista sem tela e mede a fisica.
## godot --headless --fixed-fps 60 --path . --script res://testes/descida.gd -- 0.95 [--atalhos] [--teste] [serra] [--chuva]
## Cada numero e uma ousadia. --teste usa a pista de teste, --atalhos entra em todos.

func _init() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	var args := OS.get_cmdline_user_args()
	var falhas := 0
	var id := "ladeira"
	for a in args:
		if CatalogoPistas.PISTAS.has(a):
			id = a
	var pedidas := Array(args).filter(func(a: String) -> bool: return a.is_valid_float())
	for texto: String in (pedidas if pedidas else ["0.7", "0.95"]):
		var pista: Pista = PistaTeste.new() if args.has("--teste") else CatalogoPistas.criar(id, args.has("--chuva"))
		var r := Corrida.new(pista)
		root.add_child(r)
		var p := r.entrar("Piloto", CatalogoCarrinhos.dados("tabua"), {}, 0.0, false)
		var k: Carrinho = p.carrinho
		var auto := PilotoAuto.new(k, 1)
		auto.ousadia = texto.to_float()
		auto.forcar_atalhos(args.has("--atalhos"))
		p.ler = func() -> Comando: return auto.ler(r.relogio)
		if pedidas.size() < 2:
			for a in pista.atalhos:
				print("atalho %s: %d m, solto de %d a %d, economiza %d m, desce %.0f%%" % [a.nome, a.linha.comprimento, a.solto_de, a.solto_ate, a.economia(), 100.0 * (a.linha.pontos[0].y - a.linha.pontos[-1].y) / a.linha.comprimento])
		var n := {"tombou": 0, "raspou": 0, "tropecou": 0}
		k.bateu.connect(func(f: float, _q: Vector3) -> void: print("   batida %.1f no metro %d%s" % [f, k.metro, " de " + k.atalho.nome if k.atalho else ""]))
		k.tombou.connect(func() -> void: n.tombou += 1)
		k.raspou.connect(func() -> void: n.raspou += 1)
		k.tropecou.connect(func(_o: StringName) -> void: n.tropecou += 1)
		k.pousou.connect(func(f: float) -> void:
			if f > 6.0:
				print("   pouso %.1f no metro %d%s" % [f, k.metro, " de " + k.atalho.nome if k.atalho else ""]))
		var maxima := 0.0
		var marcas := ""
		var prox := 100
		var passou := {}
		while p.fim < 0.0 and r.relogio < 180.0:
			await physics_frame
			maxima = maxf(maxima, k.rapidez())
			if k.atalho:
				passou[k.atalho.nome] = true
			if k.progresso > prox:
				marcas += " %d:%d" % [prox, k.rapidez() * 3.6]
				prox += 100
		print(id, " ousadia %s tempo %.2f max %.0f km/h chinelo %.0f%% pecas %d %s atalhos %s" % [texto, p.fim, maxima * 3.6, 100 - k.desgaste * 100, k.pecas_perdidas, n, passou.keys()])
		print("   km/h por metro:", marcas)
		if p.fim < 0.0 or (args.has("--atalhos") and passou.size() < pista.atalhos.size()):
			falhas += 1
		r.reiniciar()
		if k.metro != pista.metro_largada or k.rapidez() > 0.0 or k.desgaste > 0.0 or k.atalho:
			falhas += 1
			print("FALHA: reinicio")
		r.queue_free()
		await process_frame
	print("RESULTADO falhas=", falhas)
	quit(falhas)

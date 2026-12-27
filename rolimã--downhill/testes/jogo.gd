extends SceneTree
## Joga pelas telas de verdade: corre, chega, ganha moedas, compra, bate recorde, pausa e reinicia.
## godot --headless --fixed-fps 60 --path . --script res://testes/jogo.gd -- --auto --dados=C:/tmp/vazia

var falhas := 0


func _init() -> void:
	_rodar.call_deferred()


func ver(ok: bool, oque: String) -> void:
	print("ok   " if ok else "FALHA ", oque)
	if not ok:
		falhas += 1


func _ate(faz: Callable, limite := 9000) -> bool:
	for i in limite:
		if faz.call():
			return true
		await physics_frame
	return false


func _rodar() -> void:
	var j: Node = load("res://principal.tscn").instantiate()
	root.add_child(j)
	await process_frame
	ver(j.menu.tela == "inicio", "abre no menu")
	ver(Progresso.moedas() == 0, "comeca sem moedas")
	j.menu.correr.emit("tempo", "")
	ver(await _ate(func() -> bool: return j.menu.tela == "resultado"), "contra o tempo chega ao resultado")
	var t1: float = j.jogador.fim
	ver(Progresso.recorde("ladeira") == t1, "recorde gravado: %.2f, medalha %d" % [t1, CatalogoPistas.medalha("ladeira", t1)])
	ver(Progresso.moedas() >= 20, "ganhou moedas: %d" % Progresso.moedas())
	ver(Progresso.ler_fantasma("ladeira").size() > 1000, "fantasma gravado")

	j.menu.recomecar.emit()
	ver(j.corrida.relogio < -2.9 and j.menu.tela == "", "reinicio na hora")
	await _ate(func() -> bool: return j.corrida.relogio > 10.0)
	var f: Fantasma = j.modo.fantasma
	ver(f.visible and f._carrinho.global_position.distance_to(j.jogador.carrinho.global_position) < 12.0, "fantasma corre perto de quem repete a descida")
	j._pausar()
	var r0: float = j.corrida.relogio
	for i in 20:
		await physics_frame
	ver(j.menu.tela == "pausa" and j.corrida.relogio == r0, "pausa para o relogio")
	j.menu.voltar()
	for i in 5:
		await physics_frame
	ver(j.corrida.relogio > r0, "continua depois da pausa")
	j.menu.sair_da_corrida.emit()
	ver(j.menu.tela == "inicio" and j.corrida.pilotos.size() == 1, "volta ao menu")

	Progresso.ganhar(2000)
	var antes := Progresso.moedas()
	ver(Oficina.comprar("rodas") and Progresso.moedas() == antes - 120, "compra rodas")
	ver(Oficina.pintar("rosa") and Progresso.cor() == "rosa", "pinta de rosa")
	ver(Oficina.meu_carrinho().puxada > CatalogoCarrinhos.dados("tabua").puxada, "peca muda o carrinho")
	Progresso._v = {}
	ver(Progresso.nivel("rodas") == 1 and Progresso.cor() == "rosa" and absf(Progresso.recorde("ladeira") - t1) < 0.01, "progresso volta do arquivo")
	ControleJogador.mudar_tecla("frear", KEY_A)
	ver(ControleJogador.teclas_de("frear")[0] == KEY_A and not ControleJogador.teclas_de("virar_esquerda").has(KEY_A), "troca de tecla sem repetir")
	Ajustes._v = {}
	ver(int(Ajustes.ler("teclas")["frear"]) == KEY_A, "ajustes voltam do arquivo")

	j.menu.correr.emit("bots", "facil")
	ver(j.corrida.pilotos.size() == 6, "seis na largada")
	ver(await _ate(func() -> bool: return j.menu.tela == "resultado"), "corrida contra bots chega ao resultado")
	j.menu.sair_da_corrida.emit()

	# Escolhas
	var tinha := Progresso.moedas()
	ver(not Progresso.tem_piloto("caramelo") and Progresso.usar_piloto("caramelo") and Progresso.moedas() == tinha - 500, "libera o vira-lata")
	ver(Progresso.usar_carro("caixote") and Oficina.minha_aparencia().carro == "caixote", "troca de rolima")
	Progresso._v.moedas = 0
	ver(not Progresso.usar_carro("tambor") and Progresso.carro() == "caixote", "sem moedas nao libera")
	for t: String in ["modos", "mapas", "copas", "pilotos", "rolimas", "diario", "oficina"]:
		j.menu.call(t)
		ver(j.menu.tela == t and root.gui_get_focus_owner() != null, "tela %s abre com foco" % t)

	# Mapa, chuva e cada modo pela tela
	Ajustes.mudar("pista", "festa")
	Ajustes.mudar("chuva", true)
	j.menu.correr.emit("latas", "")
	ver(await _ate(func() -> bool: return j.menu.tela == "resultado"), "latinhas chega ao resultado")
	ver(j.id_pista == "festa" and j.corrida.pista.chuva and j.modo.pontos > 10, "festa na chuva, %d de %d latinhas em %.0f s" % [j.modo.pontos, j.modo.latas.size(), j.modo.tempo])
	j.menu.correr.emit("eliminacao", "")
	ver(await _ate(func() -> bool: return j.menu.tela == "resultado"), "eliminacao chega ao resultado")
	var fora: int = j.corrida.pilotos.filter(func(p: Dictionary) -> bool: return p.fora >= 0.0).size()
	ver(fora >= 1, "sairam %d, jogador em %d" % [fora, j.corrida.posicao(j.jogador)])
	Ajustes.mudar("copa", "bairro")
	j.menu.sair_da_corrida.emit()
	for e: String in ["ladeira", "centro", "festa"]:
		j.menu.correr.emit("copa", "")
		await _ate(func() -> bool: return j.menu.tela == "")
		ver(await _ate(func() -> bool: return j.menu.tela == "resultado") and j.id_pista == e, "copa em " + e)
	ver(ModoCopa.atual.is_empty(), "copa termina, trofeu %d" % Progresso.trofeu("bairro"))
	j.menu.correr.emit("diario", "")
	ver(await _ate(func() -> bool: return j.menu.tela == "resultado"), "desafio do dia chega ao resultado")
	var dia := ModoDiario.hoje()
	ver(j.id_pista == dia.pista and Progresso.recorde("diario_" + dia.data) > 0.0 and ModoDiario.do_dia("2027-01-05") == ModoDiario.do_dia("2027-01-05"), "desafio: %s" % dia)
	await process_frame
	print("RESULTADO falhas=", falhas)
	quit(falhas)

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
	ver(Oficina.meu_carrinho().puxada > load("res://carrinho/tabua.tres").puxada, "peca muda o carrinho")
	Progresso._v = {}
	ver(Progresso.nivel("rodas") == 1 and Progresso.cor() == "rosa" and absf(Progresso.recorde("ladeira") - t1) < 0.01, "progresso volta do arquivo")
	ControleJogador.mudar_tecla("frear", KEY_A)
	ver(ControleJogador.teclas_de("frear")[0] == KEY_A and not ControleJogador.teclas_de("virar_esquerda").has(KEY_A), "troca de tecla sem repetir")
	Ajustes._v = {}
	ver(int(Ajustes.ler("teclas")["frear"]) == KEY_A, "ajustes voltam do arquivo")

	j.menu.correr.emit("bots", "facil")
	ver(j.corrida.pilotos.size() == 6, "seis na largada")
	ver(await _ate(func() -> bool: return j.menu.tela == "resultado"), "corrida contra bots chega ao resultado")
	await process_frame
	print("RESULTADO falhas=", falhas)
	quit(falhas)

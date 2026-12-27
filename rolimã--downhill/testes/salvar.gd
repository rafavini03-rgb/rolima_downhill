extends SceneTree
## Compra, fecha o jogo e confere em outra execucao se tudo voltou. Rode duas vezes com a mesma pasta.
## godot --headless --path . --script res://testes/salvar.gd -- comprar --dados=C:/tmp/vazia   e depois   -- conferir

var falhas := 0


func _init() -> void:
	_rodar.call_deferred()


func ver(ok: bool, oque: String) -> void:
	print("ok   " if ok else "FALHA ", oque)
	falhas += 0 if ok else 1


func _rodar() -> void:
	var j: Node = load("res://principal.tscn").instantiate()
	root.add_child(j)
	await process_frame
	if OS.get_cmdline_user_args().has("comprar"):
		Progresso.ganhar(2000)
		ver(Oficina.comprar("rodas") and Oficina.pintar("rosa"), "peca e pintura")
		ver(Progresso.usar_piloto("caramelo") and Progresso.usar_carro("porta"), "piloto e rolima")
	else:
		ver(Progresso.nivel("rodas") == 1 and Progresso.cor() == "rosa", "peca e pintura voltaram")
		ver(Progresso.piloto() == "caramelo" and Progresso.carro() == "porta", "piloto e rolima voltaram")
	ver(Progresso.moedas() == 2000 - 120 - 80 - 500 - 250, "moedas: %d" % Progresso.moedas())
	print("RESULTADO falhas=", falhas)
	quit(falhas)

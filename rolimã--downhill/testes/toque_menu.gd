extends SceneTree
## Percorre as telas so com o dedo, do menu ate a largada. Precisa de janela de 1280x720.
## godot --resolution 1280x720 --path . --script res://testes/toque_menu.gd -- --toque --dados=C:/tmp/vazia

var falhas := 0


func _init() -> void:
	_rodar.call_deferred()


func _tocar(m: Menu, texto: String, tela: String) -> void:
	for i in 4:
		await process_frame
	var alvo: Button
	for b: Button in m.find_children("*", "Button", true, false):
		var t := b.text
		for l: Label in b.find_children("*", "Label", true, false):
			t += l.text
		if t.begins_with(texto):
			alvo = b
	for aperta: bool in [true, false]:
		var e := InputEventScreenTouch.new()
		e.position = root.get_final_transform() * alvo.get_global_rect().get_center()
		e.pressed = aperta
		Input.parse_input_event(e)
		for i in 4:
			await process_frame
	var ok := m.tela == tela
	falhas += 0 if ok else 1
	print("ok   " if ok else "FALHA ", texto, ": ", m.tela)


func _rodar() -> void:
	var j: Node = load("res://principal.tscn").instantiate()
	root.add_child(j)
	var m: Menu = j.menu
	await _tocar(m, "JOGAR", "modos")
	await _tocar(m, "Corrida", "mapas")
	await _tocar(m, "Orla", "mapas")
	await _tocar(m, "Chuva", "mapas")
	await _tocar(m, "Escolher piloto", "pilotos")
	await _tocar(m, "Tonha", "pilotos")
	await _tocar(m, "Escolher rolim", "rolimas")
	await _tocar(m, "Caixote", "rolimas")
	await _tocar(m, "LARGAR", "")
	for i in 20:
		await process_frame
	var certo: bool = j.id_pista == "orla" and j.chuva and j.modo is ModoBots and Progresso.piloto() == "tonha" and Progresso.carro() == "caixote"
	falhas += 0 if certo else 1
	print("ok   " if certo else "FALHA ", "largou como escolhido")
	print("RESULTADO falhas=", falhas)
	quit(falhas)

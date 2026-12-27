extends SceneTree
## Abre o jogo e grava a tela. godot --fixed-fps 60 --path . --script res://testes/fotos.gd --
## --auto --modo=bots --pasta=C:/tmp --em=4,10,20   ou   --telas (todos os menus)

var pasta := "."
var jogo: Node


func _init() -> void:
	_rodar.call_deferred()


func _foto(nome: String) -> void:
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [pasta, nome])


func _rodar() -> void:
	var em := PackedFloat64Array()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--pasta="):
			pasta = a.trim_prefix("--pasta=")
		elif a.begins_with("--em="):
			em = a.trim_prefix("--em=").split_floats(",")
	jogo = load("res://principal.tscn").instantiate()
	root.add_child(jogo)
	if OS.get_cmdline_user_args().has("--telas"):
		var m: Menu = jogo.menu
		await _foto("tela_inicio")
		m.modos()
		await _foto("tela_modos")
		m.mapas()
		await _foto("tela_mapas")
		m.copas()
		await _foto("tela_copas")
		m.pilotos("mapas")
		await _foto("tela_pilotos")
		m.pilotos("mapas", "caramelo")
		await _foto("tela_pilotos_2")
		m.rolimas("mapas")
		await _foto("tela_rolimas")
		m.rolimas("mapas", "sofa")
		await _foto("tela_rolimas_2")
		m.diario()
		await _foto("tela_diario")
		m.oficina()
		await _foto("tela_oficina")
		for a: String in ["Som", "Imagem", "Teclas", "Toque"]:
			m.ajustes("inicio", a)
			await _foto("tela_ajustes_" + a.to_lower())
		m.editar_toque("inicio")
		await _foto("tela_editor")
		m.resultado({"titulo": "1:02.31", "linhas": [["Descida completa", 20], ["4 raspões", 12], ["Medalha de ouro", 200]], "medalha": 3})
		await _foto("tela_resultado")
	for t in em:
		while jogo.corrida.relogio < t:
			await process_frame
		await _foto("foto_%05.1f" % t)
	quit()

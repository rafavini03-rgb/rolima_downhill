extends SceneTree
## Abre o jogo com o piloto automatico e grava a tela nos segundos pedidos.
## godot --fixed-fps 60 --path . --script res://testes/fotos.gd -- --auto --pasta=C:/tmp --em=4,10,20

func _init() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	var pasta := "."
	var em := PackedFloat64Array([4.0])
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--pasta="):
			pasta = a.trim_prefix("--pasta=")
		elif a.begins_with("--em="):
			em = a.trim_prefix("--em=").split_floats(",")
	var jogo: Node = load("res://principal.tscn").instantiate()
	root.add_child(jogo)
	for t in em:
		while jogo.corrida.relogio < t:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/foto_%05.1f.png" % [pasta, t])
	quit()

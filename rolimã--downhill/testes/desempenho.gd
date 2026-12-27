extends SceneTree
## Mede FPS e chamadas de desenho em uma corrida com bots, em tempo real.
## godot --disable-vsync --path . --script res://testes/desempenho.gd -- --auto --modo=bots

func _init() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	var antes := Time.get_ticks_msec()
	var j: Node = load("res://principal.tscn").instantiate()
	root.add_child(j)
	print("abriu em %d ms" % (Time.get_ticks_msec() - antes))
	while j.corrida.relogio < 1.0:
		await process_frame
	var tempos := PackedFloat32Array()
	var chamadas := 0
	var ultimo := Time.get_ticks_usec()
	while j.corrida.relogio < 22.0:
		await process_frame
		var t := Time.get_ticks_usec()
		tempos.append((t - ultimo) / 1000.0)
		ultimo = t
		chamadas = maxi(chamadas, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	tempos.sort()
	var soma := 0.0
	for t in tempos:
		soma += t
	print("media %.0f FPS, 1%% piores %.0f FPS, ate %d chamadas, %d mil triangulos" % [1000.0 * tempos.size() / soma, 1000.0 / tempos[int(tempos.size() * 0.99)], chamadas, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000])
	quit()

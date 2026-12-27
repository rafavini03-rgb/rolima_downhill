extends SceneTree
## Desenha o icone com o proprio jogo.
## godot --path rolima--downhill --script <caminho>/ferramentas/icone.gd -- saida.png

func _init() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	var v := SubViewport.new()
	v.size = Vector2i(1024, 1024)
	v.own_world_3d = true
	v.msaa_3d = Viewport.MSAA_4X
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(v)
	var e := WorldEnvironment.new()
	e.environment = Environment.new()
	e.environment.background_mode = Environment.BG_COLOR
	e.environment.background_color = Color("3f9be8")
	e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.environment.ambient_light_color = Color("c9d8f5")
	e.environment.ambient_light_energy = 0.55
	v.add_child(e)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-42, 150, 0)
	sol.light_energy = 0.9
	sol.shadow_enabled = true
	v.add_child(sol)
	var m := Malha.new()
	m.quad(Vector3(-20, 0, -20), Vector3(20, 0, -20), Vector3(20, 0, 20), Vector3(-20, 0, 20), Color("5b5d6b"))
	for i in 9:
		m.quad(Vector3(-1.75, 0.01, -8 + i * 1.8), Vector3(-1.5, 0.01, -8 + i * 1.8), Vector3(-1.5, 0.01, -7 + i * 1.8), Vector3(-1.75, 0.01, -7 + i * 1.8), Color("ffd23f"))
	m.instancia(v).rotation_degrees.z = -9
	var c := Carrinho.new()
	c.dados = load("res://carrinho/tabua.tres")
	c.rumo = 0.0
	c.normal = Vector3.UP.rotated(Vector3.BACK, deg_to_rad(-9))
	c.estado = Carrinho.Estado.CORRENDO
	c.inclinacao = 0.7
	c.direcao = -0.6
	v.add_child(c)
	var vis := VisualCarrinho.new(c, Color("e23d3d"))
	v.add_child(vis)
	vis.saltar()
	var cam := Camera3D.new()
	cam.fov = 33
	v.add_child(cam)
	cam.look_at_from_position(Vector3(-1.75, 1.35, -3.3), Vector3(0.08, 0.52, 0.0))
	cam.current = true
	for i in 40:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := v.get_texture().get_image()
	img.resize(512, 512, Image.INTERPOLATE_LANCZOS)
	img.save_png(OS.get_cmdline_user_args()[0])
	quit()

extends SceneTree
## Desenha as fotos do menu com o proprio jogo: pilotos, rolimas e mapas.
## godot --path rolima--downhill --script <caminho>/ferramentas/retratos.gd -- rolima--downhill/interface/fotos

## Metro, altura e distancia da camera na foto de cada mapa.
const LUGARES := {"ladeira": 330, "serra": 700, "centro": 330, "orla": 1185, "fazenda": 60, "festa": 562}

var v := SubViewport.new()
var cam := Camera3D.new()


func _init() -> void:
	_rodar.call_deferred()


func _foto(nome: String, tam: Vector2i) -> void:
	for i in 12:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := v.get_texture().get_image()
	img.resize(tam.x, tam.y, Image.INTERPOLATE_LANCZOS)
	img.save_jpg("%s/%s.jpg" % [OS.get_cmdline_user_args()[0], nome], 0.9)


func _rodar() -> void:
	v.own_world_3d = true
	v.msaa_3d = Viewport.MSAA_4X
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(v)
	v.add_child(cam)
	cam.current = true
	cam.far = 480
	await _bonecos()
	var amb := Ambiente.new()
	v.add_child(amb)
	for id: String in LUGARES:
		if OS.get_cmdline_user_args().size() > 1 and not OS.get_cmdline_user_args().has(id):
			continue
		v.size = Vector2i(960, 540)
		amb.vestir(id, false)
		var p := CatalogoPistas.criar(id)
		v.add_child(p)
		var t := p.tracado.transformar(LUGARES[id])
		cam.fov = 62
		cam.look_at_from_position(t * Vector3(-1.0, 5.2, 7.0), t * Vector3(0.5, -0.5, -14.0))
		await _foto("mapa_" + id, Vector2i(480, 270))
		p.free()
	quit()


func _bonecos() -> void:
	var e := WorldEnvironment.new()
	e.environment = Environment.new()
	e.environment.background_mode = Environment.BG_COLOR
	e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.environment.ambient_light_color = Color("c9d8f5")
	e.environment.ambient_light_energy = 0.55
	v.add_child(e)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-42, 150, 0)
	sol.light_energy = 0.85
	sol.shadow_enabled = true
	v.add_child(sol)
	var chao := Malha.new()
	chao.cilindro(Transform3D(Basis.IDENTITY, Vector3(0, -0.1, 0)), 1.7, 1.7, 0.1, Color("fbf6ea"), 24)
	chao.instancia(v)
	var fundos := [Color("3f9be8"), Color("f2924e"), Color("4fb58a"), Color("e2607a"), Color("8a6fd0"), Color("e0b030")]
	var i := 0
	for id: String in CatalogoPilotos.PILOTOS:
		e.environment.background_color = fundos[i % 6]
		i += 1
		v.size = Vector2i(520, 480)
		cam.fov = 26
		cam.look_at_from_position(Vector3(-1.1, 1.35, -2.7), Vector3(0, 0.88, 0.1))
		await _boneco("tabua", id, "piloto_" + id, Vector2i(260, 240))
	for id: String in CatalogoCarrinhos.CARRINHOS:
		e.environment.background_color = fundos[i % 6]
		i += 1
		v.size = Vector2i(640, 416)
		cam.fov = 30
		cam.look_at_from_position(Vector3(-2.3, 1.55, -2.9), Vector3(0, 0.36, 0))
		await _boneco(id, "", "carro_" + id, Vector2i(320, 208))
	for n: Node in [e, sol]:
		n.free()
	for n in v.get_children():
		if n != cam:
			n.free()


func _boneco(carro: String, piloto: String, nome: String, tam: Vector2i) -> void:
	var c := Carrinho.new()
	c.dados = CatalogoCarrinhos.dados(carro)
	v.add_child(c)
	var vis := VisualCarrinho.new(c, {"carro": carro, "piloto": piloto if piloto != "" else "zeca", "cor": Color("e23d3d")})
	v.add_child(vis)
	vis.saltar()
	if piloto == "":
		vis.esconder_piloto()
	await _foto(nome, tam)
	vis.free()
	c.free()

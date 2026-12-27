extends Node3D
## Junta tudo: pista, corrida, modo, camera, painel e menus.
## Opcoes depois de --: --modo=tempo|bots  --dificuldade=facil|medio|dificil  --auto  --atalhos
## --toque  --pista-teste  --dados=pasta (usa outro lugar para o progresso, para testes)

var id_pista := "ladeira"
var corrida: Corrida
var modo: Modo
var jogador: Dictionary
var menu := Menu.new()
var _controle := ControleJogador.new()
var _auto: PilotoAuto
var _no_auto := false
var _com_toque := false
var _camera := CameraCorrida.new()
var _painel: Painel
var _marcas: Marcas
var _espera_resultado := -1.0
var _args := OS.get_cmdline_user_args()


func _opcao(nome: String, padrao := "") -> String:
	for a in _args:
		if a.begins_with("--%s=" % nome):
			return a.get_slice("=", 1)
	return padrao


func _ready() -> void:
	var dados := _opcao("dados")
	if dados != "":
		Progresso.pasta = dados + "/"
		Ajustes.caminho = dados + "/ajustes.json"
	get_tree().quit_on_go_back = false
	ControleJogador.registrar_acoes()
	_no_auto = _args.has("--auto")
	_com_toque = DisplayServer.is_touchscreen_available() and OS.has_feature("mobile") or _args.has("--toque")
	add_child(Sons.new())
	add_child(Ambiente.new())
	add_child(_controle)
	corrida = Corrida.new(PistaTeste.new() if _args.has("--pista-teste") else CatalogoPistas.criar(id_pista))
	add_child(corrida)
	add_child(_camera)
	add_child(menu)
	menu.correr.connect(correr)
	menu.continuar.connect(_despausar)
	menu.recomecar.connect(_reiniciar)
	menu.sair_da_corrida.connect(ir_ao_menu)
	menu.pintou.connect(_mostrar_no_menu)
	Ajustes.ouvir(_aplicar_ajustes)
	Sons.ambiente(CatalogoPistas.PISTAS[id_pista].ambiente)
	var m := _opcao("modo")
	if m != "":
		correr(m, _opcao("dificuldade", "medio"))
	else:
		ir_ao_menu()


func _aplicar_ajustes() -> void:
	Engine.max_fps = int(Ajustes.ler("fps"))
	get_viewport().scaling_3d_scale = Ajustes.ler("escala")
	_camera.tremor_maximo = Ajustes.ler("tremor")
	if _marcas:
		_marcas.visible = Ajustes.ler("marcas")
	if not OS.has_feature("mobile") and DisplayServer.get_name() != "headless":
		var cheia := DisplayServer.window_get_mode() >= DisplayServer.WINDOW_MODE_FULLSCREEN
		if cheia != Ajustes.ler("tela_cheia"):
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if Ajustes.ler("tela_cheia") else DisplayServer.WINDOW_MODE_WINDOWED)


func _limpar() -> void:
	get_tree().paused = false
	_espera_resultado = -1.0
	_camera.alvo = null
	corrida.esvaziar()
	modo = null
	_marcas = null
	if _painel:
		_painel.queue_free()
		_painel = null
	_controle.toque = null


func ir_ao_menu() -> void:
	_limpar()
	_mostrar_no_menu()
	menu.inicio()
	Sons.musica("menu")


## O carrinho do jogador parado na largada, atras do menu.
func _mostrar_no_menu() -> void:
	corrida.esvaziar()
	corrida.ativa = false
	jogador = corrida.entrar("Você", Oficina.meu_carrinho(), Oficina.CORES[Progresso.cor()])
	_camera.passeio = true
	_camera.seguir(jogador.visual)


func correr(qual: String, dificuldade: String) -> void:
	_limpar()
	menu.fechar()
	jogador = corrida.entrar("Você", Oficina.meu_carrinho(), Oficina.CORES[Progresso.cor()], -2.4 if qual == "bots" else 0.0)
	jogador.ler = _ler
	var c: Carrinho = jogador.carrinho
	_auto = PilotoAuto.new(c, 5)
	_auto.forcar_atalhos(_args.has("--atalhos"))
	if qual == "bots":
		modo = ModoBots.new()
		modo.dificuldade = dificuldade
	else:
		modo = ModoTempo.new()
	modo.corrida = corrida
	modo.jogador = jogador
	modo.id_pista = id_pista
	modo.montar()
	_marcas = Marcas.new(c)
	_marcas.visible = Ajustes.ler("marcas")
	corrida.add_child(_marcas)
	corrida.add_child(SomCarrinho.new(c))
	c.raspou.connect(func() -> void: modo.raspoes += 1)
	corrida.passou_tick.connect(func() -> void:
		modo.tick()
		_marcas.registrar())
	corrida.chegou.connect(func(p: Dictionary) -> void:
		if p == jogador:
			_espera_resultado = 1.3
			_painel.avisar("CHEGOU!", 1.3)
			Sons.tocar("vitoria"))
	_painel = Painel.new(corrida, jogador)
	add_child(_painel)
	if _com_toque:
		var t := Toque.new()
		_controle.toque = t
		t.reiniciar.connect(_reiniciar)
		t.pausar.connect(_pausar)
		_painel.add_child(t)
	corrida.ativa = true
	_camera.passeio = false
	_camera.seguir(jogador.visual)
	_reiniciar()
	Sons.musica("corrida")


func _ler() -> Comando:
	return _auto.ler(corrida.relogio) if _no_auto else _controle.ler()


func _reiniciar() -> void:
	if modo == null:
		return
	get_tree().paused = false
	menu.fechar()
	_espera_resultado = -1.0
	_painel.visible = true
	_painel.alvo = Progresso.recorde(id_pista) if modo is ModoTempo else 0.0
	modo.reiniciar()
	corrida.reiniciar()
	_marcas.limpar()
	_painel.limpar()
	_camera.saltar()


func _pausar() -> void:
	if modo == null or menu.tela != "":
		return
	get_tree().paused = true
	_painel.visible = false
	menu.pausa()


func _despausar() -> void:
	menu.fechar()
	_painel.visible = true
	get_tree().paused = false


func _mostrar_resultado() -> void:
	var r := modo.resultado()
	for l: Array in r.linhas:
		Progresso.ganhar(l[1])
	Progresso.gravar()
	_painel.visible = false
	menu.resultado(r)
	Sons.tocar("moeda")


func _process(dt: float) -> void:
	if _espera_resultado > 0.0:
		_espera_resultado -= dt
		if _espera_resultado <= 0.0:
			_mostrar_resultado()


func _unhandled_input(e: InputEvent) -> void:
	if modo == null:
		return
	if e.is_action_pressed("reiniciar"):
		_reiniciar()
	elif e.is_action_pressed("pausar"):
		_pausar()
	elif OS.is_debug_build() and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_F1:
		_no_auto = not _no_auto


func _notification(oque: int) -> void:
	if oque == NOTIFICATION_WM_GO_BACK_REQUEST or oque == NOTIFICATION_APPLICATION_PAUSED:
		_pausar()

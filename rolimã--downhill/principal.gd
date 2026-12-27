extends Node3D
## Por enquanto abre direto a pista de teste. O menu entra depois da aprovacao da fisica.

var corrida: Corrida
var jogador: Dictionary
var _controle := ControleJogador.new()
var _auto: PilotoAuto
var _no_auto := false
var _camera := CameraCorrida.new()
var _painel: Painel


func _ready() -> void:
	ControleJogador.registrar_acoes()
	var args := OS.get_cmdline_user_args()
	var celular := OS.has_feature("mobile")
	_no_auto = args.has("--auto")
	add_child(Ambiente.new(celular))
	add_child(_controle)
	corrida = Corrida.new(PistaTeste.new())
	add_child(corrida)
	jogador = corrida.entrar(load("res://carrinho/tabua.tres"), _ler, Color("e23d3d"))
	var c: Carrinho = jogador.carrinho
	_auto = PilotoAuto.new(c)
	_auto.desvios = PistaTeste.LINHA.duplicate()
	if args.has("--tombo"):
		_auto.desvios[-1] = {"de": 561.0, "ate": 575.0, "desvio": 1.5}
	add_child(_camera)
	_camera.seguir(jogador.visual)
	add_child(SomCarrinho.new(c))
	var com_toque := celular or args.has("--toque")
	_painel = Painel.new(corrida, c, com_toque)
	add_child(_painel)
	if com_toque:
		var t := Toque.new()
		_controle.toque = t
		t.reiniciar.connect(_reiniciar)
		_painel.add_child(t)


func _ler() -> Comando:
	if not _no_auto:
		return _controle.ler()
	var c := _auto.ler()
	c.empurrar = corrida.relogio > -0.02
	return c


func _reiniciar() -> void:
	corrida.reiniciar()
	_camera.saltar()
	_painel.limpar()


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("reiniciar"):
		_reiniciar()
	elif e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_F1:
		_no_auto = not _no_auto

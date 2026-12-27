extends SceneTree
## Toca na hora do JA e segura um lado: tem de sair com o arranque perfeito e nunca virar para tras.
## godot --headless --fixed-fps 60 --path . --script res://testes/toque.gd -- --toque --modo=tempo

func _init() -> void:
	_rodar.call_deferred()


func _dedo(p: Vector2, apertado: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.position = p
	e.pressed = apertado
	Input.parse_input_event(e)


func _rodar() -> void:
	var jogo: Node = load("res://principal.tscn").instantiate()
	root.add_child(jogo)
	var visto := {"arranque": -1, "desvio": 0.0}
	jogo.corrida.arrancou.connect(func(_p: Dictionary, q: int) -> void: visto.arranque = q)
	var falhas := 0
	for x: float in [900.0, 200.0]:
		while jogo.corrida.relogio < -0.03:
			await physics_frame
		_dedo(Vector2(x, 200), true)
		var c: Carrinho = jogo.jogador.carrinho
		while jogo.corrida.relogio < 6.0:
			await physics_frame
			visto.desvio = maxf(visto.desvio, absf(wrapf(c.rumo - c.pista.tracado.rumo_em(c.progresso), -PI, PI)))
		var andou: float = c.progresso - c.pista.metro_largada
		print("lado %d arranque %d desvio maximo %.2f andou %.1f m" % [x, visto.arranque, visto.desvio, andou])
		if visto.arranque != 0 or visto.desvio > 1.4 or andou < 5.0:
			falhas += 1
		_dedo(Vector2(x, 200), false)
		jogo._reiniciar()
	print("RESULTADO falhas=", falhas)
	quit(falhas)

class_name Fantasma
extends Node3D
## Grava a descida do jogador e mostra a melhor. Usa o mesmo Carrinho, movido por fotos.

const A_CADA := 3  # ticks

var corrida: Corrida
var jogador: Carrinho
var melhor := PackedFloat32Array()
var gravando := PackedFloat32Array()
var _carrinho := Carrinho.new()
var _visual: VisualCarrinho
var _tick := 0


func _init(r: Corrida, j: Carrinho) -> void:
	corrida = r
	jogador = j
	_carrinho.dados = j.dados
	add_child(_carrinho)
	vestir({})
	visible = false


## Troca a aparencia pela de quem fez a melhor descida.
func vestir(aparencia: Dictionary) -> void:
	if _visual:
		_visual.queue_free()
	_visual = VisualCarrinho.new(_carrinho, aparencia)
	_visual.virar_fantasma()
	add_child(_visual)


func reiniciar() -> void:
	gravando = PackedFloat32Array()
	_tick = 0
	visible = false


func tick() -> void:
	if corrida.relogio < 0.0:
		return
	if corrida.fase == Corrida.Fase.CORRENDO and _tick % A_CADA == 0:
		gravando.append_array(jogador.foto())
	var n := melhor.size() / Carrinho.TAMANHO_FOTO
	var i := _tick / A_CADA
	if i + 1 < n:
		_carrinho.aplicar_foto(melhor, i * Carrinho.TAMANHO_FOTO, (i + 1) * Carrinho.TAMANHO_FOTO, float(_tick % A_CADA) / A_CADA)
		if not visible:
			_visual.saltar()
			visible = true
		else:
			_visual.registrar()
		# Colado no jogador ele atrapalharia a visao
		_visual.visible = _carrinho.global_position.distance_to(jogador.global_position) > 1.6
	else:
		visible = false
	_tick += 1

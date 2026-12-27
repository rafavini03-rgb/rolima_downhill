class_name Toque
extends Control
## Toque: os dois lados da tela viram, e os botoes freiam e abaixam. Posicao e tamanho
## ficam nos Ajustes. Com editando ligado, arrastar move o botao em vez de jogar.

signal reiniciar
signal pausar

const BOTOES := {
	"frear": {"pos": Vector2(0.4, 0.84), "raio": 62.0, "texto": "FREIO"},
	"abaixar": {"pos": Vector2(0.6, 0.84), "raio": 62.0, "texto": "ABAIXA"},
	"reiniciar": {"pos": Vector2(0.87, 0.1), "raio": 32.0, "texto": "R"},
	"pausar": {"pos": Vector2(0.95, 0.1), "raio": 32.0, "texto": "II"},
}

var editando := false
var _dedos := {}  # indice do dedo -> "esquerda", "direita" ou nome do botao


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	Ajustes.ouvir(queue_redraw)


func direcao() -> float:
	return (1.0 if apertado("direita") else 0.0) - (1.0 if apertado("esquerda") else 0.0)


## Qualquer dedo na tela conta como empurrao na largada.
func tocando() -> bool:
	return is_visible_in_tree() and not _dedos.is_empty()


func apertado(nome: String) -> bool:
	return is_visible_in_tree() and _dedos.values().has(nome)


func _lugar(b: String) -> Vector2:
	var g: Array = Ajustes.ler("toque").get(b, [BOTOES[b].pos.x, BOTOES[b].pos.y])
	return Vector2(g[0], g[1]) * size


func _raio(b: String) -> float:
	return BOTOES[b].raio * Ajustes.ler("toque_tamanho")


func _notification(oque: int) -> void:
	if oque == NOTIFICATION_VISIBILITY_CHANGED or oque == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_dedos.clear()


func _input(e: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if e is InputEventScreenDrag and editando and _dedos.get(e.index, "") in BOTOES:
		var p: Vector2 = (e.position / size).clamp(Vector2(0.04, 0.07), Vector2(0.96, 0.93))
		var todos: Dictionary = Ajustes.ler("toque").duplicate()
		todos[_dedos[e.index]] = [p.x, p.y]
		Ajustes._v["toque"] = todos
		queue_redraw()
		return
	if not e is InputEventScreenTouch:
		return
	if e.pressed:
		var nome := "esquerda" if e.position.x < size.x * 0.5 else "direita"
		for b: String in BOTOES:
			if e.position.distance_to(_lugar(b)) < _raio(b) * 1.25:
				nome = b
		_dedos[e.index] = nome
		if not editando:
			if nome == "reiniciar":
				reiniciar.emit()
			elif nome == "pausar":
				pausar.emit()
	else:
		if editando:
			Ajustes.mudar("toque", Ajustes.ler("toque"))
		_dedos.erase(e.index)
	queue_redraw()


func _draw() -> void:
	var fonte := get_theme_default_font()
	for b: String in BOTOES:
		var p := _lugar(b)
		var r := _raio(b)
		draw_circle(p, r, Color(0.05, 0.05, 0.1, 0.6 if apertado(b) else 0.3))
		draw_arc(p, r, 0, TAU, 40, Color(1, 0.8, 0.2) if editando else Color(1, 1, 1, 0.7), 3.0, true)
		draw_string(fonte, p + Vector2(-r, 7), BOTOES[b].texto, HORIZONTAL_ALIGNMENT_CENTER, r * 2, maxi(int(r * 0.33), 18))

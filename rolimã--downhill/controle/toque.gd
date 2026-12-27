class_name Toque
extends Control
## Toque: metade esquerda e direita da tela viram, e dois botoes embaixo freiam e abaixam.

signal reiniciar

const BOTOES := {
	"frear": {"pos": Vector2(0.4, 0.84), "raio": 62.0, "texto": "FREIO"},
	"abaixar": {"pos": Vector2(0.6, 0.84), "raio": 62.0, "texto": "ABAIXA"},
	"reiniciar": {"pos": Vector2(0.95, 0.1), "raio": 34.0, "texto": "R"},
}

var _dedos := {}  # indice do dedo -> "esquerda", "direita" ou nome do botao


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE


func direcao() -> float:
	return (1.0 if apertado("direita") else 0.0) - (1.0 if apertado("esquerda") else 0.0)


## Qualquer dedo na tela conta como empurrao na largada.
func tocando() -> bool:
	return visible and not _dedos.is_empty()


func apertado(nome: String) -> bool:
	return visible and _dedos.values().has(nome)


func _input(e: InputEvent) -> void:
	if not visible or not e is InputEventScreenTouch:
		return
	if e.pressed:
		var nome := "esquerda" if e.position.x < size.x * 0.5 else "direita"
		for b: String in BOTOES:
			if e.position.distance_to(BOTOES[b].pos * size) < BOTOES[b].raio * 1.25:
				nome = b
		_dedos[e.index] = nome
		if nome == "reiniciar":
			reiniciar.emit()
	else:
		_dedos.erase(e.index)
	queue_redraw()


func _draw() -> void:
	var fonte := get_theme_default_font()
	for b: String in BOTOES:
		var d: Dictionary = BOTOES[b]
		var p: Vector2 = d.pos * size
		draw_circle(p, d.raio, Color(0.05, 0.05, 0.1, 0.55 if apertado(b) else 0.3))
		draw_arc(p, d.raio, 0, TAU, 40, Color(1, 1, 1, 0.7), 3.0, true)
		draw_string(fonte, p + Vector2(-d.raio, 7), d.texto, HORIZONTAL_ALIGNMENT_CENTER, d.raio * 2, 20)
